Imports System.Runtime.InteropServices
Imports Microsoft.VisualBasic

' ============================================================
' Modelos POCO - reemplazan las entidades del LINQ DataContext
' Las propiedades coinciden con los nombres de columna SQL
' para que Dapper pueda mapear automaticamente.
' ============================================================

Public Class Compania
    Public Property IdCompania As Integer
    Public Property NombreComp As String
    Public Property Rnc As String
    Public Property Fecha As Date
    Public Property Direccion As String
    Public Property Telefono As String
    Public Property Correo As String
End Class

Public Class Usuario
    Public Property IdUsuario As Integer
    Public Property NombreUsr As String
    Public Property Email As String
    Public Property EmailNormalizado As String
    Public Property Password As String
    Public Property IdAgencia As Integer
    Public Property Estado As String
End Class

Public Class DtoUsuarioList
    Public Property IdUsuario As Integer
    Public Property NombreUsr As String
    Public Property Password As String
    Public Property Email As String
    Public Property EmailNormalizado As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class DtoAplicacionList
    Public Property Id As Integer
    Public Property Aplicacion As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' Modulos (Aplicaciones) asignados a un usuario - tabla UsuariosApp
Public Class DtoUsuarioAppList
    Public Property IdUsuario As Integer
    Public Property IdAplicacion As Integer
    Public Property Aplicacion As String
    Public Property Estado As String
End Class

Public Class dtoUsuariosEdit
    Public Property IdUsuario As Integer
    Public Property IdAgencia As Integer
    Public Property NombreUsr As String
    Public Property Password As String
    Public Property Email As String
    Public Property EmailNormalizado As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class Agencia
    Public Property IdAgencia As Integer
    Public Property IdCompania As Integer
    Public Property Nombre As String
    Public Property Estado As String
End Class

Public Class MCodigo
    Public Property IdMCodigo As Integer
    Public Property IdCompania As Integer
    Public Property DescMCodigo As String
End Class

Public Class dtoMCodigoList
    Public Property IdMcodigo As Integer
    Public Property DescMcodigo As String
    Public Property Modulo As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class Codigo
    Public Property IdMCodigo As Integer
    Public Property IdCodigo As Integer
    Public Property IdCompania As Integer
    Public Property DescCodigo As String
    Public Property Estado As String
End Class

Public Class Socio
    Public Property IdSocio As Integer
    Public Property IdCompania As Integer
    Public Property Nombre As String
    Public Property Cedula As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Correo As String
    Public Property Estado As String
End Class

Public Class DtoSocioList
    Public Property IdSocio As Integer
    Public Property Cedula As String
    Public Property Nombre As String
    Public Property Direccion As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class Autorizadore
    Public Property Id As Integer
    Public Property Nombre As String
    Public Property Estado As String
End Class

Public Class DtoAutorizadoreList
    Public Property Id As Integer
    Public Property Nombre As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class Ficha
    Public Property IdFicha As String
    Public Property IdCompania As Integer
    Public Property IdSocio As Integer
    Public Property Placa As String
    Public Property Marca As String
    Public Property Modelo As String
    Public Property Estado As String
    Public Property Lavado As String
    Public Property TipFicha As Integer
End Class

Public Class DtoFichaList
    Public Property IdFicha As String
    Public Property Nombre As String
    Public Property Placa As String
    Public Property Marca As String
    Public Property Modelo As String
    Public Property Ano As Integer
    Public Property DescEstado As String
End Class

Public Class Parte
    Public Property IdParte As String
    Public Property IdCompania As Integer
    Public Property Descripcion As String
    Public Property Estado As String
    Public Property Precio As Decimal
End Class

Public Class DtoParteList
    Public Property IdParte As String
    Public Property Descripcion As String
    Public Property TipMedida As String
    Public Property DescCodigo As String
    Public Property PrecioCompra As Decimal?
    Public Property PrecioVenta As Decimal?
    Public Property CantMinima As Integer?
    Public Property CantReorden As Integer?
    Public Property CantExistente As Integer?
    Public Property DescEstado As String
End Class

Public Class Medida
    Public Property IdMedida As Integer
    Public Property IdCompania As Integer
    Public Property FecMedida As Date
    Public Property Nivel As Decimal
    Public Property Estado As String
End Class

Public Class Compra
    Public Property IdCompra As Integer
    Public Property IdCompania As Integer
    Public Property FecCompra As Date
    Public Property Galones As Decimal
    Public Property Importe As Decimal
    Public Property Estado As String
End Class

Public Class Factura
    Public Property IdFactura As Integer
    Public Property IdCompania As Integer
    Public Property IdFicha As String
    Public Property FecFactura As Date
    Public Property TipFactura As Integer
    Public Property Condicion As Integer
    Public Property Chofer As String
    Public Property IdFichaOrigen As String
    Public Property Galones As Decimal
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Mora As Decimal
    Public Property Descuento As Decimal
    Public Property FecPago As Date
    Public Property FechaUdt As Date
    Public Property Estado As String
    Public Property NumFactura As Integer
End Class

Public Class FacturasDetalle
    Public Property IdFactura As Integer
    Public Property IdCompania As Integer
    Public Property IdFicha As String
    Public Property FecFactura As Date
    Public Property Condicion As Integer
    Public Property Chofer As String
    Public Property Galones As Decimal
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Mora As Decimal
    Public Property Estado As String
End Class

Public Class Recibo
    Public Property IdRecibo As Integer
    Public Property IdCompania As Integer
    Public Property FecRecibo As Date
    Public Property Importe As Decimal
    Public Property Estado As String
    Public Property IdFicha As String
    Public Property TipRecibo As Integer
End Class

Public Class viTipoFactura
    Public Property IdCodigo As Integer
    Public Property DescCodigo As String
End Class

' ============================================================
' DTOs para resultados de consultas complejas (reemplazan
' los tipos anonimos de LINQ)
' ============================================================

Public Class DtoFacturaPendiente
    Public Property IdFactura As Integer
    Public Property FecFactura As Date
    Public Property Descripcion As String
    Public Property Chofer As String
    Public Property IdFichaOrigen As String
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Pendiente As Decimal
End Class

Public Class DtoFacturaDia
    Public Property IdFicha As String
    Public Property Nombre As String
    Public Property IdFactura As Integer
    Public Property FecFactura As Date
    Public Property Chofer As String
    Public Property Descripcion As String
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Pendiente As Decimal
End Class

Public Class DtoFacturaRodaje
    Public Property IdFicha As String
    Public Property IdFactura As Integer
    Public Property FecFactura As Date
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property DescEstado As String
End Class

Public Class DtoDeudaFichaResumen
    Public Property IdFicha As String
    Public Property Ficha As String
    Public Property Socio As String
    Public Property Facturas As Integer
    Public Property Importe As Decimal
End Class

Public Class DtoDeudaPendienteFicha
    Public Property IdFactura As Integer
    Public Property FecFactura As Date
    Public Property Importe As Decimal
    Public Property TipFactura As Integer
    Public Property TipoServicio As String
    Public Property Chkselecion As Boolean
End Class

Public Class DtoFichaItem
    Public Property IdFicha As String
    Public Property aFicha As String
End Class

Public Class DtoChofer
    Public Property IdChofer As Integer
    Public Property Apodo As String
End Class

Public Class DtoParada
    Public Property IdParada As Integer
    Public Property Nombre As String
End Class

Public Class DtoEnvioFacList
    Public Property IdFactura As Integer
    Public Property NumFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property IdCompania As Integer
    Public Property TipFactura As Integer?
    Public Property Importe As Decimal?
    Public Property IdAgencia As Integer?
    Public Property DescParada As String
    Public Property IdAgenciaDestino As Integer?
    Public Property DescParadaDestino As String
    Public Property QuienEnvia As String
    Public Property Cedula As String
    Public Property TelEnvia As String
    Public Property QuienRecibe As String
    Public Property TelRecibe As String
    Public Property CedulaRecibe As String
    Public Property Pagado As Boolean
    Public Property Comentario As String
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property Entregado As String
    Public Property EstadoEnvio As Integer
    Public Property DescEstadoEnvio As String
End Class
' Nota: Entregado no es columna de dbo.envFacturas; es un indicador calculado
' por el stored procedure (existe recibo de entrega en envRecibos para este envio).

' ============================================================================
' env_envios.aspx -- recibo de TRASLADO: agrupa varios envios (envFacturas)
' de la agencia ORIGEN del usuario en sesion (Class_Seccion.IdAgencia) para
' que viajen juntos en una ficha/chofer. dbo.envEnvios = cabecera del
' recibo; dbo.envEnviosDetalle = las facturas incluidas en ese recibo.
' ============================================================================

' sp_envEnvios_Facturas_Pendientes: envios de la agencia origen que aun no
' se han incluido en un recibo de traslado activo (para marcar con checkbox).
Public Class DtoEnvioFacPendiente
    Public Property IdFactura As Integer
    Public Property NumFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property QuienEnvia As String
    Public Property QuienRecibe As String
    Public Property Importe As Decimal?
    Public Property Pagado As Boolean
    Public Property DescParadaDestino As String
    Public Property EstadoEnvio As Integer
    Public Property DescEstadoEnvio As String
End Class

' Cabecera dbo.envEnvios (sp_envEnvios_edit / sp_envEnvios_Mant).
Public Class DtoEnvEnviosEdit
    Public Property IdEnvio As Integer
    Public Property NumEnvio As Integer
    Public Property Fecha As DateTime?
    Public Property IdCompania As Integer
    Public Property IdFicha As String
    Public Property IdChofer As Integer?
    Public Property Apodo As String
    Public Property Importe As Decimal?
    Public Property PagoChofer As Decimal?
    Public Property IdAgencia As Integer?
    Public Property DescAgencia As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' Detalle dbo.envEnviosDetalle, con datos de envFacturas para el recibo
' impreso (sp_envEnviosDetalle_list).
Public Class DtoEnvEnviosDetalleEdit
    Public Property IdEnvio As Integer
    Public Property IdFactura As Integer
    Public Property NumFactura As Integer
    Public Property QuienRecibe As String
    Public Property Importe As Decimal?
    Public Property Pagado As Boolean
    Public Property Estado As String
    Public Property IdAgenciaDestino As Integer?
    Public Property DescAgenciaDestino As String
End Class

' en_recepcion.aspx -- sp_envRecepcion_Envios_List: traslados en transito con
' facturas destinadas a la agencia que consulta.
Public Class DtoEnvRecepcionList
    Public Property IdEnvio As Integer
    Public Property NumEnvio As Integer
    Public Property Fecha As DateTime?
    Public Property IdFicha As String
    Public Property Apodo As String
    Public Property IdAgencia As Integer?
    Public Property DescAgenciaOrigen As String
    Public Property Cantidad As Integer
    Public Property Importe As Decimal?
End Class

' sp_envRecepcion_Detalle_List: facturas en transito de un traslado con
' destino a la agencia que consulta.
Public Class DtoEnvRecepcionDetalle
    Public Property IdEnvio As Integer
    Public Property IdFactura As Integer
    Public Property NumFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property QuienEnvia As String
    Public Property QuienRecibe As String
    Public Property Importe As Decimal?
    Public Property Pagado As Boolean
