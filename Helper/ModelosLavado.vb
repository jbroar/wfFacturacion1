' Clases de datos del modulo de lavado (Pages\LV). Las propiedades coinciden con las
' columnas que devuelven los procedimientos sp_Serv* para que Dapper las llene solo.

Public Class dtoLvServicio
    Public Property IdServicio As Integer
    Public Property Descripcion As String
    Public Property EsLavado As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoLvLavador
    Public Property Id As Integer
    Public Property Nombre As String
    Public Property Documento As String
    Public Property Estado As String
    Public Property DescEstado As String

    ' Cedula para presentar: ___-_______-_  (en la base se guarda sin guiones)
    Public ReadOnly Property DocumentoEditado As String
        Get
            Return ClsFunciones.EditarCedula(Documento)
        End Get
    End Property
End Class

Public Class dtoLvCliente
    Public Property IdCliente As Integer
    Public Property Documento As String
    Public Property NombreComp As String
    Public Property Direccion As String
    Public Property Contacto As String
    Public Property Telefono As String
    Public Property Celular As String
    Public Property Correo As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoLvVehiculo
    Public Property IdVehiculo As Integer
    Public Property IdCliente As Integer
    Public Property CodVehiculo As String
    Public Property Placa As String
    Public Property Marca As String
    Public Property Modelo As String
    Public Property Ano As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoLvPrecio
    Public Property IdServicio As Integer
    Public Property Descripcion As String
    Public Property Precio As Decimal
End Class

Public Class dtoLvTipoComprobante
    Public Property IdTipoComprobante As Integer
    Public Property Codigo As String
    Public Property Descripcion As String
End Class

Public Class dtoLvFacturaDia
    Public Property IdFactura As Integer
    Public Property NumFactura As Integer
    Public Property FecFactura As Date
    Public Property IdCliente As Integer
    Public Property NombreComp As String
    Public Property IdVehiculo As Integer
    Public Property Placa As String
    Public Property Chofer As String
    Public Property Condicion As Integer
    Public Property Venta As String
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Comentario As String
    Public Property Estado As String
    Public Property DescEstado As String
End Class

Public Class dtoLvFacturaRpt
    Public Property IdFactura As Integer
    Public Property NumFactura As Integer
    Public Property FecFactura As Date
    Public Property IdCliente As Integer
    Public Property NombreComp As String
    Public Property IdVehiculo As Integer
    Public Property Placa As String
    Public Property Chofer As String
    Public Property Condicion As String
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Comentario As String
    Public Property Estado As String
    Public Property DescEstado As String
    Public Property NCF As String
    Public Property IdTipoComprobante As Integer?
    Public Property TipoComprobanteCodigo As String
    Public Property ComprobanteFechaVencimiento As Date?
    Public Property TipoComprobanteDescripcion As String
    Public Property FiscalDocumentoTipo As String
    Public Property FiscalDocumento As String
    Public Property FiscalNombre As String
End Class

Public Class dtoLvFacturaDetalle
    Public Property IdServivio As Integer
    Public Property Descripcion As String
    Public Property Importe As Decimal
End Class

Public Class dtoLvPendiente
    Public Property IdFactura As Integer
    Public Property NumFactura As Integer
    Public Property FecFactura As Date
    Public Property IdCliente As Integer
    Public Property NombreComp As String
    Public Property IdVehiculo As Integer
    Public Property Placa As String
    Public Property Chofer As String
    Public Property Importe As Decimal
    Public Property Cobrado As Decimal
    Public Property Pendiente As Decimal
End Class

Public Class dtoLvFacturaCreada
    Public Property IdFactura As Integer
    Public Property NumFactura As Integer
    Public Property NCF As String
End Class

Public Class dtoLvReciboCreado
    Public Property IdRecibo As Integer
    Public Property NumRecibo As Integer
End Class
