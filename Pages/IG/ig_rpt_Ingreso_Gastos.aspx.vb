Imports Dapper
Imports Microsoft.Reporting.WebForms

Partial Public Class Ig_rpt_Ingreso_Gastos
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "Ig_rpt_Ingreso_Gastos.aspx"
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
        IgCombos.CuentasBancarias(DrpCuentas, pCompania, "Todas las cuentas")
        tbFecDesde.Text = Nothing : tbFecHasta.Text = Nothing
        divFormulario.Visible = True : divReporte.Visible = False
        DrpCuentas.Focus()
    End Sub

    Protected Sub btnProcesar_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnProcesar.Click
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
            Dim d1 As Date = CDate(tbFecDesde.Text)
            Dim d2 As Date = CDate(tbFecHasta.Text)
            Dim f1 As String = Format(d1, "dd/MM/yyyy")
            Dim f2 As String = Format(d2, "dd/MM/yyyy")
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of dtoIgrptIngresosGastos)("EXEC sp_igop_rpt_Ingresos_Gastos_Cta @IdCompania, @Cuenta, @FecDesde, @FecHasta",
                                 New With {.IdCompania = pCompania, .Cuenta = CInt(DrpCuentas.SelectedValue),
                                           .FecDesde = d1, .FecHasta = d2}).ToList()
                Dim letrero As String = String.Format("LISTA DE INGRESOS Y GASTOS PERIODO {0} AL {1} CUENTA [{2}]", f1, f2, DrpCuentas.SelectedItem.Text)
                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/IG/igop_Ingresos_Gastos.rdlc")
                ReportViewer1.LocalReport.DataSources.Clear()
                ReportViewer1.LocalReport.DataSources.Add(New ReportDataSource("DataSet1", q))
                ReportViewer1.LocalReport.SetParameters(New ReportParameter("letrero", letrero))
                ReportViewer1.LocalReport.Refresh()
            End Using
            divFormulario.Visible = False : divReporte.Visible = True
        Catch ex As Exception
            lblMensaje.Text = "Mensaje de Excepcion..." & ex.Message
            DrpCuentas.Focus()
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
