Imports Dapper

Partial Public Class cr_rpt_RodajesNoCobrado
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "cr_rpt_RodajesNoCobrado.aspx"
    Dim pCompania As Integer
    Dim pTipFactura As Integer = 4
    Dim pTipFactura_L As Integer = 8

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
        btnProcesar.Visible = True
        tbFecCorte.Text = Today.Date.ToString("dd/MM/yyyy")
        tbFecCorte.Focus()
    End Sub

    Protected Sub btnProcesar_Click(sender As Object, e As EventArgs) Handles btnProcesar.Click
        mcrearreporte()
    End Sub

    Sub mcrearreporte()
        Try
            If tbFecCorte.Text = Nothing OrElse tbFecCorte.Text.Trim() = "" Then
                lblMensaje.Text = "Fecha de Corte es requerida"
                tbFecCorte.Focus()
                Return
            End If

            Dim pFecCorte As DateTime = CDate(tbFecCorte.Text)

            Using db = DbConnectionFactory.CrearConexion()
                Dim emp = db.QueryFirstOrDefault(Of dtoCompaniaEdit)("EXEC sp_Companias_edit @IdCompania",
                                                 New With {.IdCompania = pCompania})
                Dim pNombreComp As String = If(emp IsNot Nothing, emp.NombreComp, "")
                Dim pDireccion As String = If(emp IsNot Nothing, emp.Direccion, "")
                Dim pTelefono As String = If(emp IsNot Nothing, emp.Telefono, "")
                Dim pRNC As String = If(emp IsNot Nothing, emp.RNC, "")

                ' Rodajes (4) y Lavados (8) no cobrados, unidos y ordenados por ficha
                Dim q As New List(Of dtoRptRodajesNoCobrado)
                For Each tip In {pTipFactura, pTipFactura_L}
                    Dim parcial = db.Query(Of dtoRptRodajesNoCobrado)("EXEC spRpt_RodajesNoCobrado @IdCompania, @FecCorte, @TipFactura",
                                     New With {.IdCompania = pCompania,
                                               .FecCorte = pFecCorte,
                                               .TipFactura = tip}).ToList()
                    For Each x In parcial
                        x.TipFactura = tip
                    Next
                    q.AddRange(parcial)
                Next
                q = q.OrderBy(Function(x) x.IdFicha).ThenBy(Function(x) x.IdFactura).ToList()

                ' Ticket de 80mm (punto de venta), igual que facturas y recibos: se imprime desde un iframe oculto y la pagina queda en el formulario.
                Dim html = Class_POSPrint.GenerarNoCobradoHtml(pNombreComp, pDireccion, pTelefono, pRNC, pFecCorte, "RODAJES Y LAVADOS NO COBRADOS", q)
                If q.Count = 0 Then
                    lblMensaje.Text = "No hay facturas pendientes de cobro a la fecha de corte."
                Else
                    Class_POSPrint.AbrirParaImprimir(Me, html)
                    lblMensaje.Text = "Ticket enviado a imprimir (" & q.Count & " facturas)."
                End If

            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error generando el reporte. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnSalir_Click(sender As Object, e As EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/Base_Rodajes.aspx")
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class

