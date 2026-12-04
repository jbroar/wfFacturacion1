Imports System.Text
Imports System.Web

' Tickets del modulo de lavado. Usan la misma plantilla HTML de 80mm que fc_Ventas_Partes
' (facturas) y fc_CobroPartes (recibos): Class_POSPrint.PlantillaTicketHtml.
' Se imprimen con Class_POSPrint.AbrirParaImprimir(Me, html), igual que los demas modulos
' (la impresion directa ESC/POS no funciona desde Azure).
Public Class Class_LavadoPrint

    Public Class LineaRecibo
        Public Property NumFactura As Integer
        Public Property FecFactura As Date
        Public Property Placa As String
        Public Property Cobrado As Decimal
    End Class

    ' ------------------------------------------------------------ utilidades

    Private Shared Function H(ByVal valor As String) As String
        Return HttpUtility.HtmlEncode(If(valor, "").Trim())
    End Function

    Private Shared Function EsCredito(ByVal condicion As String) As Boolean
        Return Not String.IsNullOrWhiteSpace(condicion) AndAlso condicion.Trim().ToUpperInvariant().StartsWith("CRED")
    End Function

    Private Shared Sub Fila(ByVal sb As StringBuilder, ByVal etiqueta As String, ByVal valor As String)
        sb.AppendLine("  <div class='row'><span class='lbl'>" & etiqueta & ":</span><span class='val'>" & H(valor) & "</span></div>")
    End Sub

    ' Direccion y telefono/RNC de la compania de la sesion; el nombre no se imprime (el logo ya lo trae).
    Private Shared Sub Cabecera(ByVal sb As StringBuilder, ByVal conNombre As Boolean)
        sb.AppendLine("<div class='header'>")
        If conNombre Then sb.AppendLine("  <div class='logo'>" & H(Class_Seccion.Compania_Nombre) & "</div>")
        sb.AppendLine("  <div class='sub'>" & H(Class_Seccion.Compania_Direccion) & "<br/>Tel: " & H(Class_Seccion.Compania_Telefono) &
                      " &bull; RNC: " & H(Class_Seccion.Compania_RNC) & "</div>")
        sb.AppendLine("</div>")
    End Sub

    ' ------------------------------------------------------------ factura

    Public Shared Function GenerarFacturaHtml(ByVal f As dtoLvFacturaRpt, ByVal detalle As IEnumerable(Of dtoLvFacturaDetalle),
                                              Optional ByVal letra As String = "") As String
        Dim sb As New StringBuilder()
        Dim credito As Boolean = EsCredito(f.Condicion)
        Dim sinNcf As Boolean = String.IsNullOrWhiteSpace(f.NCF)

        Cabecera(sb, False)
        sb.AppendLine("<div class='text-center'><b>" & f.FecFactura.ToString("dd/MM/yyyy") & "</b></div>")
        sb.AppendLine("<div class='sep'></div>")
        sb.AppendLine("<div class='text-center'><b>" & If(sinNcf AndAlso credito, "CONDUCE DE SERVICIO", "FACTURA SERVICIO") & "</b></div>")
        sb.AppendLine("<div class='text-center'><b>No. " & f.NumFactura & "</b></div>")

        sb.AppendLine("<div class='datos'>")
        If Not sinNcf Then
            Fila(sb, "NCF", f.NCF)
            Fila(sb, "Tipo", (f.TipoComprobanteCodigo & " " & f.TipoComprobanteDescripcion).Trim())
            If Not String.IsNullOrWhiteSpace(f.FiscalDocumento) Then
                Fila(sb, "Fiscal", (f.FiscalDocumentoTipo & " " & ClsFunciones.EditarCedula(f.FiscalDocumento)).Trim())
                If Not String.IsNullOrWhiteSpace(f.FiscalNombre) Then Fila(sb, "Nombre", f.FiscalNombre)
            End If
            If f.ComprobanteFechaVencimiento.HasValue Then Fila(sb, "Vence", f.ComprobanteFechaVencimiento.Value.ToString("dd/MM/yyyy"))
        End If
        Fila(sb, "Cliente", f.NombreComp)
        Fila(sb, "Placa", f.Placa)
        Fila(sb, "Chofer", f.Chofer)
        Fila(sb, "Condicion", If(credito, "CREDITO", "EFECTIVO"))
        sb.AppendLine("</div>")
        sb.AppendLine("<div class='sep'></div>")

        sb.AppendLine("<table>")
        sb.AppendLine("  <thead><tr><th>Descripcion</th><th class='text-right'>Total</th></tr></thead>")
        sb.AppendLine("  <tbody>")
        Dim total As Decimal = 0
        For Each d In detalle
            sb.AppendLine("    <tr><td class='descripcion'>" & H(d.Descripcion) & "</td><td class='text-right'>" & d.Importe.ToString("N2") & "</td></tr>")
            total += d.Importe
        Next
        sb.AppendLine("  </tbody>")
        sb.AppendLine("</table>")
        sb.AppendLine("<div class='sep-bold'></div>")
        sb.AppendLine("<div class='total-box'><span class='total-lbl'>TOTAL RD$</span><span class='total-val'>" & total.ToString("N2") & "</span></div>")

        Return Class_POSPrint.PlantillaTicketHtml("Factura servicio " & f.NumFactura, sb.ToString(), letra)
    End Function

    ' ------------------------------------------------------------ recibo

    Public Shared Function GenerarReciboHtml(ByVal numRecibo As Integer, ByVal fecha As Date, ByVal cliente As String,
                                             ByVal lineas As IEnumerable(Of LineaRecibo), ByVal importe As Decimal,
                                             ByVal letra As String, Optional ByVal comentario As String = "") As String
        Dim sb As New StringBuilder()

        Cabecera(sb, False)
        sb.AppendLine("<div class='text-center'><b>" & fecha.ToString("dd/MM/yyyy") & "</b></div>")
        sb.AppendLine("<div class='sep'></div>")
        sb.AppendLine("<div class='text-center'><b>RECIBO DE COBRO SERVICIO</b></div>")
        sb.AppendLine("<div class='text-center'><b>No. " & numRecibo & "</b></div>")

        sb.AppendLine("<div class='datos'>")
        Fila(sb, "Cliente", cliente)
        sb.AppendLine("</div>")
        sb.AppendLine("<div class='sep'></div>")

        sb.AppendLine("<table>")
        sb.AppendLine("  <thead><tr><th class='text-center'>#</th><th>Factura</th><th>Fecha</th><th>Placa</th><th class='text-right'>Cobrado</th></tr></thead>")
        sb.AppendLine("  <tbody>")
        Dim seq As Integer = 0
        For Each l In lineas
            seq += 1
            sb.AppendLine("    <tr><td class='text-center'>" & seq & "</td><td>" & l.NumFactura & "</td><td>" & l.FecFactura.ToString("dd/MM/yyyy") &
                          "</td><td>" & H(l.Placa) & "</td><td class='text-right'>" & l.Cobrado.ToString("N2") & "</td></tr>")
        Next
        sb.AppendLine("  </tbody>")
        sb.AppendLine("</table>")
        sb.AppendLine("<div class='total-box'><span class='total-lbl'>TOTAL RD$</span><span class='total-val'>" & importe.ToString("N2") & "</span></div>")
        If Not String.IsNullOrWhiteSpace(comentario) Then sb.AppendLine("<div class='nota'>Nota: " & H(comentario) & "</div>")

        Return Class_POSPrint.PlantillaTicketHtml("Recibo " & numRecibo, sb.ToString(), letra)
    End Function

End Class
