Imports Dapper

' Consulta de comprobantes contables. Se generan solos al confirmar depositos y registrar movimientos
' (banco / caja) y se anulan junto con su origen; por eso aqui no se crean ni se editan.
Partial Public Class ig_Comprobantes
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then
            tbDesde.Text = New Date(Date.Today.Year, Date.Today.Month, 1).ToString("yyyy-MM-dd")
            tbHasta.Text = Date.Today.ToString("yyyy-MM-dd")
            refrescar()
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Sub refrescar()
        Dim desde, hasta As Date
        If Not Date.TryParse(tbDesde.Text, desde) OrElse Not Date.TryParse(tbHasta.Text, hasta) Then
            lblMensaje.Text = "Indique un rango de fechas valido."
            Return
        End If
        If desde > hasta Then
            lblMensaje.Text = "La fecha 'desde' no puede ser mayor que 'hasta'."
            Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptComprobantes.DataSource = db.Query(Of dtoIgComprobante)("EXEC spIgComprobantes_List @IdCompania, @Desde, @Hasta, @Estado",
                    New With {.IdCompania = pCompania, .Desde = desde, .Hasta = hasta, .Estado = ddlFiltroEstado.SelectedValue}).ToList()
                rptComprobantes.DataBind()
            End Using
            divListado.Visible = True
            divDetalle.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        refrescar()
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub rptComprobantes_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptComprobantes.ItemCommand
        If e.CommandName <> "select" Then Return
        Dim id As Long = CLng(ClsFunciones.ValidarNumero(e.CommandArgument))
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim cab = db.QueryFirstOrDefault(Of dtoIgComprobante)("EXEC spIgComprobantes_Edit @IdCompania, @IdComprobante",
                                New With {.IdCompania = pCompania, .IdComprobante = id})
                If cab Is Nothing Then
                    lblMensaje.Text = "El comprobante no existe."
                    Return
                End If
                lblNumero.Text = cab.Numero.ToString()
                lblEstado.Text = cab.DescEstado
                lblEstado.ForeColor = If(cab.Estado.Trim() = "A", Drawing.Color.Blue, Drawing.Color.Red)
                lblFecha.Text = cab.Fecha
                lblOrigen.Text = (cab.OrigenTabla & " " & cab.IdOrigen.ToString()).Trim()
                lblConcepto.Text = Server.HtmlEncode(cab.Concepto)
                lblObservacion.Text = Server.HtmlEncode(cab.Observacion)
                lblTotalDebito.Text = cab.TotalDebito.ToString("N2")
                lblTotalCredito.Text = cab.TotalCredito.ToString("N2")
                rptDetalle.DataSource = db.Query(Of dtoIgComprobanteDetalle)("EXEC spIgComprobantes_Detalle @IdCompania, @IdComprobante",
                                New With {.IdCompania = pCompania, .IdComprobante = id}).ToList()
                rptDetalle.DataBind()
            End Using
            divListado.Visible = False
            divDetalle.Visible = True
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
