Imports Dapper
Imports Microsoft.Reporting.WebForms

Partial Public Class Ig_rpt_Conceptos
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "Ig_rpt_Conceptos.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Me.Page.IsPostBack Then refrescar()
        lblMensaje.Text = Nothing
    End Sub

    Private Sub refrescar()
        divFormulario.Visible = True : divReporte.Visible = False
    End Sub

    Protected Sub btnProcesar_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnProcesar.Click
        mcrearreporte()
    End Sub

    Sub mcrearreporte()
        Try
            divFormulario.Visible = False : divReporte.Visible = True
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of dtoIgrptConceptos)("EXEC sp_igop_rpt_Conceptos @IdCompania",
                                 New With {.IdCompania = pCompania}).ToList()
                Dim letrero As String = "LISTA DE CONCEPTOS"
                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/IG/igop_Conceptos.rdlc")
                ReportViewer1.LocalReport.DataSources.Clear()
                ReportViewer1.LocalReport.DataSources.Add(New ReportDataSource("DataSet1", q))
                ReportViewer1.LocalReport.SetParameters(New ReportParameter("letrero", letrero))
                ReportViewer1.LocalReport.Refresh()
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Mensaje de Excepcion..." & ex.Message
            Return
        End Try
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