End Class

' en_rpt_CuadreEnvios.aspx -- sp_Rpt_CuadreEnvios: una fila por envio, con
' Cobrado y Pendiente para las oficinas ORIGEN y DESTINO.
Public Class DtoRptCuadreEnvios
    Public Property Oficina As String
    Public Property Concepto As String
    Public Property IdFactura As Integer
    Public Property NumFactura As Integer
    Public Property Fecha As DateTime?
    Public Property QuienEnvia As String
    Public Property QuienRecibe As String
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Pendiente As Decimal
End Class

Public Class DtoEnvioRecList
    Public Property IdRecibo As Integer
    Public Property NumRecibo As Integer
    Public Property FecRecibo As DateTime?
    Public Property IdEnvioFac As Integer
    Public Property NumFactura As Integer
    Public Property IdFicha As String
    Public Property Apodo As String
    Public Property IdParada As Integer?
    Public Property DescParada As String
    Public Property Hora As String
    Public Property Recibe As String
    Public Property Cedula As String
    Public Property TelRecibe As String
    Public Property Despacha As String
    Public Property Cobrado As Decimal?
    Public Property Comentario As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoCodigosList
    Public Property IdMCodigo As Integer
    Public Property IdCodigo As Integer
    Public Property DescCodigo As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_Companias_List / sp_Companias_List_Edit (EXISTE)
Public Class dtoCompaniasList
    Public Property IdCompania As Integer
    Public Property Rnc As String
    Public Property NombreComp As String
    Public Property Direccion As String
    Public Property Sector As String
    Public Property Municipio As String
    Public Property Seccion As String
    Public Property Provincia As String
    Public Property Telefono As String
    Public Property Fax As String
    Public Property FecUltCierre As DateTime?
    Public Property FecAct As DateTime?
    Public Property FecLimPrueba As DateTime?
    Public Property Tiempo As Integer
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_Companias_Est (EXISTE) - no retorna datos, se usa con db.Execute
' Parametros de entrada: @IdCompania, @Estado
Public Class dtoCompaniasEst
    Public Property IdCompania As Integer
    Public Property Estado As String
End Class

' sp_Companias_Mant (EXISTE) - no retorna datos, se usa con db.Execute
' Parametros de entrada para insertar/actualizar compania
Public Class dtoCompaniasMant
    Public Property IdCompania As Integer
    Public Property Rnc As String
    Public Property NombreComp As String
    Public Property Direccion As String
    Public Property Sector As String
    Public Property Municipio As String
    Public Property Seccion As String
    Public Property Provincia As String
    Public Property Telefono As String
    Public Property Fax As String
    Public Property FecUltCierre As Date
    Public Property FecAct As Date
    Public Property FecLimPrueba As Date
    Public Property Tiempo As Integer
    Public Property Estado As String
End Class

' sp_Choferes_list (EXISTE)
Public Class dtoChoferesList
    Public Property IdChofer As Integer
    Public Property Apodo As String
    Public Property IdCompania As Integer
    Public Property Cedula As String
    Public Property Nombre As String
    Public Property IdSangre As Integer
    Public Property FecNacimiento As String
    Public Property IdCategoria As Integer
    Public Property Licencia_FE As Date
    Public Property Licencia_FV As Date
    Public Property Licencia_PE As String
    Public Property Licencia_RE As String
    Public Property Salud As String
    Public Property Direccion As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Correo As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_Choferes_est (EXISTE) - no retorna datos, se usa con db.Execute
' Parametros de entrada: @IdCompania, @IdChofer, @pEstado
Public Class dtoChoferesEst
    Public Property IdCompania As Integer
    Public Property IdChofer As Integer
    Public Property pEstado As String
End Class

' sp_Choferes_Mant (EXISTE) - no retorna datos, se usa con db.Execute
' Parametros de entrada para insertar/actualizar chofer
Public Class dtoChoferesMant
    Public Property IdChofer As Long
    Public Property Apodo As String
    Public Property IdCompania As Integer
    Public Property Cedula As String
    Public Property Nombre As String
    Public Property IdSangre As Integer
    Public Property FecNacimiento As Date
    Public Property IdCategoria As Integer
    Public Property Licencia_FE As Date
    Public Property Licencia_FV As Date
    Public Property Licencia_PE As Date
    Public Property Licencia_RE As String
    Public Property Salud As String
    Public Property Direccion As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Correo As String
    Public Property Estado As String
End Class

' ============================================================
' Modelos IG (Ingresos y Gastos)
' ============================================================
Public Class IgConcepto
    Public Property IdConcepto As Integer
    Public Property IdCompania As Integer
    Public Property Descripcion As String
    Public Property Origen As Integer
    Public Property Estado As String
End Class

Public Class IgCuenta
    Public Property IdCuenta As Integer
    Public Property IdCompania As Integer
    Public Property DescCuenta As String
    Public Property NumCuenta As String
    Public Property Estado As String
End Class

Public Class IgTipoDocumento
    Public Property IdTipDoc As String
    Public Property Descripcion As String
    Public Property Estado As String
End Class

Public Class DtoAno
    Public Property IdAno As Integer
    Public Property DescAno As String
End Class

Public Class DtoCuentaItem
    Public Property IdCuenta As Integer
    Public Property Descripcion As String
End Class

' ============================================================
' DTOs para stored procedures _list
' Convención: sp_X_list → dtoXList
' ============================================================

Public Class dtoMEstadosList
    Public Property IdMEstado As Integer
    Public Property DescMEstado As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoEstadosList
    Public Property IdMEstado As Integer
    Public Property IdEstado As Integer
    Public Property DescEstado As String
    Public Property Estado As String
    Public Property DescEstadoAct As String
End Class

Public Class dtoComprasList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As DateTime?
    Public Property IdCompania As Integer
    Public Property IdCompra As Integer
    Public Property FecCompra As DateTime?
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property Suplidor As String
    Public Property IdParte As String
    Public Property Descripcion As String
    Public Property Cantidad As Integer
    Public Property PrecioCompra As Decimal
    Public Property Importe As Decimal
    Public Property NumCompra As Integer
    Public Property SuplidorTel As String
    Public Property IdFicha As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_ComprasCab_list (EXISTE) - toma @IdCompania. La tabla ComprasCab no tiene FK a Suplidores,
' guarda el nombre/direccion/telefono del suplidor como texto (snapshot al momento de la compra).
Public Class dtoComprasCabList
    Public Property Id As Integer
    Public Property NumCompra As Integer
    Public Property FecCompra As DateTime?
    Public Property IdCompania As Integer
    Public Property Suplidor As String
    Public Property SuplidorDir As String
    Public Property SuplidorTel As String
    Public Property Importe As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_ComprasCab_edit (EXISTE) - toma @IdCompania, @Id
Public Class dtoComprasCabEdit
    Public Property Id As Integer
    Public Property NumCompra As Integer
    Public Property FecCompra As String
    Public Property IdCompania As Integer
    Public Property Suplidor As String
    Public Property SuplidorDir As String
    Public Property SuplidorTel As String
    Public Property Importe As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' IMPORTANTE: dtoComprasDetList es compartido con fc_Facturas_Compras.aspx.vb y Class_POSPrint.vb
