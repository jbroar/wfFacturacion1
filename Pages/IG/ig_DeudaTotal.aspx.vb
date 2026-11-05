Imports Dapper

Partial Public Class ig_DeudaTotal
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "ig_DeudaTotal.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then refrescar()
        lblMensaje.Text = Nothing
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of dtoIgDeudaTotal)("EXEC sp_igop_DeudaTotal @IdCompania, @Id",
                                 New With {.IdCompania = pCompania, .Id = 0}).ToList()
                rptDeudaTotal.DataSource = q
                rptDeudaTotal.DataBind()
            End Using
            pnlL_Maestros.Visible = True
            pnlL_Detalles.Visible = False
        Catch ex As Exception
            pnlMensaje.Visible = True
            lblMensaje.Text = "Lista de maestro de Codigos no puede ser presentada. (" & ex.Message & ")"
            Return
        End Try
    End Sub

    Protected Sub rptDeudaTotal_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptDeudaTotal.ItemCommand
        Dim commandArgs() As String = e.CommandArgument.ToString().Split(New Char() {","c})
        Dim pId As Integer = CInt(commandArgs(0).ToString())
        Dim pCliente As String = commandArgs(1).ToString()
        If e.CommandName = "lista" Then
            lblcliente.Text = pCliente
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of dtoIgDeudaTotal)("EXEC sp_igop_DeudaTotal @IdCompania, @Id",
                                 New With {.IdCompania = pCompania, .Id = pId}).ToList()
                rptDeudaDetallda.DataSource = q
                rptDeudaDetallda.DataBind()
            End Using
            pnlL_Detalles.Visible = True
        End If
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub
End Class
