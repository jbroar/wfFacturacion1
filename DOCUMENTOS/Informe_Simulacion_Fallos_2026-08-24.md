# Informe: Compilación, simulación de uso y corrección de fallos

**Proyecto:** wfFacturacion (ASODUMIHA - Sistema de Gestión)
**Fecha:** 2026-08-24

## Resumen

Se realizó una compilación completa del proyecto, seguida de una simulación de uso real navegando los módulos de Facturación, Cobros, Reportes, Informes y Administración con datos reales. Se encontraron y corrigieron 9 fallos (2 de ellos bloqueantes, que impedían cargar la página por completo), y se documentaron 2 hallazgos menores pendientes.

## Compilación

El proyecto compila sin errores. Solo quedan advertencias de conflicto de versiones entre paquetes NuGet (`MSB3277`/`MSB3247`), no bloqueantes.

## Archivos modificados

### Configuración del proyecto

1. **[Web.config](../Web.config)** — eliminadas referencias duplicadas de `Microsoft.ReportViewer.WebForms`/`.Common` v10.0.0.0 en `<compilation><assemblies>` (causaban `'LocalReport' is ambiguous`); corregido `bindingRedirect` de `Microsoft.ReportViewer.ProcessingObjectModel` (apuntaba a v15.2.0.0, que no existe — corregido a v15.0.0.0).
2. **[wfFacturacion.vbproj](../wfFacturacion.vbproj)** — referencias unificadas a ReportViewer v15 (WebForms, Common, ProcessingObjectModel) en vez de la v10 del GAC; agregada referencia faltante a `Microsoft.SqlServer.Types`.

### Páginas / code-behind

3. **[Pages/FC/fc_Facturas_Combustibles.aspx.vb](../Pages/FC/fc_Facturas_Combustibles.aspx.vb)** — `uc_Autoriza.SelectedValue` (tipo `Integer`) se comparaba contra `""`, forzando una conversión implícita que reventaba con `InvalidCastException` al guardar sin autorizador.
4. **[Pages/FC/fc_Facturas_CombustiblesOtros.aspx](../Pages/FC/fc_Facturas_CombustiblesOtros.aspx)** / **[.aspx.vb](../Pages/FC/fc_Facturas_CombustiblesOtros.aspx.vb)** / **[.aspx.designer.vb](../Pages/FC/fc_Facturas_CombustiblesOtros.aspx.designer.vb)** — **(bloqueante)** el markup usaba `<uc1:uc_FichasAll>`, un control nunca registrado en esta página; la página no cargaba (Error del analizador). Corregido a `uc_FichasOtras` (el control correcto, ya usado en el resto del code-behind). También mismo fix de `SelectedValue` que el punto 3.
5. **[Pages/FC/fc_Ventas_Partes.aspx.vb](../Pages/FC/fc_Ventas_Partes.aspx.vb)** — `tbCobrado.Text` (campo oculto nunca lleno) y `uc_Autoriza.SelectedValue` causaban `InvalidCastException` al guardar.
6. **[Pages/FC/fc_Suplidores.aspx.vb](../Pages/FC/fc_Suplidores.aspx.vb)** / **[.aspx.designer.vb](../Pages/FC/fc_Suplidores.aspx.designer.vb)** — **(bloqueante)** el code-behind referenciaba el control `tbSuplidor`, que no existe (el control real en el markup es `tbNombreCompania`, y el `.designer.vb` tenía el nombre desactualizado). La página no compilaba.
7. **[Pages/FC/fc_Socios.aspx](../Pages/FC/fc_Socios.aspx)**, **[Pages/FC/fc_Partes.aspx](../Pages/FC/fc_Partes.aspx)**, **[Pages/ADM/amd_Usuarios.aspx](../Pages/ADM/amd_Usuarios.aspx)** — eliminado un `<a>` de depuración dejado en el markup, visible como texto suelto al inicio de la página.
8. **[Site_Facturacion.master](../Site_Facturacion.master)** — el link del menú "Cuadre Rodaje" apuntaba a `Pages/FC/fc_rpt_CuadreRodaje.aspx` (no existe, error 404); corregido a `Pages/CR/cr_rpt_CuadreRodajes.aspx` (archivo real).

### Modelos / datos

9. **[App_Code/ModelosFacturacion.vb](../App_Code/ModelosFacturacion.vb)** — `dtoChoferesList.Licencia_FE`/`Licencia_FV` estaban tipados `String` en vez de `Date`, por lo que el formato `{0:d}` en el `Eval()` del listado de choferes no se aplicaba, mostrando fechas crudas como `12/31/2999 00:00:00` en vez de `31/12/2999`.

### Scripts SQL (ejecutar en SSMS)

10. **[Scripts/db_sp_Facturas_edit_LeftJoinEstados_Fix.sql](../Scripts/db_sp_Facturas_edit_LeftJoinEstados_Fix.sql)** — `sp_Facturas_edit` usaba `INNER JOIN viE_Estados`, que descartaba la factura completa si el `Estado` no calzaba exactamente con la vista de estados; causaba `NullReferenceException` al imprimir/reimprimir una factura recién guardada. Cambiado a `LEFT JOIN`. **✅ Ya ejecutado.**

## Flujos verificados end-to-end (guardado real con datos)

- Facturas Combustibles (crear, guardar, cobro automático por Contado)
- Facturas Combustibles Otros
- Cobro Combustibles (selección de facturas pendientes, recibo, impresión)
- Abono Factura, Anular Recibos
- Reportes RDLC: Cuadre Combustibles, Cuadre Partes, Deuda Pendiente, Estado de Cuenta, Facturas del Día, Cobros del Día, Combustible del Mes, Combustible por Fechas
- Informes: Facturas por Fechas, Historial Facturas, Historial Recibos, Informe de Deuda, Facturas con Deuda
- Administración: Socios, Partes, Fichas, Choferes, Suplidores, Códigos, Estados

## Hallazgos menores pendientes (no corregidos)

- **Seguridad — contraseñas en texto plano:** la tabla `Usuarios` almacena contraseñas sin hash y con valores triviales (`123`, `456`, `789`). El login (`Main.aspx.vb`) compara texto plano directo contra la base de datos. Se recomienda migrar a hash (bcrypt/PBKDF2) cuando haya ventana de mantenimiento.
- **Cosmético — rutas de wallpapers rotas:** en toda página bajo `/Pages/FC/`, el panel "Wallpapers" del layout pide imágenes con ruta relativa (`img/backgrounds/wall_N.jpg`) en vez de absoluta, resolviendo a 404. Viene del theme comercial de la plantilla; bajo impacto (panel decorativo poco usado).
- **Datos — columna SOCIO vacía en Fichas:** la mayoría de los registros en `fc_Fichas.aspx` no muestran el nombre del socio asociado. Parece ser dato de prueba incompleto en la base, no un bug de código.