' (feature vieja de Compras por Ficha, con su propio "Precio"). NO renombrar/tocar sus propiedades.
Public Class dtoComprasDetList
    Public Property Id As Integer
    Public Property IdCompra As Integer
    Public Property IdParte As String
    Public Property Descripcion As String
    Public Property Cantidad As Decimal
    Public Property Precio As Decimal
    Public Property Importe As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_ComprasDet_list (EXISTE) - toma @IdCompra. No trae Descripcion de Partes (se enriquece en el
' codigo) y la columna de precio se llama Precio (no PrecioUnit). Clase separada de dtoComprasDetList
' a proposito, porque sp_ComprasDet_list cambio de firma y ese nombre de procedure ya lo usaba la
' pantalla vieja fc_Facturas_Compras.aspx (ver nota al usuario).
Public Class dtoComprasDetPartesList
    Public Property Id As Integer
    Public Property IdCompra As Integer
    Public Property IdParte As String
    Public Property Cantidad As Decimal
    Public Property Precio As Decimal
    Public Property Importe As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoControlesList
    Public Property IdCompania As Integer
    Public Property IdControl As Integer
    Public Property Nombre As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoFactFichasList
    Public Property IdCompania As Integer
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property IdFicha As String
    Public Property Nombre As String
    Public Property Chofer As String
    Public Property IdFichaOrigen As String
    Public Property TipFactura As Integer
    Public Property FecPago As DateTime?
    Public Property Condicion As Integer
    Public Property Importe As Decimal
    Public Property Mora As Decimal
    Public Property Cobrado As Decimal
    Public Property Pendiente As Decimal
    Public Property Comentario As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoFacturasList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As DateTime?
    Public Property IdCompania As Integer
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property IdFicha As String
    Public Property IdChofer As Integer
    Public Property Chofer As String
    Public Property IdFichaOrigen As String
    Public Property TipFactura As Integer
    Public Property FecPago As DateTime?
    Public Property Condicion As Integer
    Public Property Importe As Decimal
    Public Property Mora As Decimal
    Public Property Cobrado As Decimal
    Public Property Comentario As String
    Public Property Estado As String
    Public Property Placa As String
    Public Property Lavado As String
    Public Property DescEstado As String
End Class

Public Class dtoMedidasList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As DateTime?
    Public Property IdCompania As Integer
    Public Property IdMedida As Integer
    Public Property NoTanque As Integer
    Public Property MedidaTanque As Decimal
    Public Property TipCombustible As String
    Public Property FecMedida As DateTime?
    Public Property BombaIni As Integer
    Public Property BombaFin As Integer
    Public Property TanqueIni As Decimal
    Public Property TanqueFin As Decimal
    Public Property Precio As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoParadasList
    Public Property IdParada As Integer
    Public Property Nombre As String
    Public Property IdCompania As Integer
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoRecibosList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As DateTime?
    Public Property IdCompania As Integer
    Public Property IdRecibo As Integer
    Public Property FecRecibo As DateTime?
    Public Property IdFicha As String
    Public Property TipPago As Integer
    Public Property Importe As Decimal
    Public Property Comentario As String
    Public Property Estado As String
    Public Property IdUsuario As Integer
    Public Property IdAgencia As Integer
    Public Property DescEstado As String
End Class

Public Class dtoRecibosDetalleList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As DateTime?
    Public Property IdCompania As Integer
    Public Property IdRecibo As Integer
    Public Property FecRecibo As DateTime?
    Public Property Seq As Integer
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property TipFactura As Integer
    Public Property Descripcion As String
    Public Property Importe As Decimal
    Public Property Mora As Decimal
    Public Property Cobrado As Decimal
    Public Property Estado As String
    Public Property IdFicha As String
    Public Property DescEstado As String
End Class

' Tabla dbo.Suplidores (columnas reales, sin IdCompania: la tabla no distingue por compania)
Public Class dtoSuplidores
    Public Property Id As Integer
    Public Property NombreCompania As String
    Public Property direccion As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Contacto As String
    Public Property Estado As String
End Class

' sp_Suplidores_list (EXISTE) - SELECT Id, nombreCompania, direccion, Telefono, Celular, Contacto, RNC, Estado, DescEstado
Public Class dtoSuplidoresList
    Public Property Id As Integer
    Public Property NombreCompania As String
    Public Property direccion As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Contacto As String
    Public Property RNC As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoFacturasDetalleList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As DateTime?
    Public Property IdCompania As Integer
    Public Property IdFactura As Integer
    Public Property Descripcion As String
    Public Property FecFactura As DateTime?
    Public Property IdFicha As String
    Public Property IdParte As String
    Public Property Cantidad As Integer
    Public Property Precio As Decimal
    Public Property Importe As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoFacturasTransfList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As DateTime?
    Public Property IdCompania As Integer
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property IdFicha As String
    Public Property IdChofer As Integer
    Public Property Chofer As String
    Public Property IdFichaOrigen As String
    Public Property TipFactura As Integer
    Public Property FecPago As DateTime?
    Public Property Condicion As Integer
    Public Property Importe As Decimal
    Public Property Mora As Decimal
    Public Property Cobrado As Decimal
    Public Property Comentario As String
    Public Property Estado As String
    Public Property Placa As String
    Public Property Lavado As String
    Public Property DescEstado As String
End Class

Public Class dtoFacturasTransfDetalleList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As DateTime?
    Public Property IdCompania As Integer
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property IdFicha As String
    Public Property IdParte As String
    Public Property Cantidad As Integer
    Public Property Precio As Decimal
    Public Property Importe As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' ============================================================
' DTOs FC - datos/listas adicionales
' ============================================================

Public Class dtoFacturasListPend
    Public Property IdFicha As String
    Public Property Socio As String
    Public Property Facturas As Integer
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Pendiente As Decimal
End Class

Public Class dtoFacturasRegistro
    Public Property IdCompania As Integer
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property IdFicha As String
    Public Property nombre As String
    Public Property IdChofer As Integer
    Public Property Chofer As String
    Public Property IdFichaOrigen As String
    Public Property TipFactura As Integer
    Public Property descTipFactura As String
    Public Property FecPago As DateTime?
    Public Property Condicion As Integer
    Public Property Importe As Decimal
    Public Property Mora As Decimal
    Public Property Cobrado As Decimal
    Public Property Comentario As String
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property rodaje As String
    Public Property Apodo As String
End Class

Public Class dtoFactFichasEdit
    Public Property IdCompania As Integer
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property IdFicha As String
    Public Property Nombre As String
    Public Property Chofer As String
    Public Property IdFichaOrigen As String
    Public Property TipFactura As Integer
    Public Property DescTipFactura As String
    Public Property FecPago As DateTime?
    Public Property Condicion As Integer
    Public Property Importe As Decimal
    Public Property Mora As Decimal
    Public Property Cobrado As Decimal
    Public Property Pendiente As Decimal
    Public Property Comentario As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoRecibosDetalleEdit
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As DateTime?
    Public Property IdCompania As Integer
    Public Property IdRecibo As Integer
    Public Property FecRecibo As DateTime?
    Public Property Seq As Integer
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property TipFactura As Integer
    Public Property Importe As Decimal
    Public Property Mora As Decimal
    Public Property Cobrado As Decimal
    Public Property Estado As String
    Public Property IdFicha As String
    Public Property DescEstado As String
End Class

Public Class dtoRecibosFecha
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As DateTime?
    Public Property IdCompania As Integer
    Public Property IdRecibo As Integer
    Public Property FecRecibo As Date
    Public Property Nombre As String
    Public Property IdFicha As String
    Public Property TipPago As Integer
    Public Property Importe As Decimal
    Public Property Comentario As String
    Public Property Estado As String
    Public Property IdUsuario As Integer
    Public Property IdAgencia As Integer
    Public Property DescEstado As String
End Class

Public Class dtoSelectFichaRodaje
    Public Property idFicha As String
    Public Property Nombre As String
    Public Property Chofer As String
End Class

Public Class dtoFichaSinRodaje
    Public Property idFicha As String
    Public Property Nombre As String
    Public Property Chofer As String
End Class

' ============================================================
' DTOs IG - datos/listas
' ============================================================

Public Class dtoIgCuentasList
    Public Property IdCompania As Integer
    Public Property IdCuenta As Integer
    Public Property NumCuenta As String
    Public Property DescCuenta As String
    Public Property Estado As String
    Public Property NombreBanco As String
    Public Property DescEstado As String
    Public Property TipoCuenta As String
    Public Property Moneda As String
    Public Property SaldoInicial As Decimal
    Public Property Balance As Decimal
End Class

Public Class dtoIgOperacionesList
    Public Property idOperacion As Integer
    Public Property IdCompania As Integer
    Public Property Numero As Integer
    Public Property Fecha As DateTime?
    Public Property Beneficiario As String
    Public Property Origen As Integer
    Public Property DescOrigen As String
    Public Property IdTipDoc As String
    Public Property DescTipDoc As String
    Public Property IdConcepto As Integer
    Public Property Descripcion As String
    Public Property Comentario As String
    Public Property Ingresos As Decimal
    Public Property Gastos As Decimal
    Public Property NoCuenta As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoIgOperacionesListPeriodo
    Public Property IdOperacion As Integer
    Public Property IdCompania As Integer
    Public Property Numero As Integer
    Public Property Fecha As DateTime?
    Public Property Origen As Integer
    Public Property DescOrigen As String
    Public Property IdTipDoc As String
    Public Property DescTipDoc As String
    Public Property IdConcepto As Integer
    Public Property Descripcion As String
    Public Property Comentario As String
    Public Property Ingresos As Decimal
    Public Property Gastos As Decimal
    Public Property NoCuenta As String
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property Beneficiario As String
End Class

Public Class dtoIgTipoDocumentosList
    Public Property IdCompania As Integer
    Public Property IdTipDoc As String
    Public Property Descripcion As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoIgConceptosList
    Public Property IdCompania As Integer
    Public Property IdConcepto As Integer
    Public Property Descripcion As String
    Public Property Origen As Integer
    Public Property DescOrigen As String
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property IdGrupo As Integer?
    Public Property DescGrupo As String
End Class

' spIgGrupos_list / spIgGrupos_Edit
Public Class dtoIgGruposList
    Public Property IdCompania As Integer
    Public Property IdGrupo As Integer
    Public Property Descripcion As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' spIgGrupos_Combo (DropDownList de grupos en ig_Conceptos)
Public Class dtoIgGruposCombo
    Public Property IdGrupo As Integer
    Public Property Descripcion As String
End Class

Public Class dtoIgDeudaTotal
    Public Property Id As Integer
    Public Property Cliente As String
    Public Property Importe As Decimal
End Class

' ============================================================
' DTOs para SELECT simples
' ============================================================

Public Class dtoParteSelect
    Public Property IdParte As String
    Public Property Descripcion As String
End Class

Public Class dtoFichaSelect
    Public Property IdFicha As String
End Class

' ============================================================
' DTOs FC - Reportes (SPs que existen)
' ============================================================

' spRpt_CobrosDia
Public Class dtoRptCobrosDia
    Public Property IdFicha As String
    Public Property Nombre As String
    Public Property IdRecibo As Integer
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Pendiente As Decimal
End Class

' spRpt_CombustibleMes
Public Class dtoRptCombustibleMes
    Public Property IdFicha As String
    Public Property d01 As Decimal
    Public Property d02 As Decimal
    Public Property d03 As Decimal
    Public Property d04 As Decimal
    Public Property d05 As Decimal
    Public Property d06 As Decimal
    Public Property d07 As Decimal
    Public Property d08 As Decimal
    Public Property d09 As Decimal
    Public Property d10 As Decimal
    Public Property d11 As Decimal
    Public Property d12 As Decimal
    Public Property d13 As Decimal
    Public Property d14 As Decimal
    Public Property d15 As Decimal
    Public Property d16 As Decimal
    Public Property d17 As Decimal
    Public Property d18 As Decimal
    Public Property d19 As Decimal
    Public Property d20 As Decimal
    Public Property d21 As Decimal
    Public Property d22 As Decimal
    Public Property d23 As Decimal
    Public Property d24 As Decimal
    Public Property d25 As Decimal
    Public Property d26 As Decimal
    Public Property d27 As Decimal
    Public Property d28 As Decimal
    Public Property d29 As Decimal
    Public Property d30 As Decimal
    Public Property d31 As Decimal
    Public Property DTT As Decimal
End Class

' spRpt_CombustibleNoComprado
Public Class dtoRptCombustibleNoComprado
    Public Property IdFicha As String
    Public Property Socio As String
    Public Property Chofer As String
End Class

' sp_Rpt_DeudaPendiente
Public Class dtoRptDeudaPendiente
    Public Property IdCompania As Integer
    Public Property IdSocio As Integer
    Public Property Nombre As String
    Public Property IdFicha As String
    Public Property Placa As String
    Public Property TipoFactura As String
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Pendiente As Decimal
End Class

' spRpt_FacturasDia
Public Class dtoRptFacturasDia
    Public Property IdFicha As String
    Public Property Nombre As String
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property Chofer As String
    Public Property Cantidad As Decimal
    Public Property Importe As Decimal
    Public Property FecPago As DateTime?
    Public Property Cobrado As Decimal
    Public Property Balance As Decimal
End Class

' spRpt_FacturasFechas
Public Class dtoRptFacturasFechas
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property Descripcion As String
    Public Property Chofer As String
    Public Property IdFicha As String
    Public Property Nombre As String
    Public Property Importe As Decimal
    Public Property FecPago As DateTime?
    Public Property Cobrado As Decimal
    Public Property Balance As Decimal
    Public Property TipFactura As Integer
End Class

' spRpt_ResumenCobrosDia
Public Class dtoRptResumenCobrosDia
    Public Property IdFicha As String
    Public Property Nombre As String
    Public Property Importe As Decimal
    Public Property Pendiente As Decimal
    Public Property Cobrado As Decimal
    Public Property Balance As Decimal
End Class

' spRpt_ResumenCobro
Public Class dtoRptResumenCobro
    Public Property IdFicha As String
    Public Property A1 As Decimal
    Public Property A2 As Decimal
    Public Property A3 As Decimal
    Public Property A4 As Decimal
    Public Property A5 As Decimal
    Public Property A6 As Decimal
    Public Property A7 As Decimal
    Public Property A8 As Decimal
    Public Property A9 As Decimal
    Public Property A10 As Decimal
    Public Property A11 As Decimal
    Public Property A12 As Decimal
    Public Property A13 As Decimal
    Public Property A14 As Decimal
End Class

' spRpt_RodajesDia
Public Class dtoRptRodajesDia
    Public Property IdFicha As String
    Public Property Nombre As String
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property Chofer As String
    Public Property Importe As Decimal
    Public Property FecPago As DateTime?
    Public Property Cobrado As Decimal
    Public Property Balance As Decimal
End Class

' spRpt_RodajesNoCobrado
Public Class dtoRptRodajesNoCobrado
    Public Property IdFicha As String
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    ' No lo devuelve el procedure: lo asigna la pagina que une varios tipos (Rodaje/Lavado). 0 = sin identificar
    Public Property TipFactura As Integer
End Class

' spRpt_FacturasPeriodo
Public Class dtoRptFacturasPeriodo
    Public Property IdFactura As Integer
    Public Property chofer As String
    Public Property FecFactura As DateTime?
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Descripcion As String
    Public Property IdRecibo As Integer
    Public Property FecRecibo As DateTime?
    Public Property CobroRecibo As Decimal
End Class

' spRpt_RecibosPeriodo
Public Class dtoRptRecibosPeriodo
    Public Property IdRecibo As Integer
    Public Property FecRecibo As DateTime?
    Public Property importe As Decimal
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property Descripcion As String
    Public Property cobrado As Decimal
End Class

' sp_pre_Rpt_EstadoCuentaFicha
Public Class dtoPreRptEstadoCuentaFicha
    Public Property IdCompania As Integer
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property IdFicha As String
    Public Property Descripcion As String
    Public Property Condicion As Integer
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Pendiente As Decimal
End Class

' sp_pre_Rpt_FacturasDeudasGeneral
Public Class dtoPreRptFacturasDeudasGeneral
    Public Property idcompania As Integer
    Public Property Nombre As String
    Public Property IdFicha As String
    Public Property Facturas As Integer
    Public Property Balance As Decimal
End Class

' sp_pre_rpt_FacturasDeudasPrestamoFichas
Public Class dtoPreRptFacturasDeudasPrestamoFichas
    Public Property idcompania As Integer
    Public Property Nombre As String
    Public Property IdFicha As String
    Public Property TipFactura As Integer
    Public Property TipoFactura As String
    Public Property Facturas As Integer
    Public Property Balance As Decimal
End Class

' ============================================================
' DTOs FC - Reportes (SPs que NO existen en DB - placeholder)
' ============================================================

' spRpt_CombustibleFechas (NO EXISTE en BD todavia - campos alineados con CombustibleFechas.rdlc)
Public Class dtoRptCombustibleFechas
    Public Property IdFicha As String
    Public Property d01 As Decimal
    Public Property d02 As Decimal
    Public Property d03 As Decimal
    Public Property d04 As Decimal
    Public Property d05 As Decimal
    Public Property d06 As Decimal
    Public Property d07 As Decimal
    Public Property d08 As Decimal
    Public Property d09 As Decimal
    Public Property d10 As Decimal
    Public Property d11 As Decimal
    Public Property d12 As Decimal
    Public Property DTT As Decimal
End Class

' spRpt_CuadreCombustibles (NO EXISTE)
Public Class dtoRptCuadreCombustibles
    Public Property IdCompania As Integer
    Public Property IdLinea As Integer
    Public Property Recibo1 As Integer?
    Public Property Importe1 As Decimal?
    Public Property Recibo2 As Integer?
    Public Property Importe2 As Decimal?
    Public Property Recibo3 As Integer?
    Public Property Importe3 As Decimal?
    Public Property Recibo4 As Integer?
    Public Property Importe4 As Decimal?
    Public Property Recibo5 As Integer?
    Public Property Importe5 As Decimal?
    Public Property Recibo6 As Integer?
    Public Property Importe6 As Decimal?
    Public Property Recibo7 As Integer?
    Public Property Importe7 As Decimal?
End Class

' spRpt_CuadrePartes (NO EXISTE)
Public Class dtoRptCuadrePartes
    Public Property IdCompania As Integer
    Public Property IdLinea As Integer
    Public Property Recibo1 As Integer?
    Public Property Importe1 As Decimal?
    Public Property Recibo2 As Integer?
    Public Property Importe2 As Decimal?
    Public Property Recibo3 As Integer?
    Public Property Importe3 As Decimal?
    Public Property Recibo4 As Integer?
    Public Property Importe4 As Decimal?
    Public Property Recibo5 As Integer?
    Public Property Importe5 As Decimal?
    Public Property Recibo6 As Integer?
    Public Property Importe6 As Decimal?
    Public Property Recibo7 As Integer?
    Public Property Importe7 As Decimal?
End Class

Public Class dtoRptCuadreRodajes
    Public Property IdCompania As Integer
    Public Property IdLinea As Integer
    Public Property Ficha1 As String
    Public Property Recibo1 As Integer?
    Public Property Importe1 As Decimal?
    Public Property Ficha2 As String
    Public Property Recibo2 As Integer?
    Public Property Importe2 As Decimal?
    Public Property Ficha3 As String
    Public Property Recibo3 As Integer?
    Public Property Importe3 As Decimal?
    Public Property Ficha4 As String
    Public Property Recibo4 As Integer?
    Public Property Importe4 As Decimal?
End Class

Public Class dtoRptCuadreTiposFacturas
    Public Property IdCompania As Integer
    Public Property IdLinea As Integer
    Public Property Ficha1 As String
    Public Property Recibo1 As Integer?
    Public Property Importe1 As Decimal?
    Public Property Ficha2 As String
    Public Property Recibo2 As Integer?
    Public Property Importe2 As Decimal?
    Public Property Ficha3 As String
    Public Property Recibo3 As Integer?
    Public Property Importe3 As Decimal?
    Public Property Ficha4 As String
    Public Property Recibo4 As Integer?
    Public Property Importe4 As Decimal?
End Class

' spRpt_CuadreRodajesMes (NO EXISTE)
' spRpt_CuadreRodajesMes: cobrado por ficha (ANTIG, MESANT, dias 1..31 y TOTAL); coincide con los campos de CuadroRodajesMes.rdlc
Public Class dtoRptCuadreRodajesMes
    Public Property FICHA As String
    Public Property ANTIG As Decimal
    Public Property MESANT As Decimal
    Public Property D01 As Decimal
    Public Property D02 As Decimal
    Public Property D03 As Decimal
    Public Property D04 As Decimal
    Public Property D05 As Decimal
    Public Property D06 As Decimal
    Public Property D07 As Decimal
    Public Property D08 As Decimal
    Public Property D09 As Decimal
    Public Property D10 As Decimal
    Public Property D11 As Decimal
    Public Property D12 As Decimal
    Public Property D13 As Decimal
    Public Property D14 As Decimal
    Public Property D15 As Decimal
    Public Property D16 As Decimal
    Public Property D17 As Decimal
    Public Property D18 As Decimal
    Public Property D19 As Decimal
    Public Property D20 As Decimal
    Public Property D21 As Decimal
    Public Property D22 As Decimal
    Public Property D23 As Decimal
    Public Property D24 As Decimal
    Public Property D25 As Decimal
    Public Property D26 As Decimal
    Public Property D27 As Decimal
    Public Property D28 As Decimal
    Public Property D29 As Decimal
    Public Property D30 As Decimal
    Public Property D31 As Decimal
    Public Property TOTAL As Decimal
End Class

' Busca_FactRodaje (NO EXISTE)
Public Class dtoBuscaFactRodaje
    Public Property IdFactura As Integer
    Public Property FecFactura As DateTime?
    Public Property Importe As Decimal
    Public Property IdFicha As String
End Class

' ============================================================
' DTOs IG - Reportes (SPs que existen)
' ============================================================

' spIgrpt_Ingresos_Gastos y spIgrpt_Ingresos_Gastos_Cta
Public Class dtoIgrptIngresosGastos
    Public Property Origen As Integer
    Public Property TIPO As String
    Public Property NoCuenta As String
    Public Property DOCUMENTO As String
    Public Property FECHA As DateTime?
    Public Property Concepto As Integer
    Public Property DESCRIPCION As String
    Public Property INGRESOS As Decimal
    Public Property GASTOS As Decimal
End Class

' spIgrpt_Resumen_Ingresos_Gastos
Public Class dtoIgrptResumenIngresosGastos
    Public Property Origen As Integer
    Public Property TIPO As String
    Public Property NoCuenta As String
    Public Property Concepto As Integer
    Public Property DESCRIPCION As String
    Public Property INGRESOS As Decimal
    Public Property GASTOS As Decimal
End Class

' spigrpt_Conceptos
Public Class dtoIgrptConceptos
    Public Property Origen As Integer
    Public Property DescOrigen As String
    Public Property IdConcepto As Integer
    Public Property Descripcion As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' spigrpt_ChequesBeneficiarios
Public Class dtoIgrptChequesBeneficiarios
    Public Property IdCompania As Integer
    Public Property Numero As Integer
    Public Property Fecha As DateTime?
    Public Property IdTipDoc As String
    Public Property DescTipDoc As String
    Public Property Origen As Integer
    Public Property IdConcepto As Integer
    Public Property DescConcepto As String
    Public Property Comentario As String
    Public Property Importe As Decimal
    Public Property NoCuenta As String
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property Beneficiario As String
End Class

' spigrpt_Anos
Public Class dtoIgrptAnos
    Public Property GRUPO As Integer
    Public Property TIPO As String
    Public Property DESCRIPCION As String
    Public Property DICIEMBRE As Decimal
    Public Property ENERO As Decimal
    Public Property FEBRERO As Decimal
    Public Property MARZO As Decimal
    Public Property ABRIL As Decimal
    Public Property MAYO As Decimal
    Public Property JUNIO As Decimal
    Public Property JULIO As Decimal
    Public Property AGOSTO As Decimal
    Public Property SEPTIEMBRE As Decimal
    Public Property OCTUBRE As Decimal
    Public Property NOVIEMBRE As Decimal
    Public Property BALANCE As Decimal
End Class

' spigrpt_Dias
Public Class dtoIgrptDias
    Public Property idConcepto As Integer
    Public Property descripcion As String
    Public Property m01 As Decimal
    Public Property m02 As Decimal
    Public Property m03 As Decimal
    Public Property m04 As Decimal
    Public Property m05 As Decimal
    Public Property m06 As Decimal
    Public Property m07 As Decimal
    Public Property m08 As Decimal
    Public Property m09 As Decimal
    Public Property m10 As Decimal
    Public Property m11 As Decimal
    Public Property m12 As Decimal
    Public Property m13 As Decimal
    Public Property m14 As Decimal
    Public Property m15 As Decimal
    Public Property m16 As Decimal
    Public Property m17 As Decimal
    Public Property m18 As Decimal
    Public Property m19 As Decimal
    Public Property m20 As Decimal
    Public Property m21 As Decimal
    Public Property m22 As Decimal
    Public Property m23 As Decimal
    Public Property m24 As Decimal
    Public Property m25 As Decimal
    Public Property m26 As Decimal
    Public Property m27 As Decimal
    Public Property m28 As Decimal
    Public Property m29 As Decimal
    Public Property m30 As Decimal
    Public Property m31 As Decimal
    Public Property Total As Decimal
End Class

' spIgrpt_Mes_Comb y spIgrpt_Mes_Rodaje (misma estructura)
Public Class dtoIgrptMes
    Public Property grupo As Integer
    Public Property TIPO As String
    Public Property DOCUMENTO As String
    Public Property FECHA As DateTime?
    Public Property Concepto As Integer
    Public Property DESCRIPCION As String
    Public Property INGRESOS As Decimal
    Public Property GASTOS As Decimal
End Class

' spIgRpt_CierreRecibo, spIgRpt_CierreFactura, spIgRpt_CierreFactCombustible (misma estructura)
Public Class dtoIgRptCierreMensual
    Public Property IdFicha As String
    Public Property Diciembre As Decimal
    Public Property Enero As Decimal
    Public Property Febrero As Decimal
    Public Property Marzo As Decimal
    Public Property Abril As Decimal
    Public Property Mayo As Decimal
    Public Property junio As Decimal
    Public Property Julio As Decimal
    Public Property Agosto As Decimal
    Public Property Septiembre As Decimal
    Public Property Octubre As Decimal
    Public Property Noviembre As Decimal
    Public Property TOTAL As Decimal
End Class

' spIgRpt_CierreCombustibleDiario
Public Class dtoIgRptCierreCombustibleDiario
    Public Property IdFicha As String
    Public Property PERIODO As String
    Public Property D01 As Decimal
    Public Property D02 As Decimal
    Public Property D03 As Decimal
    Public Property D04 As Decimal
    Public Property D05 As Decimal
    Public Property D06 As Decimal
    Public Property D07 As Decimal
    Public Property D08 As Decimal
    Public Property D09 As Decimal
    Public Property D10 As Decimal
    Public Property D11 As Decimal
    Public Property D12 As Decimal
    Public Property D13 As Decimal
    Public Property D14 As Decimal
    Public Property D15 As Decimal
    Public Property D16 As Decimal
    Public Property D17 As Decimal
    Public Property D18 As Decimal
    Public Property D19 As Decimal
    Public Property D20 As Decimal
    Public Property D21 As Decimal
    Public Property D22 As Decimal
    Public Property D23 As Decimal
    Public Property D24 As Decimal
    Public Property D25 As Decimal
    Public Property D26 As Decimal
    Public Property D27 As Decimal
    Public Property D28 As Decimal
    Public Property D29 As Decimal
    Public Property D30 As Decimal
    Public Property D31 As Decimal
    Public Property DTT As Decimal
End Class

' ============================================================
' DTOs IG - Reportes (SPs que NO existen en DB - placeholder)
' Usan misma estructura mensual que CierreRecibo
' ============================================================

' spIgrpt_Combustibles (NO EXISTE)
Public Class dtoIgrptCombustibles
    Public Property Origen As Integer
    Public Property TIPO As String
    Public Property DOCUMENTO As String
    Public Property CUENTA As String
    Public Property FECHA As DateTime?
    Public Property CONCEPTO As Integer
    Public Property DESCRIPCION As String
    Public Property INGRESOS As Decimal
    Public Property GASTOS As Decimal
End Class

' spig_Combustible_Ano_Cobro (NO EXISTE)
' spIgComb_Ano_Facturado (NO EXISTE)
' spIgComb_Ano_Galones (NO EXISTE)
' Usan rdlc igop_Comb_Ano_Cobro que tiene columnas mensuales
Public Class dtoIgCombAno
    Public Property IdFicha As String
    Public Property Diciembre As Decimal
    Public Property Enero As Decimal
    Public Property Febrero As Decimal
    Public Property Marzo As Decimal
    Public Property Abril As Decimal
    Public Property Mayo As Decimal
    Public Property junio As Decimal
    Public Property Julio As Decimal
    Public Property Agosto As Decimal
    Public Property Septiembre As Decimal
    Public Property Octubre As Decimal
    Public Property Noviembre As Decimal
    Public Property TOTAL As Decimal
End Class

' sp_igop_rpt_Combustible_Gls_Mes (NO EXISTE)
' spIgComb_Mes_Cobro (NO EXISTE)
' spIgComb_Mes_Facturado (NO EXISTE)
' spIg_Comb_Mes_Galones (NO EXISTE)
Public Class dtoIgCombMes
    Public Property IdFicha As String
    Public Property Diciembre As Decimal
    Public Property Enero As Decimal
    Public Property Febrero As Decimal
    Public Property Marzo As Decimal
    Public Property Abril As Decimal
    Public Property Mayo As Decimal
    Public Property junio As Decimal
    Public Property Julio As Decimal
    Public Property Agosto As Decimal
    Public Property Septiembre As Decimal
    Public Property Octubre As Decimal
    Public Property Noviembre As Decimal
    Public Property TOTAL As Decimal
End Class

' ============================================================
' DTOs para QueryFirstOrDefault - Procedimientos _edit
' Las propiedades coinciden con las columnas retornadas por
' cada procedimiento almacenado.
' ============================================================

' sp_Recibos_edit (EXISTE)
Public Class dtoRecibosEdit
    Public Property IdCompania As Integer
    Public Property IdRecibo As Integer
    Public Property FecRecibo As String
    Public Property IdFicha As String
    Public Property Nombre As String
    Public Property TipPago As Integer
    Public Property Importe As Decimal
    Public Property Comentario As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_Companias_Edit (EXISTE)
Public Class dtoCompaniasEdit
    Public Property IdCompania As Integer
    Public Property Rnc As String
    Public Property NombreComp As String
    Public Property Direccion As String
    Public Property Sector As String
    Public Property Municipio As String
    Public Property Seccion As String
    Public Property Provincia As String
    Public Property Telefono As String
    Public Property Fax As String
    Public Property FecUltCierre As Date
    Public Property FecAct As Date
    Public Property FecLimPrueba As Date
    Public Property Tiempo As Integer
    Public Property Estado As String
End Class

' sp_Choferes_edit (EXISTE)
Public Class dtoChoferesEdit
    Public Property Apodo As String
    Public Property IdCompania As Integer
    Public Property Cedula As String
    Public Property Nombre As String
    Public Property IdSangre As Integer
    Public Property FecNacimiento As String
    Public Property IdCategoria As Integer
    Public Property Licencia_FE As String
    Public Property Licencia_FV As String
    Public Property Licencia_PE As String
    Public Property Licencia_RE As String
    Public Property Salud As String
    Public Property Direccion As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Correo As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_Fichas_edit (EXISTE)
' Columnas: Usuario, Programa, FechaUdt, IdCompania, IdFicha, IdSocio,
'           Placa, Marca, Modelo, Ano, LimiteCredito, Estado, TipFicha,
'           Rodaje, Lavado, DescEstado
Public Class dtoFichasEdit
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As Date
    Public Property IdCompania As Integer
    Public Property IdFicha As String
    Public Property IdSocio As Integer
    Public Property Placa As String
    Public Property Marca As String
    Public Property Modelo As String
    Public Property Ano As String
    Public Property LimiteCredito As Decimal
    Public Property Estado As String
    Public Property TipFicha As Integer
    Public Property Rodaje As String
    Public Property Lavado As String
    Public Property DescEstado As String
End Class

' sp_Fichas_list (EXISTE) - misma estructura que sp_Fichas_edit
Public Class dtoFichasList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As Date
    Public Property IdCompania As Integer
    Public Property IdFicha As String
    Public Property IdSocio As Integer
    Public Property Placa As String
    Public Property Marca As String
    Public Property Modelo As String
    Public Property Ano As String
    Public Property LimiteCredito As Decimal
    Public Property Estado As String
    Public Property TipFicha As Integer
    Public Property Rodaje As String
    Public Property Lavado As String
    Public Property DescEstado As String
End Class

' sp_Fichas_est (EXISTE) - no retorna datos, se usa con db.Execute
' Parametros de entrada: @IdCompania, @IdFicha, @Estado
Public Class dtoFichasEst
    Public Property IdCompania As Integer
    Public Property IdFicha As String
    Public Property Estado As String
End Class

' sp_Fichas_mant / sp_Fichas_insert / sp_Fichas_update (EXISTE)
' No retornan datos, se usan con db.Execute
' Comparten los mismos parametros de entrada
Public Class dtoFichasMant
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As Date
    Public Property IdCompania As Integer
    Public Property IdFicha As String
    Public Property IdSocio As Integer
    Public Property Placa As String
    Public Property Marca As String
    Public Property Modelo As String
    Public Property Ano As String
    Public Property LimiteCredito As Decimal
    Public Property Estado As String
    Public Property TipFicha As Integer
    Public Property Rodaje As String
    Public Property Lavado As String
End Class

' sp_Fichas_delete (EXISTE) - no retorna datos, se usa con db.Execute
' Parametros de entrada: @IdCompania, @IdFicha, @Estado
Public Class dtoFichasDelete
    Public Property IdCompania As Integer
    Public Property IdFicha As String
    Public Property Estado As String
End Class

' sp_Socios_edit (EXISTE)
Public Class dtoSociosEdit
    Public Property IdSocio As String
    Public Property Cedula As String
    Public Property Nombre As String
    Public Property Direccion As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Correo1 As String
    Public Property Correo2 As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_Socios_list (EXISTE)
' Columnas: Usuario, Programa, FechaUdt, IdCompania, IdSocio, Cedula,
'           Nombre, Direccion, Telefono, Celular, Correo1, Correo2, Estado, DescEstado
Public Class dtoSociosList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As Date
    Public Property IdCompania As Integer
    Public Property IdSocio As Integer
    Public Property Cedula As String
    Public Property Nombre As String
    Public Property Direccion As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Correo1 As String
    Public Property Correo2 As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_Socios_est (EXISTE) - no retorna datos, se usa con db.Execute
' Parametros de entrada: @IdCompania, @IdSocio, @Estado
Public Class dtoSociosEst
    Public Property IdCompania As Integer
    Public Property IdSocio As Integer
    Public Property Estado As String
End Class

' sp_Socios_mant / sp_Socios_insert / sp_Socios_update (EXISTE)
' No retornan datos, se usan con db.Execute
' Comparten los mismos parametros de entrada
Public Class dtoSociosMant
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As Date
    Public Property IdCompania As Integer
    Public Property IdSocio As Integer
    Public Property Cedula As String
    Public Property Nombre As String
    Public Property Direccion As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Correo1 As String
    Public Property Correo2 As String
    Public Property Estado As String
End Class

' sp_Socios_delete (EXISTE) - no retorna datos, se usa con db.Execute
' Parametros de entrada: @IdCompania, @IdSocio, @Estado
Public Class dtoSociosDelete
    Public Property IdCompania As Integer
    Public Property IdSocio As Integer
    Public Property Estado As String
End Class

' sp_Partes_edit (EXISTE)
Public Class dtoPartesEdit
    Public Property IdCompania As Integer
    Public Property IdParte As String
    Public Property Descripcion As String
    Public Property TipMedida As String
    Public Property DescTipMedida As String
    Public Property PrecioCompra As Decimal
    Public Property PrecioVenta As Decimal
    Public Property CantMinima As Decimal
    Public Property CantReorden As Decimal
    Public Property CantExistente As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_Partes_list (EXISTE) - misma estructura que sp_Partes_edit
Public Class dtoPartesList
    Public Property IdCompania As Integer
    Public Property IdParte As String
    Public Property Descripcion As String
    Public Property TipMedida As String
    Public Property DescTipMedida As String
    Public Property PrecioCompra As Decimal
    Public Property PrecioVenta As Decimal
    Public Property CantMinima As Decimal
    Public Property CantReorden As Decimal
    Public Property CantExistente As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_Partes_est (EXISTE) - no retorna datos, se usa con db.Execute
' Parametros de entrada: @IdCompania, @IdParte, @Estado
Public Class dtoPartesEst
    Public Property IdCompania As Integer
    Public Property IdParte As String
    Public Property Estado As String
End Class

' sp_Partes_Mant / sp_Partes_insert / sp_Partes_update (EXISTE)
' No retornan datos, se usan con db.Execute
' Comparten los mismos parametros de entrada
Public Class dtoPartesMant
    Public Property IdCompania As Integer
    Public Property IdParte As String
    Public Property Descripcion As String
    Public Property TipMedida As Integer
    Public Property PrecioCompra As Decimal
    Public Property PrecioVenta As Decimal
    Public Property CantMinima As Decimal
    Public Property CantReorden As Decimal
    Public Property CantExistente As Decimal
    Public Property Estado As String
End Class

' sp_MEstados_edit (EXISTE)
Public Class dtoMEstadosEdit
    Public Property IdMEstado As Integer
    Public Property DescMEstado As String
    Public Property Modulo As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_Estados_edit (EXISTE)
Public Class dtoEstadosEdit
    Public Property IdMEstado As Integer
    Public Property IdEstado As String
    Public Property DescEstado As String
    Public Property Estado As String
    Public Property DescEstadoAct As String
End Class

' spIgCuentas_Edit (EXISTE)
Public Class dtoIgCuentasEdit
    Public Property IdCompania As Integer
    Public Property IdCuenta As Integer
    Public Property NumCuenta As String
    Public Property DescCuenta As String
    Public Property idbanco As Integer
    Public Property balance As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property IdTipoCuenta As Integer
    Public Property Moneda As String
    Public Property SaldoInicial As Decimal
    Public Property IdCuentaContable As Integer?
End Class

' spIgBancos_List / spIgBancos_Edit
Public Class dtoIgBanco
    Public Property IdBanco As Integer
    Public Property Codigo As String
    Public Property Nombre As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' spIgDepositos_List
Public Class dtoIgDepositoList
    Public Property IdDeposito As Long
    Public Property IdCuenta As Integer
    Public Property DescCuenta As String
    Public Property NumCuenta As String
    Public Property NombreBanco As String
    Public Property Moneda As String
    Public Property FechaDeposito As String
    Public Property Monto As Decimal
    Public Property TipoDeposito As String
    Public Property NumeroReferencia As String
    Public Property Concepto As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' spIgDepositos_Edit
Public Class dtoIgDepositoEdit
    Public Property IdDeposito As Long
    Public Property IdCompania As Integer
    Public Property IdCuenta As Integer
    Public Property FechaDeposito As String
    Public Property Monto As Decimal
    Public Property TipoDeposito As String
    Public Property NumeroReferencia As String
    Public Property NumeroComprobante As String
    Public Property Concepto As String
    Public Property OrigenFondos As String
    Public Property Beneficiario As String
    Public Property Estado As String
    Public Property Observacion As String
    Public Property DescEstado As String
    Public Property IdConciliacion As Long?
    Public Property IdCaja As Integer?
    Public Property IdCuentaContableContra As Integer?
    Public Property IdComprobanteContable As Long?
End Class

' spIgOperaciones_Edit / sp_ig_Operaciones_list_edit / spigOperaciones_Edit_Doc (EXISTE)
' Comparten la misma estructura de columnas
Public Class dtoIgOperacionesEdit
    Public Property IdCompania As Integer
    Public Property Numero As Integer
    Public Property Fecha As String
    Public Property IdTipDoc As Integer
    Public Property DescTipDoc As String
    Public Property Origen As String
    Public Property IdConcepto As Integer
    Public Property DescConcepto As String
    Public Property Comentario As String
    Public Property Importe As Decimal
    Public Property NoCuenta As String
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property Beneficiario As String
End Class

' spigConceptos_edit (EXISTE)
Public Class dtoIgConceptosEdit
    Public Property IdCompania As Integer
    Public Property IdConcepto As Integer
    Public Property Descripcion As String
    Public Property Origen As String
    Public Property DescOrigen As String
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property IdGrupo As Integer?
    Public Property DescGrupo As String
End Class

' spIgTipoDocumentos_Edit (EXISTE)
Public Class dtoIgTipoDocumentosEdit
    Public Property IdCompania As Integer
    Public Property IdTipDoc As Integer
    Public Property Descripcion As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_Medidas_list_edit (EXISTE)
Public Class dtoMedidasListEdit
    Public Property IdCompania As Integer
    Public Property IdMedida As Integer
    Public Property NoTanque As Integer
    Public Property MedidaTanque As Decimal
    Public Property TipCombustible As Integer
    Public Property Combustible As String
    Public Property FecMedida As String
    Public Property BombaIni As Integer
    Public Property BombaFin As Integer
    Public Property TanqueIni As Decimal
    Public Property TanqueFin As Decimal
    Public Property Precio As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' sp_RecibosDetalle_edit (EXISTE) - ya definido arriba como dtoRecibosDetalleEdit

' sp_Companias_edit (NO EXISTE - propiedades segun uso en codigo)
Public Class dtoCompaniaEdit
    Public Property NombreComp As String
    Public Property Direccion As String
    Public Property Telefono As String
    Public Property RNC As String
End Class

' sp_FichasSocio_edit (EXISTE)
' Columnas: Usuario, Programa, FechaUdt, IdCompania, aficha, IdFicha,
'           IdSocio, Placa, TipFicha, DescTipoFicha, marca, modelo, ano,
'           nombre, Direccion, telefono, Celular, Correo1, Correo2, cedula,
'           Estado, DescEstado, Rodaje
Public Class dtoFichasSocioEdit
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As Date
    Public Property IdCompania As Integer
    Public Property aficha As String
    Public Property IdFicha As String
    Public Property IdSocio As Integer
    Public Property Placa As String
    Public Property TipFicha As Integer
    Public Property DescTipoFicha As String
    Public Property marca As String
    Public Property modelo As String
    Public Property ano As String
    Public Property nombre As String
    Public Property NomSocio As String
    Public Property Direccion As String
    Public Property telefono As String
    Public Property Celular As String
    Public Property Correo1 As String
    Public Property Correo2 As String
    Public Property cedula As String
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property Rodaje As String
End Class

' sp_FichasSocio_list (EXISTE) - misma estructura que sp_FichasSocio_edit
Public Class dtoFichasSocioList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As Date
    Public Property IdCompania As Integer
    Public Property aficha As String
    Public Property IdFicha As String
    Public Property IdSocio As Integer
    Public Property Placa As String
    Public Property TipFicha As Integer
    Public Property DescTipoFicha As String
    Public Property marca As String
    Public Property modelo As String
    Public Property ano As String
    Public Property nombre As String
    Public Property NomSocio As String
    Public Property Direccion As String
    Public Property telefono As String
    Public Property Celular As String
    Public Property Correo1 As String
    Public Property Correo2 As String
    Public Property cedula As String
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property Rodaje As String
End Class

' sp_FichasNoSocios_list (EXISTE) - misma estructura que sp_FichasSocio_list
' Las columnas son las mismas, solo cambia el orden (Dapper mapea por nombre)
Public Class dtoFichasNoSociosList
    Public Property Usuario As String
    Public Property Programa As String
    Public Property FechaUdt As Date
    Public Property IdCompania As Integer
    Public Property aficha As String
    Public Property IdFicha As String
    Public Property IdSocio As Integer
    Public Property nombre As String
    Public Property Direccion As String
    Public Property telefono As String
    Public Property Celular As String
    Public Property Correo1 As String
    Public Property Correo2 As String
    Public Property cedula As String
    Public Property Placa As String
    Public Property TipFicha As Integer
    Public Property DescTipoFicha As String
    Public Property marca As String
    Public Property modelo As String
    Public Property ano As String
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property Rodaje As String
End Class

' sp_Facturas_edit (NO EXISTE - propiedades segun uso en codigo)
Public Class dtoFacturasEdit
    Public Property IdFactura As Integer
    Public Property FecFactura As String
    Public Property IdFicha As String
    Public Property IdChofer As String
    Public Property Chofer As String
    Public Property TipFactura As Integer
    Public Property FecPago As String
    Public Property Condicion As String
    Public Property Importe As Decimal
    Public Property Mora As Decimal
    Public Property Cobrado As Decimal
    Public Property Comentario As String
    Public Property DescEstado As String
    Public Property Estado As String
    Public Property IdSocioResponsable As Integer
    Public Property Autorizador As String
End Class

' sp_FacturasDetalle_edit (NO EXISTE - propiedades segun uso en codigo)
Public Class dtoFacturasDetalleEdit
    Public Property Cantidad As Decimal
    Public Property Precio As Decimal
End Class

' sp_Compras_edit (NO EXISTE - propiedades segun uso en codigo)
Public Class dtoComprasEdit
    Public Property IdCompra As Integer
    Public Property FecCompra As String
    Public Property IdFactura As String
    Public Property FecFactura As String
    Public Property Suplidor As String
    Public Property IdParte As String
    Public Property Cantidad As Decimal
    Public Property PrecioCompra As Decimal
    Public Property IdFicha As String
    Public Property IdChofer As String
    Public Property Chofer As String
    Public Property TipCompra As String
    Public Property FecPago As String
    Public Property Condicion As String
    Public Property Importe As Decimal
    Public Property Comentario As String
    Public Property DescEstado As String
    Public Property Estado As String
    Public Property Cobrado As Decimal
End Class

' sp_Suplidores_edit (EXISTE) - SELECT nombreCompania, direccion, Telefono, Celular, Contacto, RNC, Estado, DescEstado WHERE Id = @Id
' Nota: el SP no devuelve Id en el resultado (el llamador ya lo conoce, se paso como parametro);
' se deja la propiedad por compatibilidad con codigo existente, pero Dapper la deja en 0.
Public Class dtoSuplidoresEdit
    Public Property Id As Integer
    Public Property NombreCompania As String
    Public Property direccion As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Contacto As String
    Public Property RNC As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' Busca_TipoFacturaId (NO EXISTE - propiedades segun uso en codigo)
Public Class dtoBuscaTipoFacturaId
    Public Property DescTipFactura As String
End Class

' sp_ig_cheques_list_edit (NO EXISTE - solo se usa para verificar existencia)
Public Class dtoIgChequesListEdit
    Public Property Numero As Integer
End Class

' spRpt_CuadreRodajesTotal (EXISTE)
Public Class dtoCuadreRodajesTotales
    Public Property Rodaje As Decimal
    Public Property Ahorro As Decimal
    Public Property Operativo As Decimal
End Class

' Main.aspx - consulta SELECT para validacion de inicio de sesion
Public Class dtoLoginUsuario
    Public Property IdUsuario As Integer
    Public Property NombreUsr As String
    Public Property Estado As String
    Public Property IdAgencia As Integer
End Class

Public Class dtoLoginCompania
    Public Property IdCompania As Integer
    Public Property NombreComp As String
    Public Property Direccion As String
    Public Property Telefono As String
    Public Property rnc As String
End Class

' SELECT DescCodigo FROM Codigos (usado en fc_Facturas_Rodajes)
Public Class dtoDescCodigo
    Public Property DescCodigo As String
End Class

' ============================================================
' DTOs Modulo Compras - Fase 1 y 2
' ============================================================

' ============================================================
' DTOs Modulo Compras - Fase 3 - Ordenes de Compra
' ============================================================

Public Class dtoSuplidoresSelect
    Public Property IdSuplidor As Integer
    Public Property Descripcion As String
End Class

Public Class dtoOrdenesCompraList
    Public Property IdOrden As Integer
    Public Property NumOrden As String
    Public Property FecOrden As DateTime?
    Public Property IdSuplidor As Integer
    Public Property Suplidor As String
    Public Property SuplidorTel As String
    Public Property FecVencimiento As DateTime?
    Public Property SubTotal As Decimal
    Public Property TotalITBIS As Decimal
    Public Property Total As Decimal
    Public Property Estado As String
    Public Property Observacion As String
End Class

Public Class dtoOrdenesCompraEdit
    Public Property IdOrden As Integer
    Public Property NumOrden As String
    Public Property FecOrden As String
    Public Property IdSuplidor As Integer
    Public Property Suplidor As String
    Public Property FecVencimiento As String
    Public Property Observacion As String
    Public Property SubTotal As Decimal
    Public Property TotalITBIS As Decimal
    Public Property Total As Decimal
    Public Property Estado As String
End Class

Public Class dtoOrdenesCompraDetList
    Public Property IdDetalle As Integer
    Public Property IdOrden As Integer
    Public Property IdProducto As Integer
    Public Property Codigo As String
    Public Property Descripcion As String
    Public Property Cantidad As Decimal
    Public Property PrecioUnit As Decimal
    Public Property PorcITBIS As Decimal
    Public Property MontoITBIS As Decimal
    Public Property Subtotal As Decimal
End Class

' sp_CatProductos_list / sp_CatProductos_edit
Public Class dtoCatProductosList
    Public Property IdCategoria As Integer
    Public Property Descripcion As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoCatProductosEdit
    Public Property IdCategoria As Integer
    Public Property Descripcion As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoCatProductosSelect
    Public Property IdCategoria As Integer
    Public Property Descripcion As String
End Class

' sp_MarcasProductos_list / sp_MarcasProductos_edit
Public Class dtoMarcasProductosList
    Public Property IdMarca As Integer
    Public Property Descripcion As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoMarcasProductosEdit
    Public Property IdMarca As Integer
    Public Property Descripcion As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoMarcasProductosSelect
    Public Property IdMarca As Integer
    Public Property Descripcion As String
End Class

' sp_Productos_list / sp_Productos_edit
Public Class dtoProductosList
    Public Property IdProducto As Integer
    Public Property Codigo As String
    Public Property Descripcion As String
    Public Property IdCategoria As Integer
    Public Property DescCategoria As String
    Public Property IdMarca As Integer
    Public Property DescMarca As String
    Public Property TipMedida As String
    Public Property PrecioCompra As Decimal
    Public Property PrecioVenta As Decimal
    Public Property ITBIS As Decimal
    Public Property StockMinimo As Decimal
    Public Property StockReorden As Decimal
    Public Property StockActual As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoProductosEdit
    Public Property IdProducto As Integer
    Public Property Codigo As String
    Public Property Descripcion As String
    Public Property IdCategoria As Integer
    Public Property DescCategoria As String
    Public Property IdMarca As Integer
    Public Property DescMarca As String
    Public Property TipMedida As String
    Public Property PrecioCompra As Decimal
    Public Property PrecioVenta As Decimal
    Public Property ITBIS As Decimal
    Public Property StockMinimo As Decimal
    Public Property StockReorden As Decimal
    Public Property StockActual As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoProductosSelect
    Public Property IdProducto As Integer
    Public Property Descripcion As String
End Class

' SELECT * FROM Medidas (usado en fc_rpt_FacturasDia)
Public Class dtoOrdenesCompraSelect
    Public Property IdOrden As Integer
    Public Property Descripcion As String
    Public Property IdSuplidor As Integer
End Class

Public Class dtoRecepcionesList
    Public Property IdRecepcion As Integer
    Public Property NumRecepcion As String
    Public Property FecRecepcion As String
    Public Property IdOrden As Integer
    Public Property NumOrden As String
    Public Property IdSuplidor As Integer
    Public Property Suplidor As String
    Public Property SubTotal As Decimal
    Public Property TotalITBIS As Decimal
    Public Property Total As Decimal
    Public Property Estado As String
    Public Property Observacion As String
End Class

Public Class dtoRecepcionesEdit
    Public Property IdRecepcion As Integer
    Public Property NumRecepcion As String
    Public Property IdOrden As Integer
    Public Property NumOrden As String
    Public Property IdSuplidor As Integer
    Public Property Suplidor As String
    Public Property FecRecepcion As String
    Public Property Observacion As String
    Public Property SubTotal As Decimal
    Public Property TotalITBIS As Decimal
    Public Property Total As Decimal
    Public Property Estado As String
End Class

Public Class dtoRecepcionesDetList
    Public Property IdDetalle As Integer
    Public Property IdRecepcion As Integer
    Public Property IdProducto As Integer
    Public Property Codigo As String
    Public Property Descripcion As String
    Public Property CantOrdenada As Decimal
    Public Property CantRecibida As Decimal
    Public Property PrecioUnit As Decimal
    Public Property PorcITBIS As Decimal
    Public Property MontoITBIS As Decimal
    Public Property Subtotal As Decimal
End Class

' ============================================================
' Fase 5 - Stock, Kardex, Ajuste Inventario
' ============================================================

Public Class dtoStockActualList
    Public Property IdProducto As Integer
    Public Property Codigo As String
    Public Property Descripcion As String
    Public Property DescCategoria As String
    Public Property DescMarca As String
    Public Property TipMedida As String
    Public Property PrecioVenta As Decimal
    Public Property StockMinimo As Decimal
    Public Property StockReorden As Decimal
    Public Property StockActual As Decimal
    Public Property Alerta As String
    Public Property Estado As String
End Class

Public Class dtoKardexList
    Public Property IdMovimiento As Integer
    Public Property FecMovimiento As String
    Public Property Tipo As String
    Public Property RefTipo As String
    Public Property Comentario As String
    Public Property Entrada As Decimal
    Public Property Salida As Decimal
    Public Property Saldo As Decimal
    Public Property Usuario As String
End Class

Public Class dtoAjusteInventarioList
    Public Property IdMovimiento As Integer
    Public Property FecMovimiento As String
    Public Property Codigo As String
    Public Property Producto As String
    Public Property Tipo As String
    Public Property Cantidad As Decimal
    Public Property Comentario As String
    Public Property Usuario As String
End Class

' ============================================================
' Fase 6 - Reportes
' ============================================================

Public Class dtoRptComprasSuplidor
    Public Property IdSuplidor As Integer
    Public Property Suplidor As String
    Public Property NumRecepciones As Integer
    Public Property SubTotal As Decimal
    Public Property TotalITBIS As Decimal
    Public Property Total As Decimal
End Class

Public Class dtoRptOrdenesCompra
    Public Property NumOrden As String
    Public Property FecOrden As String
    Public Property FecVencimiento As String
    Public Property Suplidor As String
    Public Property SubTotal As Decimal
    Public Property TotalITBIS As Decimal
    Public Property Total As Decimal
    Public Property Estado As String
End Class

Public Class dtoRptRecepciones
    Public Property NumRecepcion As String
    Public Property FecRecepcion As String
    Public Property NumOrden As String
    Public Property Suplidor As String
    Public Property SubTotal As Decimal
    Public Property TotalITBIS As Decimal
    Public Property Total As Decimal
    Public Property Estado As String
End Class

' ============================================================
' Fase 7 - Ventas de Productos
' ============================================================

Public Class dtoVentasProductosList
    Public Property IdVenta As Integer
    Public Property NumVenta As String
    Public Property Cliente As String
    Public Property FecVenta As String
    Public Property SubTotal As Decimal
    Public Property TotalITBIS As Decimal
    Public Property Total As Decimal
    Public Property Estado As String
End Class

Public Class dtoVentasProductosEdit
    Public Property IdVenta As Integer
    Public Property NumVenta As String
    Public Property Cliente As String
    Public Property FecVenta As String
    Public Property Observacion As String
    Public Property SubTotal As Decimal
    Public Property TotalITBIS As Decimal
    Public Property Total As Decimal
    Public Property Estado As String
End Class

Public Class dtoVentasProductosDetList
    Public Property IdDetalle As Integer
    Public Property IdVenta As Integer
    Public Property IdProducto As Integer
    Public Property Codigo As String
    Public Property Descripcion As String
    Public Property Cantidad As Decimal
    Public Property PrecioUnit As Decimal
    Public Property PorcITBIS As Decimal
    Public Property MontoITBIS As Decimal
    Public Property Subtotal As Decimal
    Public Property StockActual As Decimal
End Class

Public Class dtoMedidaRow
    Public Property IdCompania As Integer
    Public Property IdMedida As Integer
    Public Property NoTanque As Integer
    Public Property MedidaTanque As Decimal
    Public Property TipCombustible As Integer
    Public Property FecMedida As Date
    Public Property BombaIni As Integer
    Public Property BombaFin As Integer
    Public Property TanqueIni As Decimal
    Public Property TanqueFin As Decimal
    Public Property Precio As Decimal
    Public Property Estado As String
End Class

' Cuentas bancarias para combos (IgCuentas + IgBancos)
Public Class dtoIgCuentaCombo
    Public Property IdCuenta As Integer
    Public Property DescCuenta As String
    Public Property NumCuenta As String
    Public Property NombreBanco As String
    Public Property Moneda As String
    Public Property Estado As String
End Class

' spIgMovimientos_List
Public Class dtoIgMovimientoList
    Public Property IdMovimiento As Long
    Public Property IdCuenta As Integer
    Public Property DescCuenta As String
    Public Property NumCuenta As String
    Public Property NombreBanco As String
    Public Property Moneda As String
    Public Property FechaMovimiento As String
    Public Property TipoMovimiento As String
    Public Property DescTipo As String
    Public Property MontoFirmado As Decimal
    Public Property NumeroReferencia As String
    Public Property Concepto As String
    Public Property Beneficiario As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' spIgMovimientos_Edit
Public Class dtoIgMovimientoEdit
    Public Property IdMovimiento As Long
    Public Property IdCuenta As Integer
    Public Property FechaMovimiento As String
    Public Property TipoMovimiento As String
    Public Property DescTipo As String
    Public Property Monto As Decimal
    Public Property NumeroReferencia As String
    Public Property Concepto As String
    Public Property Beneficiario As String
    Public Property IdCuentaContraparte As Integer?
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property Observacion As String
    Public Property OrigenTabla As String
    Public Property IdOrigen As Long?
End Class

' ============================================================
' IG Fase 3: Cuentas contables, Cajas, Comprobantes, Conciliacion
' ============================================================

' spIgCuentasContables_List / _Edit
Public Class dtoIgCuentaContable
    Public Property IdCuentaContable As Integer
    Public Property Codigo As String
    Public Property Nombre As String
    Public Property TipoCuenta As String
    Public Property AceptaMovimiento As Boolean
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' spIgCajas_List / _Edit
Public Class dtoIgCaja
    Public Property IdCaja As Integer
    Public Property Codigo As String
    Public Property Nombre As String
    Public Property Responsable As String
    Public Property Moneda As String
    Public Property SaldoInicial As Decimal
    Public Property Balance As Decimal
    Public Property IdCuentaContable As Integer?
    Public Property CuentaContable As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' spIgMovimientosCaja_List
Public Class dtoIgMovCajaList
    Public Property IdMovimientoCaja As Long
    Public Property IdCaja As Integer
    Public Property NombreCaja As String
    Public Property Moneda As String
    Public Property FechaMovimiento As String
    Public Property TipoMovimiento As String
    Public Property MontoFirmado As Decimal
    Public Property Concepto As String
    Public Property OrigenTabla As String
    Public Property IdOrigen As Long?
    Public Property IdComprobanteContable As Long?
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' spIgMovimientosCaja_Edit
Public Class dtoIgMovCajaEdit
    Public Property IdMovimientoCaja As Long
    Public Property IdCaja As Integer
    Public Property FechaMovimiento As String
    Public Property TipoMovimiento As String
    Public Property Monto As Decimal
    Public Property Concepto As String
    Public Property IdCuentaContableContra As Integer?
    Public Property OrigenTabla As String
    Public Property IdOrigen As Long?
    Public Property IdComprobanteContable As Long?
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property Observacion As String
End Class

' spIgComprobantes_List / _Edit
Public Class dtoIgComprobante
    Public Property IdComprobante As Long
    Public Property Numero As Integer
    Public Property Fecha As String
    Public Property Concepto As String
    Public Property OrigenTabla As String
    Public Property IdOrigen As Long?
    Public Property TotalDebito As Decimal
    Public Property TotalCredito As Decimal
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property Observacion As String
End Class

' spIgComprobantes_Detalle
Public Class dtoIgComprobanteDetalle
    Public Property Linea As Integer
    Public Property Codigo As String
    Public Property Nombre As String
    Public Property Debito As Decimal
    Public Property Credito As Decimal
    Public Property Descripcion As String
End Class

' spIgConciliaciones_List
Public Class dtoIgConciliacionList
    Public Property IdConciliacion As Long
    Public Property IdCuenta As Integer
    Public Property DescCuenta As String
    Public Property NumCuenta As String
    Public Property NombreBanco As String
    Public Property Moneda As String
    Public Property FechaCorte As String
    Public Property SaldoEstadoBancario As Decimal
    Public Property SaldoLibros As Decimal?
    Public Property Diferencia As Decimal?
    Public Property Estado As String
    Public Property DescEstado As String
End Class

' spIgConciliaciones_Totales
Public Class dtoIgConciliacionTotales
    Public Property IdConciliacion As Long
    Public Property IdCuenta As Integer
    Public Property FechaCorte As String
    Public Property SaldoEstadoBancario As Decimal
    Public Property SaldoLibros As Decimal
    Public Property Diferencia As Decimal
    Public Property Estado As String
End Class

' spIgConciliaciones_Pendientes
Public Class dtoIgConcPendiente
    Public Property IdMovimiento As Long
    Public Property FechaMovimiento As String
    Public Property TipoMovimiento As String
    Public Property DescTipo As String
    Public Property NumeroReferencia As String
    Public Property Concepto As String
    Public Property MontoFirmado As Decimal
    Public Property Marcado As Boolean
End Class

' ============================================================
' IG Fase 4: Reportes
' ============================================================

' spIgRpt_EstadoCuenta / spIgRpt_EstadoCaja (la fila Orden = 0 es el SALDO ANTERIOR)
Public Class dtoIgRptMovimiento
    Public Property Orden As Integer
    Public Property IdMovimiento As Long?
    Public Property Fecha As String
    Public Property DescTipo As String
    Public Property NumeroReferencia As String
    Public Property Concepto As String
    Public Property Entrada As Decimal
    Public Property Salida As Decimal
    Public Property Saldo As Decimal
    Public Property Conciliado As Boolean
End Class

' spIgRpt_LibroDiario
Public Class dtoIgRptLibro
    Public Property Fecha As String
    Public Property Numero As Integer
    Public Property Concepto As String
    Public Property Codigo As String
    Public Property Nombre As String
    Public Property Debito As Decimal
    Public Property Credito As Decimal
    Public Property Estado As String
End Class

' spIgRpt_Balanza
Public Class dtoIgRptBalanza
    Public Property Codigo As String
    Public Property Nombre As String
    Public Property TipoCuenta As String
    Public Property SaldoAnterior As Decimal
    Public Property Debitos As Decimal
    Public Property Creditos As Decimal
    Public Property SaldoFinal As Decimal
End Class

' spIgApertura_Pendientes: saldos iniciales por llevar al asiento de apertura
Public Class dtoIgAperturaPendiente
    Public Property Origen As String
    Public Property Id As Integer
    Public Property Descripcion As String
    Public Property Moneda As String
    Public Property SaldoInicial As Decimal
    Public Property CuentaContable As String
    Public Property Incluible As Boolean
End Class

' ============================================================
' IG Fase 6: modelo normalizado (catalogos, operaciones)
' ============================================================

' Elemento generico de combo
Public Class dtoIgItem
    Public Property Id As Integer
    Public Property Descripcion As String
End Class

' spIgTiposEstados_List / _Edit, spIgTiposOperaciones_List / _Edit
Public Class dtoIgTipoSimple
    Public Property Id As Integer
    Public Property Descripcion As String
End Class

' spIgTiposCuentas_List / _Edit
Public Class dtoIgTipoCuenta
    Public Property Id As Integer
    Public Property Nombre As String
    Public Property Orden As Integer
    Public Property Estado As Integer
    Public Property DescEstado As String
End Class

' spIgTiposDocumentos_List / _Edit
Public Class dtoIgTipoDocumento
    Public Property Id As Integer
    Public Property IdTipDoc As String
    Public Property Descripcion As String
    Public Property Estado As Integer
    Public Property DescEstado As String
End Class

' spIgGrupos_list / _Edit
Public Class dtoIgGrupo
    Public Property IdCompania As Integer
    Public Property IdGrupo As Integer
    Public Property Descripcion As String
    Public Property Estado As Integer
    Public Property DescEstado As String
End Class

' spIgConceptos_list / _Edit
Public Class dtoIgConceptoItem
    Public Property IdConcepto As Integer
    Public Property IdCompania As Integer
    Public Property Descripcion As String
    Public Property Origen As Integer
    Public Property DescOrigen As String
    Public Property IdGrupo As Integer
    Public Property DescGrupo As String
    Public Property IdCuentaIng As Integer?
    Public Property DescCuentaIng As String
    Public Property IdTipFactura As Integer?
    Public Property DescTipFactura As String
    Public Property Estado As Integer
    Public Property DescEstado As String
End Class

' spIgOperaciones_List
Public Class dtoIgOperacionItem
    Public Property IdOperacion As Integer
    Public Property IdCompania As Integer
    Public Property Numero As Integer
    Public Property Fecha As String
    Public Property IdTipoDocumento As Integer
    Public Property IdTipDoc As String
    Public Property DescTipDoc As String
    Public Property Origen As Integer
    Public Property DescOrigen As String
    Public Property IdConcepto As Integer
    Public Property DescConcepto As String
    Public Property CategoriaId As Integer
    Public Property DescGrupo As String
    Public Property CuentaId As Integer
    Public Property DescCuenta As String
    Public Property Beneficiario As String
    Public Property Nota As String
    Public Property Importe As Decimal
    Public Property EsAutomatica As Boolean
    Public Property Ingresos As Decimal
    Public Property Gastos As Decimal
    Public Property Estado As Integer
    Public Property DescEstado As String
End Class

' spIgOperaciones_Edit
Public Class dtoIgOperacionDet
    Public Property IdOperacion As Integer
    Public Property IdCompania As Integer
    Public Property Numero As Integer
    Public Property Fecha As String
    Public Property IdTipoDocumento As Integer
    Public Property IdTipDoc As String
    Public Property DescTipDoc As String
    Public Property Origen As Integer
    Public Property DescOrigen As String
    Public Property IdConcepto As Integer
    Public Property DescConcepto As String
    Public Property CategoriaId As Integer
    Public Property CuentaId As Integer
    Public Property Beneficiario As String
    Public Property Nota As String
    Public Property Importe As Decimal
    Public Property EsAutomatica As Boolean
    Public Property Estado As Integer
    Public Property DescEstado As String
End Class

' spIgIngresosAuto
Public Class dtoIgCargaAuto
    Public Property Cargadas As Integer
    Public Property SinConcepto As Integer
    Public Property SinCuenta As Integer
End Class

' sp_igop_rpt_Dias: matriz concepto x dia del mes (Grupo 1 = ingresos, 2 = gastos)
Public Class dtoIgRptDiaMatriz
    Public Property Grupo As Integer
    Public Property IdConcepto As Integer
    Public Property Descripcion As String
    Public Property Dia01 As Decimal
    Public Property Dia02 As Decimal
    Public Property Dia03 As Decimal
    Public Property Dia04 As Decimal
    Public Property Dia05 As Decimal
    Public Property Dia06 As Decimal
    Public Property Dia07 As Decimal
    Public Property Dia08 As Decimal
    Public Property Dia09 As Decimal
    Public Property Dia10 As Decimal
    Public Property Dia11 As Decimal
    Public Property Dia12 As Decimal
    Public Property Dia13 As Decimal
    Public Property Dia14 As Decimal
    Public Property Dia15 As Decimal
    Public Property Dia16 As Decimal
    Public Property Dia17 As Decimal
    Public Property Dia18 As Decimal
    Public Property Dia19 As Decimal
    Public Property Dia20 As Decimal
    Public Property Dia21 As Decimal
    Public Property Dia22 As Decimal
    Public Property Dia23 As Decimal
    Public Property Dia24 As Decimal
    Public Property Dia25 As Decimal
    Public Property Dia26 As Decimal
    Public Property Dia27 As Decimal
    Public Property Dia28 As Decimal
    Public Property Dia29 As Decimal
    Public Property Dia30 As Decimal
    Public Property Dia31 As Decimal
    Public Property Total As Decimal
End Class
