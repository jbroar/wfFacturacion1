Imports Dapper
Imports Microsoft.Reporting.WebForms

Partial Public Class fc_rpt_FacturasFechas
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "rpt_FacturasFechas.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            refrescar()
        End If
        lblMensaje.Text = Nothing
    End Sub

    Private Sub refrescar()
        divFormulario.Visible = True
        divReporte.Visible = False
        btnProcesar.Visible = True
        tbFecDesde.Text = Today.Date.ToString("yyyy-MM-dd")
        tbFecHasta.Text = Today.Date.ToString("yyyy-MM-dd")
        tbFecDesde.Focus()
    End Sub

    Protected Sub btnProcesar_Click(sender As Object, e As EventArgs) Handles btnProcesar.Click
        mcrearreporte()
    End Sub

    Sub mcrearreporte()
        Try
            If CInt(drpTipFactura.SelectedValue) = 0 Then
                lblMensaje.Text = "Seleccione un Tipo de Factura válido"
                drpTipFactura.Focus()
                Return
            End If
            If tbFecDesde.Text = Nothing OrElse tbFecDesde.Text.Trim() = "" Then
                lblMensaje.Text = "Fecha Desde es requerida"
                tbFecDesde.Focus()
                Return
            End If
            If tbFecHasta.Text = Nothing OrElse tbFecHasta.Text.Trim() = "" Then
                lblMensaje.Text = "Fecha Hasta es requerida"
                tbFecHasta.Focus()
                Return
            End If

            Dim tipFactura As Integer = CInt(drpTipFactura.SelectedValue)

            Using db = DbConnectionFactory.CrearConexion()
                Dim emp = db.QueryFirstOrDefault(Of dtoCompaniaEdit)("EXEC sp_Companias_edit @IdCompania",
                                                 New With {.IdCompania = pCompania})
                Dim pNombreComp As String = If(emp IsNot Nothing, emp.NombreComp, "")
                Dim pDireccion As String = If(emp IsNot Nothing, emp.Direccion, "")
                Dim pTelefono As String = If(emp IsNot Nothing, emp.Telefono, "")
                Dim pRNC As String = If(emp IsNot Nothing, emp.RNC, "")
                Dim pLetrero As String = "Lista de Facturas por Fecha del " + tbFecDesde.Text + " al " + tbFecHasta.Text


                Dim todos = db.Query(Of dtoRptFacturasFechas)("EXEC sp_Rpt_FacturasFechas @IdCompania, @FecDesde, @FecHasta",
                                 New With {.IdCompania = pCompania,
                                           .FecDesde = CDate(tbFecDesde.Text),
                                           .FecHasta = CDate(tbFecHasta.Text)}).ToList()

                ' spRpt_FacturasFechas no filtra por tipo de factura en el SP; se filtra aqui.
                Dim q As Object
                If tipFactura = 9 Then
                    q = todos
                Else
                    q = todos.Where(Function(r) r.TipFactura = tipFactura).ToList()
                End If

                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/FC/FacturasFechas.rdlc")
                ReportViewer1.LocalReport.DataSources.Clear()
                ReportViewer1.LocalReport.DataSources.Add(New ReportDataSource("DataSet1", q))

                Dim params As New List(Of ReportParameter)
                params.Add(New ReportParameter("compania", pNombreComp))
                params.Add(New ReportParameter("direccion", pDireccion))
                params.Add(New ReportParameter("telefono", pTelefono))
                params.Add(New ReportParameter("rnc", pRNC))
                params.Add(New ReportParameter("letrero", pLetrero))
                ReportViewer1.LocalReport.SetParameters(params)
                ReportViewer1.LocalReport.Refresh()
                ReportViewer1.DataBind()

            End Using

            divReporte.Visible = True
            divFormulario.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Error generando el reporte. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnSalir_Click(sender As Object, e As EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_Facturacion.aspx")
    End Sub

    Protected Sub btnRegresar_Click(sender As Object, e As EventArgs) Handles btnRegresar.Click
        refrescar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class

