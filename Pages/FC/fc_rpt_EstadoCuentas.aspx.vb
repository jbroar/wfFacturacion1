Imports Dapper
Imports Microsoft.Reporting.WebForms

Partial Public Class fc_rpt_EstadoCuentas
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "rpt_EstadoCuentas.aspx"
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
        tbFecha.Text = Today.Date.ToString("dd/MM/yyyy")
        uc_Fichas.Focus()
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        mcrearreporte()
    End Sub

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
                ' Datos de la compania
                Dim emp = db.QueryFirstOrDefault(Of dtoCompaniaEdit)("EXEC sp_Companias_edit @IdCompania",
                                                 New With {.IdCompania = pCompania})
                Dim pNombreComp As String = If(emp IsNot Nothing, emp.NombreComp, "")
                Dim pDireccionC As String = If(emp IsNot Nothing, emp.Direccion, "")
                Dim pTelefonoC As String = If(emp IsNot Nothing, emp.Telefono, "")
                Dim pRNC As String = If(emp IsNot Nothing, emp.RNC, "")

                ' Datos del socio
                Dim socio = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                   New With {.IdCompania = pCompania, .IdFicha = pFicha})
                Dim pSocio As String = If(socio IsNot Nothing, CStr(socio.nombre), "")
                Dim pDireccion As String = If(socio IsNot Nothing, CStr(socio.Direccion), "")
                Dim pTelefono As String = If(socio IsNot Nothing, CStr(socio.telefono), "")
                Dim pCelular As String = If(socio IsNot Nothing, CStr(socio.Celular), "")

                ' Datos del reporte
                Dim q = db.Query(Of dtoPreRptEstadoCuentaFicha)("EXEC sp_Rpt_EstadoCuentaFicha @IdCompania, @IdFicha, @p1, @FecCorte",
                                 New With {.IdCompania = pCompania,
                                           .IdFicha = pFicha,
                                           .p1 = 0,
                                           .FecCorte = CDate(tbFecha.Text)}).ToList()

                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/FC/EstadoCuentaFicha.rdlc")
                ReportViewer1.LocalReport.DataSources.Clear()
                ReportViewer1.LocalReport.DataSources.Add(New ReportDataSource("DataSet1", q))

                Dim params As New List(Of ReportParameter)
                params.Add(New ReportParameter("compania", pNombreComp))
                params.Add(New ReportParameter("direccionc", pDireccionC))
                params.Add(New ReportParameter("telefonoc", pTelefonoC))
                params.Add(New ReportParameter("rnc", pRNC))
                params.Add(New ReportParameter("ficha", pFicha))
                params.Add(New ReportParameter("socio", pSocio))
                params.Add(New ReportParameter("direccion", pDireccion))
                params.Add(New ReportParameter("telefono", pTelefono))
                params.Add(New ReportParameter("celular", pCelular))
                params.Add(New ReportParameter("letrero", pNombreComp))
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

