Imports System.Globalization
Imports System.Text

' Exportacion de reportes IG a CSV (UTF-8 con BOM para que Excel respete los acentos)
Public Class IgCsv

    Public Shared Function Num(ByVal valor As Decimal) As String
        Return valor.ToString("0.00", CultureInfo.InvariantCulture)
    End Function

    Private Shared Function Campo(ByVal texto As String) As String
        If texto Is Nothing Then Return ""
        Return """" & texto.Replace("""", """""") & """"
    End Function

    Public Shared Sub Enviar(ByVal resp As System.Web.HttpResponse, ByVal nombreArchivo As String,
                             ByVal cabeceras As String(), ByVal filas As List(Of String()))
        Dim sb As New StringBuilder()
        sb.AppendLine(String.Join(",", cabeceras.Select(Function(h) Campo(h))))
        For Each fila In filas
            sb.AppendLine(String.Join(",", fila.Select(Function(c) Campo(c))))
        Next

        Dim bytes As Byte() = New UTF8Encoding(True).GetPreamble().Concat(Encoding.UTF8.GetBytes(sb.ToString())).ToArray()
        resp.Clear()
        resp.ContentType = "text/csv"
        resp.AddHeader("Content-Disposition", "attachment; filename=" & nombreArchivo)
        resp.BinaryWrite(bytes)
        resp.End()
    End Sub

End Class
