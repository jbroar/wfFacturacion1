Imports Dapper
Imports Microsoft.Reporting.WebForms

' Resumen de ingresos y gastos del periodo, documento por documento (grupo 1 ingresos, 2 gastos).
' Usa sp_igop_rpt_Mes y el reporte igop_Periodos.rdlc. La cuenta se elige de IgCuentas (0 = todas):
' ya no se decide el informe segun el numero de cuenta.
Partial Public Class ig_rpt_Mes
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "ig_rpt_Mes.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Me.Page.IsPostBack Then
            Try
                IgCombos.CuentasBancarias(DrpCuentas, pCompania, "Todas las cuentas")
            Catch ex As Exception
                lblMensaje.Text = "No se pudo cargar la lista de cuentas. (" & ex.Message & ")"
            End Try
            tbFecDesde.Text = New Date(Date.Today.Year, Date.Today.Month, 1).ToString("yyyy-MM-dd")
            tbFecHasta.Text = Date.Today.ToString("yyyy-MM-dd")
            divFormulario.Visible = True : divReporte.Visible = False
        End If
        lblMensaje.Text = Nothing
    End Sub

    Protected Sub btnProcesar_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnProcesar.Click
        mcrearreporte()
    End Sub

    Sub mcrearreporte()
        Dim desde, hasta As Date
        If Not Date.TryParse(tbFecDesde.Text, desde) OrElse Not Date.TryParse(tbFecHasta.Text, hasta) Then
            lblMensaje.Text = "Indique un rango de fechas valido."
            Return
        End If
        If desde > hasta Then
            lblMensaje.Text = "La fecha desde no puede ser mayor que hasta."
            Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of dtoIgrptMes)("EXEC sp_igop_rpt_Mes @IdCompania, @Cuenta, @FecDesde, @FecHasta",
                             New With {.IdCompania = pCompania, .Cuenta = CInt(DrpCuentas.SelectedValue),
                                       .FecDesde = desde, .FecHasta = hasta}).ToList()
                Dim letrero As String = "RESUMEN DE INGRESOS Y GASTOS DEL " & Format(desde, "dd/MM/yyyy") & " AL " & Format(hasta, "dd/MM/yyyy") &
                                        " - " & DrpCuentas.SelectedItem.Text
                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/IG/igop_Periodos.rdlc")
                ReportViewer1.LocalReport.DataSources.Clear()
                ReportViewer1.LocalReport.DataSources.Add(New ReportDataSource("DataSet1", q))
                ReportViewer1.LocalReport.SetParameters(New ReportParameter("letrero", letrero))
                ReportViewer1.LocalReport.Refresh()
            End Using
            divFormulario.Visible = False : divReporte.Visible = True
        Catch ex As Exception
            lblMensaje.Text = "Mensaje de Excepcion..." & ex.Message
            Return
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        divFormulario.Visible = True : divReporte.Visible = False
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub
End Class
