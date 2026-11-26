// Edicion de la cedula: ___-_______-_  (al guardar, el servidor quita los guiones).
// Usa eventos delegados, por lo que tambien funciona con Modales y UpdatePanel.
//   input.cedula     solo cedula: coloca los guiones mientras se digita
//   input.documento  cedula u otro documento (RNC, pasaporte): edita al salir si son 11 digitos
(function ($) {
    function editar(digitos) {
        var texto = digitos.slice(0, 3);
        if (digitos.length > 3) texto += '-' + digitos.slice(3, 10);
        if (digitos.length > 10) texto += '-' + digitos.slice(10, 11);
        return texto;
    }

    $(document).on('input', 'input.cedula', function () {
        var antes = this.value;
        var cursor = this.selectionStart;
        var despues = editar(antes.replace(/\D/g, '').slice(0, 11));
        if (despues === antes) return;

        // El cursor queda despues de la misma cantidad de digitos que tenia delante
        var digitosDelante = antes.slice(0, cursor).replace(/\D/g, '').length;
        var posicion = 0;
        while (posicion < despues.length && digitosDelante > 0) {
            if (/\d/.test(despues.charAt(posicion))) digitosDelante--;
            posicion++;
        }

        this.value = despues;
        this.setSelectionRange(posicion, posicion);
    });

    $(document).on('change', 'input.documento', function () {
        var limpio = this.value.replace(/[^0-9A-Za-z]/g, '');
        if (/^\d{11}$/.test(limpio)) this.value = editar(limpio);
    });
})(jQuery);
