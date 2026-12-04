Imports Dapper
Imports Microsoft.Reporting.WebForms

Partial Public Class cn_rpt_CuadreControles
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "cn_rpt_CuadreControles.aspx"
    Dim pCompania As Integer
    Dim pTipFactura As Integer = 3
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
        tbFecha.Text = Today.Date.ToString("yyyy-MM-dd")
        tbLinea.Text = "25"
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
            Dim pLinea As Integer = If(tbLinea.Text.Trim() <> "", CInt(tbLinea.Text), 25)
            Dim pIdUsuario As Integer = Class_Seccion.IdUsuario
            Dim pIdAgencia As Integer = Class_Seccion.Agencia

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
                Dim emp = db.QueryFirstOrDefault(Of dtoCompaniaEdit)("EXEC sp_Companias_edit @IdCompania",
                                                 New With {.IdCompania = pCompania})
                Dim pNombreComp As String = If(emp IsNot Nothing, emp.NombreComp, "")
                Dim pDireccion As String = If(emp IsNot Nothing, emp.Direccion, "")
                Dim pTelefono As String = If(emp IsNot Nothing, emp.Telefono, "")
                Dim pRNC As String = If(emp IsNot Nothing, emp.RNC, "")

                ' Count of RecibosDetalle for qty param
                Dim qty As Integer = db.ExecuteScalar(Of Integer)(
                    "SELECT COUNT(*) FROM RecibosDetalle WHERE Estado='A' AND TipFactura=@pTipFactura AND FecRecibo=@FecRecibo",
                    New With {.FecRecibo = pFecha, .pTipFactura = pTipFactura})

                ' Get totals from spRpt_CuadreRodajesTotal
                Dim totales = db.QueryFirstOrDefault(Of dtoCuadreRodajesTotales)("EXEC spRpt_CuadreTiposFacturasTotal @IdCompania, @FecCorte, @pIdUsuario, @pIdAgencia, @pTipFactura",
                                                     New With {.IdCompania = pCompania,
                                                               .FecCorte = pFecha,
                                                               .pIdUsuario = pIdUsuario,
                                                               .pIdAgencia = pIdAgencia,
                                                               .pTipFactura = pTipFactura})
                ' Cierre del dia: deja registrado/actualizado el ingreso del dia en IgOperaciones
                ' (si ya existe para usuario + fecha + concepto solo se actualiza el importe).
                Try
                    Dim pImporteCierre As Decimal = If(totales IsNot Nothing, totales.Rodaje + totales.Ahorro + totales.Operativo, 0D)
                    lblMensaje.Text = Class_Consultas.ActualizarCierreDia(db, pCompania, pTipFactura, pFecha, pImporteCierre)
                Catch ex As Exception
                    lblMensaje.Text = "No se pudo actualizar el cierre en IgOperaciones. (" & ex.Message & ")"
                End Try

                Dim pRodaje As String = If(totales IsNot Nothing, CStr(totales.Rodaje), "0")
                Dim pAhorro As String = If(totales IsNot Nothing, CStr(totales.Ahorro), "0")
                Dim pOperativo As String = If(totales IsNot Nothing, CStr(totales.Operativo), "0")

                Dim q = db.Query(Of dtoRptCuadreTiposFacturas)("EXEC spRpt_CuadreTiposFacturas @IdCompania, @FecCorte, @Linea, @IdUsuario, @IdAgencia, @pTipFactura",
                                 New With {.IdCompania = pCompania,
                                           .FecCorte = pFecha,
                                           .Linea = pLinea,
                                           .IdUsuario = pIdUsuario,
                                           .IdAgencia = pIdAgencia,
                                           .pTipFactura = pTipFactura}).ToList()

                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/FC/CuadreRodajes.rdlc")
                ReportViewer1.LocalReport.DataSources.Clear()
                ReportViewer1.LocalReport.DataSources.Add(New ReportDataSource("DataSet1", q))

                Dim params As New List(Of ReportParameter)
                params.Add(New ReportParameter("compania", pNombreComp))
                params.Add(New ReportParameter("direccion", pDireccion))
                params.Add(New ReportParameter("telefono", pTelefono))
                params.Add(New ReportParameter("rnc", pRNC))
                params.Add(New ReportParameter("letrero", pNombreComp))
                params.Add(New ReportParameter("corte", pFecha.ToString("dd/MM/yyyy")))
                params.Add(New ReportParameter("diasemana", diaSemana))
                params.Add(New ReportParameter("dia", pDiaNum))
                params.Add(New ReportParameter("rodaje", pRodaje))
                params.Add(New ReportParameter("ahorro", pAhorro))
                params.Add(New ReportParameter("operativo", pOperativo))
                params.Add(New ReportParameter("qty", qty.ToString()))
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
        Response.Redirect("~/Base_Controles.aspx")
    End Sub

    Protected Sub btnRegresar_Click(sender As Object, e As EventArgs) Handles btnRegresar.Click
        refrescar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class

