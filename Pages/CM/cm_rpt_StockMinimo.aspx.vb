Imports Dapper

Partial Public Class cm_rpt_StockMinimo
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            Buscar()
        End If
        lblMensaje.Text = Nothing
    End Sub

    Private Sub Buscar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim soloVacios As Integer = If(chkSoloCriticos.Checked, 1, 0)
                Dim lista = db.Query(Of dtoStockActualList)(
                    "EXEC sp_rpt_StockMinimo @IdCompania, @SoloVacios",
                    New With {.IdCompania = pCompania, .SoloVacios = soloVacios}).ToList()

                rptResultados.DataSource = lista
                rptResultados.DataBind()
                lblTotal.Text = lista.Count.ToString
                divResultados.Visible = True
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al generar reporte. (" & ex.Message & ")"
            pnlMensaje.Visible = True
        End Try
    End Sub

    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        Buscar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
