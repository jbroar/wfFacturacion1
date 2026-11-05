
Partial Public Class Login
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ' Login legacy deshabilitado: el sistema usa exclusivamente Main.aspx como punto de acceso
        Response.Redirect("~/Main.aspx", True)
    End Sub

End Class
