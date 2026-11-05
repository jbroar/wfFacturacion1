Imports Dapper
Imports Microsoft.Reporting.WebForms

Partial Public Class fc_rpt_FacturasPeriodo
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "rpt_FacturasPeriodo.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            CargarFichas()
            refrescar()
        End If
        lblMensaje.Text = Nothing
    End Sub

    Private Sub CargarFichas()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoFichaSelect)("SELECT IdFicha FROM Fichas WHERE IdCompania=@IdCompania ORDER BY IdFicha",
                                     New With {.IdCompania = pCompania}).ToList()
                drpFicha.Items.Clear()
                drpFicha.Items.Add(New System.Web.UI.WebControls.ListItem("-- Seleccione --", ""))
                For Each item In lista
                    drpFicha.Items.Add(New System.Web.UI.WebControls.ListItem(CStr(item.IdFicha), CStr(item.IdFicha)))
                Next
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error cargando fichas. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub refrescar()
        divFormulario.Visible = True
        divReporte.Visible = False
        tbFecDesde.Text = Today.Date.ToString("dd/MM/yyyy")
        tbFecHasta.Text = Today.Date.ToString("dd/MM/yyyy")
        drpFicha.Focus()
    End Sub

    Protected Sub drpFicha_SelectedIndexChanged(sender As Object, e As EventArgs) Handles drpFicha.SelectedIndexChanged
        lblNombreSocio.Text = ""
        If drpFicha.SelectedValue = "" Then Return
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim socio = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                   New With {.IdCompania = pCompania,
                                                             .IdFicha = drpFicha.SelectedValue})
                If socio IsNot Nothing Then
                    lblNombreSocio.Text = CStr(socio.nombre)
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error cargando datos del socio. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnProcesar_Click(sender As Object, e As EventArgs) Handles btnProcesar.Click
        mcrearreporte()
    End Sub

    Sub mcrearreporte()
        Try
            If drpFicha.SelectedValue = "" Then
                lblMensaje.Text = "Seleccione una Ficha"
                drpFicha.Focus()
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

            Dim pFicha As String = drpFicha.SelectedValue
            Dim filtro As String = rblFacturas.SelectedValue

            Using db = DbConnectionFactory.CrearConexion()
                Dim emp = db.QueryFirstOrDefault(Of dtoCompaniaEdit)("EXEC sp_Companias_edit @IdCompania",
                                                 New With {.IdCompania = pCompania})
                Dim pNombreComp As String = If(emp IsNot Nothing, emp.NombreComp, "")
                Dim pDireccion As String = If(emp IsNot Nothing, emp.Direccion, "")
                Dim pTelefono As String = If(emp IsNot Nothing, emp.Telefono, "")
                Dim pRNC As String = If(emp IsNot Nothing, emp.RNC, "")
                Dim pLetrero As String = "FACTURAS POR PERIODO DEL " + tbFecDesde.Text + " AL " + tbFecHasta.Text

                ' Datos del socio
                Dim socio = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                   New With {.IdCompania = pCompania, .IdFicha = pFicha})
                Dim pSocio As String = If(socio IsNot Nothing, CStr(socio.nombre), "")

                ' Obtener datos del SP
                Dim todos = db.Query(Of dtoRptFacturasPeriodo)("EXEC spRpt_FacturasPeriodo @IdCompania, @IdFicha, @FecDesde, @FecHasta",
                                     New With {.IdCompania = pCompania,
                                               .IdFicha = pFicha,
                                               .FecDesde = CDate(tbFecDesde.Text),
                                               .FecHasta = CDate(tbFecHasta.Text)}).ToList()

                ' Filtrar en memoria según selección
                Dim q As Object
                If filtro = "C" Then
                    q = todos.Where(Function(r) CDec(r.Cobrado) > 0).ToList()
                ElseIf filtro = "P" Then
                    q = todos.Where(Function(r) CDec(r.Cobrado) = 0).ToList()
                Else
                    q = todos
                End If

                ReportViewer1.LocalReport.ReportPath = Server.MapPath("~/Reports_rdlc/FC/FacturasPeriodo.rdlc")
                ReportViewer1.LocalReport.DataSources.Clear()
                ReportViewer1.LocalReport.DataSources.Add(New ReportDataSource("DataSet1", q))

                Dim params As New List(Of ReportParameter)
                params.Add(New ReportParameter("compania", pNombreComp))
                params.Add(New ReportParameter("direccion", pDireccion))
                params.Add(New ReportParameter("telefono", pTelefono))
                params.Add(New ReportParameter("rnc", pRNC))
                params.Add(New ReportParameter("letrero", pLetrero))
                params.Add(New ReportParameter("socio", pSocio))
                params.Add(New ReportParameter("ficha", pFicha))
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

