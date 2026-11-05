Imports Microsoft.Reporting.WebForms
Imports System.Drawing.Printing
Imports System.IO

''' <summary>
''' Imprime un LocalReport directamente a la impresora sin mostrar el ReportViewer.
''' </summary>
Public Class Class_Print_Direct_Rdlc

    Public Property printerName As String = String.Empty

    Private _reportBytes As Byte()
    Private _pageIndex As Integer

    Public Sub Run(report As LocalReport)
        Dim deviceInfo As String =
            "<DeviceInfo>" &
            "  <OutputFormat>EMF</OutputFormat>" &
            "  <PageWidth>8.5in</PageWidth>" &
            "  <PageHeight>11in</PageHeight>" &
            "  <MarginTop>0.25in</MarginTop>" &
            "  <MarginLeft>0.25in</MarginLeft>" &
            "  <MarginRight>0.25in</MarginRight>" &
            "  <MarginBottom>0.25in</MarginBottom>" &
            "</DeviceInfo>"

        Dim warnings As Warning() = Nothing
        Dim mimeType As String = String.Empty
        Dim encoding As String = String.Empty
        Dim fileNameExtension As String = String.Empty
        Dim streams As String() = Nothing

        _reportBytes = report.Render("Image", deviceInfo, mimeType, encoding, fileNameExtension, streams, warnings)
        _pageIndex = 0

        Dim pd As New PrintDocument()
        If Not String.IsNullOrEmpty(printerName) Then
            pd.PrinterSettings.PrinterName = printerName
        End If
        AddHandler pd.PrintPage, AddressOf PrintPage
        pd.Print()
    End Sub

    Private Sub PrintPage(sender As Object, e As PrintPageEventArgs)
        Using ms As New MemoryStream(_reportBytes)
            Dim metafile As System.Drawing.Imaging.Metafile = Nothing
            metafile = New System.Drawing.Imaging.Metafile(ms)
            e.Graphics.DrawImage(metafile, e.PageBounds)
        End Using
        _pageIndex += 1
        e.HasMorePages = False
    End Sub

End Class
