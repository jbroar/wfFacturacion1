/*
  Rangos de fechas de los reportes (cualquier pagina con campos "...Desde" / "...Hasta").
  - Agrega el calendario (bootstrap-datepicker) a los campos de texto.
  - La fecha hasta no puede ser menor que la fecha desde: el calendario lo impide y,
    si se escribe a mano, se bloquea el envio del formulario con un aviso.
  Parejas detectadas por el id: tbFecDesde/tbFecHasta, tbDesde/tbHasta, etc. (el sufijo Desde/Hasta).
*/
(function ($) {
    'use strict';

    var MSG = 'La fecha hasta no puede ser menor que la fecha desde.';
    var BOTONES_SIN_VALIDAR = /salir|regresar|retornar|cancelar|cerrar|limpiar/i;

    // Idioma del calendario (bootstrap-datepicker solo trae ingles).
    if ($.fn.datepicker && $.fn.datepicker.dates && !$.fn.datepicker.dates['es']) {
        $.fn.datepicker.dates['es'] = {
            days: ['Domingo', 'Lunes', 'Martes', 'Miercoles', 'Jueves', 'Viernes', 'Sabado', 'Domingo'],
            daysShort: ['Dom', 'Lun', 'Mar', 'Mie', 'Jue', 'Vie', 'Sab', 'Dom'],
            daysMin: ['Do', 'Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sa', 'Do'],
            months: ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'],
            monthsShort: ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'],
            today: 'Hoy',
            clear: 'Borrar'
        };
    }

    // Convierte dd/mm/yyyy (texto) o yyyy-mm-dd (input type=date) en Date; null si no es valida.
    function leerFecha(valor) {
        valor = $.trim(valor || '');
        var m = /^(\d{1,2})\/(\d{1,2})\/(\d{4})$/.exec(valor);
        var d, mes, a;
        if (m) { d = +m[1]; mes = +m[2]; a = +m[3]; }
        else {
            m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(valor);
            if (!m) return null;
            a = +m[1]; mes = +m[2]; d = +m[3];
        }
        var f = new Date(a, mes - 1, d);
        return (f.getFullYear() === a && f.getMonth() === mes - 1 && f.getDate() === d) ? f : null;
    }

    function parejas() {
        var lista = [];
        $('input[id$="Desde"]').each(function () {
            var $desde = $(this);
            var $hasta = $('#' + this.id.replace(/Desde$/, 'Hasta'));
            if ($hasta.length) lista.push({ desde: $desde, hasta: $hasta });
        });
        return lista;
    }

    function configurar(p) {
        var esDate = (p.desde.attr('type') === 'date');

        if (esDate) {
            // El navegador ya trae su calendario; solo se fija el minimo de "hasta".
            p.desde.on('change', function () { if (this.value) p.hasta.attr('min', this.value); else p.hasta.removeAttr('min'); });
            if (p.desde.val()) p.hasta.attr('min', p.desde.val());
            return;
        }

        if (!$.fn.datepicker) return;
        var opciones = { format: 'dd/mm/yyyy', language: 'es', autoclose: true, todayHighlight: true, weekStart: 1 };
        p.desde.datepicker(opciones);
        p.hasta.datepicker(opciones);
        p.desde.add(p.hasta).attr('autocomplete', 'off');

        function limitar() {
            var d = leerFecha(p.desde.val());
            var h = leerFecha(p.hasta.val());
            p.hasta.datepicker('setStartDate', d || -Infinity);
            p.desde.datepicker('setEndDate', h || Infinity);
        }
        limitar();

        p.desde.on('changeDate', function () {
            var d = leerFecha(p.desde.val());
            var h = leerFecha(p.hasta.val());
            // Si "hasta" quedo antes que el nuevo "desde", se iguala a este.
            if (d && h && h < d) p.hasta.datepicker('setDate', d);
            limitar();
        });
        p.hasta.on('changeDate', limitar);
    }

    // Devuelve el primer rango invalido (hasta < desde) entre los campos visibles.
    function rangoInvalido() {
        var lista = parejas();
        for (var i = 0; i < lista.length; i++) {
            var p = lista[i];
            if (!p.desde.is(':visible') || !p.hasta.is(':visible')) continue;
            var d = leerFecha(p.desde.val());
            var h = leerFecha(p.hasta.val());
            if (d && h && h < d) return p;
        }
        return null;
    }

    $(function () {
        $.each(parejas(), function (_, p) { configurar(p); });

        // En fase de captura: se ejecuta antes que el OnClientClick del boton (el que abre la pestana nueva).
        document.addEventListener('click', function (e) {
            var b = e.target.closest ? e.target.closest('input[type="submit"], button[type="submit"]') : null;
            if (!b || BOTONES_SIN_VALIDAR.test(b.value || b.textContent || '')) return;
            var malo = rangoInvalido();
            if (malo) {
                e.preventDefault();
                e.stopImmediatePropagation();
                alert(MSG);
                malo.hasta.focus();
            }
        }, true);
    });
})(jQuery);
