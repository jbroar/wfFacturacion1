Imports Dapper
Imports Microsoft.Reporting.WebForms

Partial Public Class fc_rpt_CuadrePartesRecibos
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_rpt_CuadrePartesRecibos.aspx"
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
        'hlPdf.Visible = False
        tbFecha.Text = Today.Date.ToString("yyyy-MM-dd")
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
            Dim pCondicion As Integer = DrpCondicion.SelectedValue

            If pCondicion = 0 Then
                lblMensaje.Text = "Debe elegir la condicion"
                DrpCondicion.Focus()
                Return
            End If
            Dim pFecha As DateTime = CDate(tbFecha.Text)

            Dim diaSemana As String
            Select Case CInt(pFecha.DayOfWeek)
                Case 1 : diaSemana = "LUNES"
                Case 2 : diaSemana = "MARTES"
                Case 3 : diaSemana = "MIERCOLES"
                Case 4 : diaSemana = "JUEVES"
                Case 5 : diaSemana = "VIERNES"
                Case 6 : diaSemana = "SABADO"
                Case 0 : diaSemana = "DOMINGO"
                Case Else : diaSemana = ""
            End Select
            Dim pDiaNum As String = pFecha.Day.ToString()

            Using db = DbConnectionFactory.CrearConexion()
                Dim emp = db.QueryFirstOrDefault(Of dtoCompaniaEdit)("EXEC sp_Companias_edit @IdCompania", New With {.IdCompania = pCompania})
                Dim pNombreComp As String = Class_Seccion.Compania_Nombre ' If(emp IsNot Nothing, emp.NombreComp, "")
                Dim pDireccion As String = Class_Seccion.Compania_Direccion ' If(emp IsNot Nothing, emp.Direccion, "")
                Dim pTelefono As String = Class_Seccion.Compania_Telefono ' If(emp IsNot Nothing, emp.Telefono, "")
                Dim pRNC As String = Class_Seccion.Compania_RNC ' If(emp IsNot Nothing, emp.RNC, "")
                Dim pLetrero As String = "Resumen de Partes Recibos (" + DrpCondicion.SelectedItem.ToString + ")"

                Dim q = db.Query(Of dtoRptCuadreCombustibles)("EXEC spRpt_CuadrePartesRecibos @IdCompania, @Condicion, @FecCorte",
                                 New With {.IdCompania = pCompania,
                                           .Condicion = pCondicion,
                                           .FecCorte = pFecha}).ToList()

                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/FC/CuadrePartesRecibos.rdlc")
                ReportViewer1.LocalReport.DataSources.Clear()
                ReportViewer1.LocalReport.DataSources.Add(New ReportDataSource("DataSet1", q))

                Dim params As New List(Of ReportParameter)
                params.Add(New ReportParameter("compania", pNombreComp))
                params.Add(New ReportParameter("direccion", pDireccion))
                params.Add(New ReportParameter("telefono", pTelefono))
                params.Add(New ReportParameter("rnc", pRNC))
                params.Add(New ReportParameter("letrero", pLetrero))
                params.Add(New ReportParameter("corte", pFecha.ToString("dd/MM/yyyy")))
                params.Add(New ReportParameter("diasemana", diaSemana))
                params.Add(New ReportParameter("dia", pDiaNum))
                ReportViewer1.LocalReport.SetParameters(params)
                ReportViewer1.LocalReport.Refresh()
                ReportViewer1.DataBind()

            End Using

            ' Solo se muestra el reporte si se genero sin errores. Si algo
            ' falla arriba, el Catch deja el formulario visible con el
            ' mensaje de error en su lugar (nunca los dos ni ninguno).
            divReporte.Visible = True
            divFormulario.Visible = False

            'hlPdf.NavigateUrl = "fc_rpt_Resumen_Cobros_Pdf.ashx?fecha=" & pFecha.ToString("yyyy-MM-dd") &
            '                     "&condicion=" & pCondicion
            'hlPdf.Visible = True

        Catch ex As Exception
            divReporte.Visible = False
            divFormulario.Visible = True
            'hlPdf.Visible = False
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

