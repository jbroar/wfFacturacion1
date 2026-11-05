Imports System.Drawing.Printing

' Lista las impresoras instaladas en el servidor donde corre la aplicacion.
' El navegador no permite enumerar las impresoras del cliente; al imprimir, el cuadro de dialogo del navegador muestra las suyas.
Partial Public Class uc_Impresoras
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        ' Se carga siempre: el control vive dentro de un div oculto que se muestra tras el postback del reporte
        CargarImpresoras()
    End Sub

    Public ReadOnly Property ImpresoraSeleccionada() As String
        Get
            Return drpImpresoras.SelectedValue
        End Get
    End Property

    Private Sub CargarImpresoras()
        drpImpresoras.Items.Clear()
        Try
            Dim predeterminada As String = New PrinterSettings().PrinterName
            For Each nombre As String In PrinterSettings.InstalledPrinters
                Dim texto As String = If(nombre = predeterminada, nombre & " (predeterminada)", nombre)
                drpImpresoras.Items.Add(New ListItem(texto, nombre))
            Next
            If drpImpresoras.Items.Count = 0 Then
                drpImpresoras.Items.Add(New ListItem("No hay impresoras instaladas", ""))
            Else
                Dim item = drpImpresoras.Items.FindByValue(predeterminada)
                If item IsNot Nothing Then item.Selected = True
            End If
            lblImpresoras.Text = drpImpresoras.Items.Count & " impresora(s) en el servidor. Al imprimir, el navegador muestra las de su equipo."
        Catch ex As Exception
            drpImpresoras.Items.Add(New ListItem("No se pudo leer la lista de impresoras", ""))
            lblImpresoras.Text = ex.Message
        End Try
    End Sub

End Class
