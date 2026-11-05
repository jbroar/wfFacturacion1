Imports Dapper
Imports Microsoft.Reporting.WebForms

Partial Public Class fc_rpt_FacturasDia
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "rpt_FacturasDia.aspx"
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
        tbFecha.Text = Today.Date.ToString("dd/MM/yyyy")
        tbFecha.Focus()
    End Sub

    Protected Sub btnProcesar_Click(sender As Object, e As EventArgs) Handles btnProcesar.Click
        mcrearreporte()
    End Sub

    Sub mcrearreporte()
        Try
            If tbFecha.Text = Nothing OrElse tbFecha.Text.Trim() = "" Then
                lblMensaje.Text = "Fecha es requerida"
                tbFecha.Focus()
                Return
            End If

            Dim pFecha As DateTime = CDate(tbFecha.Text)
            Dim tipFactura As Integer = CInt(drpTipFactura.SelectedValue)

            Using db = DbConnectionFactory.CrearConexion()
                Dim emp = db.QueryFirstOrDefault(Of dtoCompaniaEdit)("EXEC sp_Companias_edit @IdCompania",
                                                 New With {.IdCompania = pCompania})
                Dim pNombreComp As String = If(emp IsNot Nothing, emp.NombreComp, "")
                Dim pDireccion As String = If(emp IsNot Nothing, emp.Direccion, "")
                Dim pTelefono As String = If(emp IsNot Nothing, emp.Telefono, "")
                Dim pRNC As String = If(emp IsNot Nothing, emp.RNC, "")

                ' Get letrero from Codigos
                Dim codRec = db.QueryFirstOrDefault(Of dtoCodigosList)("EXEC sp_Codigos_edit @IdCodigo, @IdMCodigo",
                                                    New With {.IdCodigo = 2, .IdMCodigo = tipFactura})
                Dim pLetrero As String = If(codRec IsNot Nothing, CStr(codRec.DescCodigo), pNombreComp)

                ' Get Medidas for report params
                Dim medida = db.QueryFirstOrDefault(Of dtoMedidaRow)("SELECT * FROM Medidas WHERE FecMedida=@FecMedida AND IdCompania=@IdCompania",
                                                    New With {.FecMedida = pFecha, .IdCompania = pCompania})
                Dim pBombaIni As String = If(medida IsNot Nothing, CStr(medida.BombaIni), "0")
                Dim pBombaFin As String = If(medida IsNot Nothing, CStr(medida.BombaFin), "0")
                Dim pTanqueIni As String = If(medida IsNot Nothing, CStr(medida.TanqueIni), "0")
                Dim pTanqueFin As String = If(medida IsNot Nothing, CStr(medida.TanqueFin), "0")
                Dim pPrecio As String = If(medida IsNot Nothing, CStr(medida.Precio), "0")

                Dim q = db.Query(Of dtoRptFacturasDia)("EXEC spRpt_FacturasDia @IdCompania, @FecFactura, @TipFactura",
                                 New With {.IdCompania = pCompania,
                                           .FecFactura = pFecha,
                                           .TipFactura = tipFactura}).ToList()

                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/FC/FacturasDia.rdlc")
                ReportViewer1.LocalReport.DataSources.Clear()
                ReportViewer1.LocalReport.DataSources.Add(New ReportDataSource("DataSet1", q))

                Dim params As New List(Of ReportParameter)
                params.Add(New ReportParameter("compania", pNombreComp))
                params.Add(New ReportParameter("direccion", pDireccion))
                params.Add(New ReportParameter("telefono", pTelefono))
                params.Add(New ReportParameter("rnc", pRNC))
                params.Add(New ReportParameter("letrero", pLetrero))
                params.Add(New ReportParameter("bombaini", pBombaIni))
                params.Add(New ReportParameter("bombafin", pBombaFin))
                params.Add(New ReportParameter("tanqueini", pTanqueIni))
                params.Add(New ReportParameter("tanquefin", pTanqueFin))
                params.Add(New ReportParameter("precio", pPrecio))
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

