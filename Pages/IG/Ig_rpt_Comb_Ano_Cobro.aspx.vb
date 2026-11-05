Imports Dapper
Imports Microsoft.Reporting.WebForms

Partial Public Class Ig_rpt_Comb_Ano_Cobro
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "Ig_rpt_Comb_Ano_Cobro.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Me.Page.IsPostBack Then
            refrescar()
        End If
        lblMensaje.Text = Nothing
    End Sub

    Private Sub refrescar()
        tbFecDesde.Text = Nothing
        tbFecHasta.Text = Nothing
        tbFichaDesde.Text = Nothing
        tbFichaHasta.Text = Nothing
        divFormulario.Visible = True
        divReporte.Visible = False
        tbFichaDesde.Focus()
    End Sub

    Protected Sub btnProcesar_Click(sender As Object, e As EventArgs) Handles btnProcesar.Click
        mcrearreporte()
    End Sub

    Sub mcrearreporte()
        Try
            If tbFecDesde.Text = Nothing OrElse tbFecDesde.Text.Trim() = "" Then
                lblMensaje.Text = "Fecha Desde es requerida"
                tbFecDesde.Focus()
                Return
            End If

            Dim Fecha1 As Date = CDate(tbFecDesde.Text)
            Dim Fecha2 As Date = CDate(tbFecHasta.Text)
            Dim f1 As String = Format(Fecha1, "dd/MM/yyyy")
            Dim f2 As String = Format(Fecha2, "dd/MM/yyyy")

            Using db = DbConnectionFactory.CrearConexion()
                Dim letrero As String = String.Format("CUADRO COBRO COMBUSTIBLES PERIODO {0} AL {1}", f1, f2)

                Dim q = db.Query(Of dtoIgCombAno)("EXEC sp_igop_rpt_Comb_Ano_Cobro @IdCompania, @FichaDesde, @FichaHasta, @FecDesde, @FecHasta",
                                 New With {.IdCompania = pCompania,
                                           .FichaDesde = tbFichaDesde.Text,
                                           .FichaHasta = tbFichaHasta.Text,
                                           .FecDesde = Fecha1,
                                           .FecHasta = Fecha2}).ToList()

                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/IG/igop_Comb_Ano_Cobro.rdlc")
                ReportViewer1.LocalReport.DataSources.Clear()
                ReportViewer1.LocalReport.DataSources.Add(New ReportDataSource("DataSet1", q))
                ReportViewer1.LocalReport.SetParameters(New ReportParameter("letrero", letrero))
                ReportViewer1.LocalReport.Refresh()
            End Using

            divFormulario.Visible = False
            divReporte.Visible = True
        Catch ex As Exception
            lblMensaje.Text = "Mensaje de Excepcion..." & ex.Message
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnSalir_Click(sender As Object, e As EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
