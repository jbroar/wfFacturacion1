Imports Dapper
Imports Microsoft.Reporting.WebForms

Partial Public Class Ig_rpt_Cuadro_Anual
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "Ig_rpt_Cuadro_Anual.aspx"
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
        tbFecDesde.Text = Nothing : tbFecHasta.Text = Nothing
        IgCombos.CuentasBancarias(DrpCuentas, pCompania, "Todas las cuentas")
        divFormulario.Visible = True : divReporte.Visible = False
        tbFecDesde.Focus()
    End Sub

    Protected Sub btnProcesar_Click(sender As Object, e As EventArgs) Handles btnProcesar.Click
        mcrearreporte()
    End Sub

    Sub mcrearreporte()
        Try
            If tbFecDesde.Text = Nothing OrElse tbFecDesde.Text.Trim() = "" Then
                lblMensaje.Text = "Fecha Desde es requerida" : tbFecDesde.Focus() : Return
            End If
            If tbFecHasta.Text = Nothing OrElse tbFecHasta.Text.Trim() = "" Then
                lblMensaje.Text = "Fecha Hasta es requerida" : tbFecHasta.Focus() : Return
            End If
            Dim Fecha1 As String = tbFecDesde.Text
            Dim Fecha2 As String = tbFecHasta.Text
            Using db = DbConnectionFactory.CrearConexion()
                Dim letrero As String = String.Format("CUADRO ANUAL DE INGRESOS Y GASTOS PERIODO {0} AL {1}", Fecha1, Fecha2)
                Dim cuenta As String = "CUENTA : " & DrpCuentas.SelectedItem.Text
                Dim balance As Decimal = 0
                Dim q = db.Query(Of dtoIgrptAnos)("EXEC sp_igop_rpt_Anos @IdCompania, @IdCuenta, @FecDesde, @FecHasta",
                                 New With {.IdCompania = pCompania, .IdCuenta = CInt(DrpCuentas.SelectedValue),
                                           .FecDesde = CDate(Fecha1), .FecHasta = CDate(Fecha2)}).ToList()
                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/IG/igop_Anos.rdlc")
                ReportViewer1.LocalReport.DataSources.Clear()
                ReportViewer1.LocalReport.DataSources.Add(New ReportDataSource("DataSet1", q))
                ReportViewer1.LocalReport.SetParameters(New ReportParameter() {
                    New ReportParameter("letrero", letrero),
                    New ReportParameter("cuenta", cuenta),
                    New ReportParameter("balance", balance.ToString())
                })
                ReportViewer1.LocalReport.Refresh()
            End Using
            divFormulario.Visible = False : divReporte.Visible = True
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
