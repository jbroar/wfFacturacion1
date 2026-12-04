Imports Dapper

Partial Public Class fc_Transferencias
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "Transferencias.aspx"
    Dim pTipFactura As Integer = 4
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            tbFecha.Text = Today.Date.ToString("yyyy-MM-dd")
            refrescar()
        End If
        lblMensaje.Text = Nothing
    End Sub

    Private Sub refrescar()
        Try
            divListado.Visible = True
            pnlMensaje.Visible = False
            tbFecha.Text = Today.Date.ToString("yyyy-MM-dd")
        Catch ex As Exception
            lblMensaje.Text = "Lista de registos no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub btnSocioOrigen_Click(sender As Object, e As EventArgs) Handles btnSocioOrigen.Click
        If uc_Fichas.SelectedValue = uc_Fichas1.SelectedValue Then
            lblMensaje.Text = "Las Fichas deben ser Diferentes"
            uc_Fichas.Focus()
            Return
        End If
        CargarSociosOrigen(uc_Fichas.SelectedValue)
    End Sub

    Private Sub CargarSociosOrigen(ByVal pFicha As String)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim pFac = db.Query(Of dtoFactFichasList)("EXEC sp_FactFichas_list @IdCompania, @IdFicha, @TipFactura",
                                    New With {.IdCompania = pCompania, .IdFicha = pFicha, .TipFactura = pTipFactura}).ToList()
                rptOrigen.DataSource = pFac
                rptOrigen.DataBind()
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Excepcion buscando los datos del socio origen"
            uc_Fichas.Focus()
        End Try
    End Sub

    Protected Sub btnSocioDestino_Click(sender As Object, e As EventArgs) Handles btnSocioDestino.Click
        If uc_Fichas.SelectedValue = uc_Fichas1.SelectedValue Then
            lblMensaje.Text = "Las Fichas deben ser Diferentes"
            uc_Fichas1.Focus()
            Return
        End If
        CargarSociosDestino(uc_Fichas1.SelectedValue)
    End Sub

    Private Sub CargarSociosDestino(ByVal pFicha As String)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim pFac = db.Query(Of dtoFactFichasList)("EXEC sp_FactFichas_list @IdCompania, @IdFicha, @TipFactura",
                                    New With {.IdCompania = pCompania, .IdFicha = pFicha, .TipFactura = pTipFactura}).ToList()
                rptDestino.DataSource = pFac
                rptDestino.DataBind()
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Excepcion buscando los datos del socio destino"
            uc_Fichas1.Focus()
        End Try
    End Sub

    Protected Sub rptOrigen_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptOrigen.ItemCommand
        If uc_Fichas.SelectedValue = uc_Fichas1.SelectedValue Then
            lblMensaje.Text = "Las Fichas deben ser Diferentes"
            uc_Fichas1.Focus()
            Return
        End If
        If tbComentario.Text = Nothing Or RTrim(tbComentario.Text) = "" Then
            lblMensaje.Text = "Comentario es Obligatorio"
            tbComentario.Focus()
            Return
        End If

        Dim commandArgs() As String = e.CommandArgument.ToString().Split(New Char() {","c})
        Dim pFactura As Integer = CInt(commandArgs(0))
        Dim pFecFactura As Date = CDate(commandArgs(1))

        Dim pFichaOrigen As String = uc_Fichas.SelectedValue
        Dim pFichaDestino As String = uc_Fichas1.SelectedValue

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Trasferencia_Facturas @Usuario, @Programa, @FechaUdt, @IdCompania, @FichaOrigen, @FichaDestino, @Factura, @FecFactura, @Comentario",
                    New With {.Usuario = Class_Seccion.Usuario,
                              .Programa = pPrograma,
                              .FechaUdt = Today.Date,
                              .IdCompania = pCompania,
                              .FichaOrigen = pFichaOrigen,
                              .FichaDestino = pFichaDestino,
                              .Factura = pFactura,
                              .FecFactura = pFecFactura,
                              .Comentario = tbComentario.Text})

                If iRes <= 0 Then
                    lblMensaje.Text = "Datos no fueron transferidos. Verifica e intentalo otra vez."
                    uc_Fichas.Focus()
                    Return
                End If
            End Using

            CargarSociosOrigen(pFichaOrigen)
            CargarSociosDestino(pFichaDestino)
            uc_Fichas.Focus()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
