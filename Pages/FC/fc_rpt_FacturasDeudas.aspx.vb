Imports Dapper
Imports Microsoft.Reporting.WebForms

Partial Public Class fc_rpt_FacturasDeudas
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "rpt_FacturasDeudas.aspx"
    Dim pCompania As Integer
    Dim pTipFactura As Integer = 0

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
        tbFecha.Text = Today.Date.ToString("dd/MM/yyyy")
        chkTodas.Checked = False
        uc_Fichas.Focus()
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        If chkTodas.Checked Then
            mcrearreporte2()
        Else
            mcrearreporte()
        End If
    End Sub

    ' Reporte para una ficha específica
    Sub mcrearreporte()
        Try

            If uc_Fichas.SelectedValue = Nothing OrElse uc_Fichas.SelectedValue.Trim() = "" OrElse uc_Fichas.SelectedValue.Trim() = "0" Then
                lblMensaje.Text = "Seleccione una Ficha"
                uc_Fichas.Focus()
                Return
            End If
            If tbFecha.Text = Nothing OrElse tbFecha.Text.Trim() = "" Then
                lblMensaje.Text = "Fecha es requerida"
                tbFecha.Focus()
                Return
            End If

            Dim pFicha As String = uc_Fichas.SelectedValue

            Using db = DbConnectionFactory.CrearConexion()
                Dim emp = db.QueryFirstOrDefault(Of dtoCompaniaEdit)("EXEC sp_Companias_edit @IdCompania",
                                                 New With {.IdCompania = pCompania})
                Dim pNombreComp As String = If(emp IsNot Nothing, emp.NombreComp, "")
                Dim pDireccion As String = If(emp IsNot Nothing, emp.Direccion, "")
                Dim pTelefono As String = If(emp IsNot Nothing, emp.Telefono, "")
                Dim pRNC As String = If(emp IsNot Nothing, emp.RNC, "")

                ' Buscar descripción del tipo de factura
                Dim pLetrero As String = "LISTA DE FACTURAS POR FICHA AL " + tbFecha.Text

                Dim q = db.Query(Of dtoPreRptEstadoCuentaFicha)("EXEC sp_rpt_EstadoCuentaFicha @IdCompania, @IdFicha, @TipFactura, @FecCorte",
                                 New With {.IdCompania = pCompania,
                                           .IdFicha = pFicha,
                                           .TipFactura = pTipFactura,
                                           .FecCorte = CDate(tbFecha.Text)}).ToList()

                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/fc/rptFacturasDeuda.rdlc")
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

    ' Reporte para todas las fichas
    Sub mcrearreporte2()
        Try
            If tbFecha.Text = Nothing OrElse tbFecha.Text.Trim() = "" Then
                lblMensaje.Text = "Fecha es requerida"
                tbFecha.Focus()
                Return
            End If

            Using db = DbConnectionFactory.CrearConexion()
                Dim emp = db.QueryFirstOrDefault(Of dtoCompaniaEdit)("EXEC sp_Companias_edit @IdCompania",
                                                 New With {.IdCompania = pCompania})
                Dim pNombreComp As String = If(emp IsNot Nothing, emp.NombreComp, "")
                Dim pDireccion As String = If(emp IsNot Nothing, emp.Direccion, "")
                Dim pTelefono As String = If(emp IsNot Nothing, emp.Telefono, "")
                Dim pRNC As String = If(emp IsNot Nothing, emp.RNC, "")

                ' Buscar descripción del tipo de factura
                Dim tipRec = db.QueryFirstOrDefault(Of dtoBuscaTipoFacturaId)("EXEC Busca_TipoFacturaId @IdTipFactura",
                                                    New With {.IdTipFactura = pTipFactura})
                Dim pLetrero As String = If(tipRec IsNot Nothing, CStr(tipRec.DescTipFactura), pNombreComp)

                Dim q = db.Query(Of dtoPreRptFacturasDeudasGeneral)("EXEC sp_pre_Rpt_FacturasDeudasGeneral @IdCompania, @TipFactura, @FecCorte",
                                 New With {.IdCompania = pCompania,
                                           .TipFactura = pTipFactura,
                                           .FecCorte = CDate(tbFecha.Text)}).ToList()

                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/fc/FacturasDeuda2.rdlc")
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

