Imports System.Configuration

Partial Public Class base_Facturacion
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Request.IsAuthenticated Then
            'Response.Redirect("~/Main.aspx")
        End If
    End Sub

End Class
