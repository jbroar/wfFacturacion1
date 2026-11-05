Imports Dapper

Partial Public Class servServicios
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        lblMensaje.Text = Nothing

        If Not Page.IsPostBack Then
            refrescar()
        End If
    End Sub

    Private Function ListaServicios() As List(Of dtoLvServicio)
        Using db = DbConnectionFactory.CrearConexion()
            Return db.Query(Of dtoLvServicio)("EXEC sp_ServServicios_Lavado_list").ToList()
        End Using
    End Function

    Private Sub refrescar()
        Try
            rptServicios.DataSource = ListaServicios()
            rptServicios.DataBind()

            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            pnlMensaje.Visible = False
            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnGuardar.Visible = False
            btnActivar.Visible = False
            btnInactivar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "La lista de servicios no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub mSelecciona(ByVal pIdServicio As Integer)
        Try
            Dim dat = ListaServicios().FirstOrDefault(Function(s) s.IdServicio = pIdServicio)
            If dat Is Nothing Then Return

            tbIdServicio.Text = dat.IdServicio.ToString()
            tbDescripcion.Text = dat.Descripcion
            chkEsLavado.Checked = (dat.EsLavado IsNot Nothing AndAlso dat.EsLavado.Trim() = "S")
            lblEstado.Text = dat.DescEstado
            lblTituloModal.Text = "EDITAR SERVICIO"

            If dat.Estado.Trim() <> "A" Then
                lblEstado.ForeColor = Drawing.Color.Red
                btnActivar.Visible = True
                btnInactivar.Visible = False
                btnGuardar.Visible = False
                Bloquear(True)
            Else
                lblEstado.ForeColor = Drawing.Color.Blue
                btnActivar.Visible = False
                btnInactivar.Visible = True
                btnGuardar.Visible = True
                Bloquear(False)
            End If
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub rptServicios_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptServicios.ItemCommand
        If e.CommandName = "select" Then
            mSelecciona(ClsFunciones.ValidarNumero(e.CommandArgument))
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnListar.Enabled = True
        End If
    End Sub

    Private Sub CambiarEstado(ByVal pEstado As String)
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_ServServicios_est @IdServicio, @Estado",
                       New With {.IdServicio = CInt(tbIdServicio.Text), .Estado = pEstado})
        End Using
        refrescar()
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        CambiarEstado("A")
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        CambiarEstado("I")
    End Sub

    Private Sub mLimpiarCampos()
        tbIdServicio.Text = Nothing
        tbDescripcion.Text = Nothing
        chkEsLavado.Checked = False
    End Sub

    Private Sub Bloquear(ByVal pBloquear As Boolean)
        tbDescripcion.Enabled = Not pBloquear
        chkEsLavado.Enabled = Not pBloquear
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If tbDescripcion.Text.Trim() = "" Then
            lblMensajeModal.Text = "Debe indicar la descripcion del servicio."
            Return
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_ServServicios_Lavado_mant @IdServicio, @Descripcion, @EsLavado, @Estado",
                           New With {.IdServicio = ClsFunciones.ValidarNumero(tbIdServicio.Text),
                                     .Descripcion = tbDescripcion.Text.Trim(),
                                     .EsLavado = If(chkEsLavado.Checked, "S", "N"),
                                     .Estado = "A"})
            End Using
        Catch ex As Exception
            lblMensajeModal.Text = "Error al guardar el servicio. (" & ex.Message & ")"
            Return
        End Try

        refrescar()
        lblMensaje.Text = "Servicio guardado."
    End Sub

    Protected Sub btnCancelar_Click(sender As Object, e As EventArgs) Handles btnCancelar.Click
        refrescar()
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        Bloquear(False)
        divFormulario.Visible = True
        tbIdServicio.Text = "0"
        tbDescripcion.Text = Nothing
        chkEsLavado.Checked = True
        lblEstado.Text = "(NUEVO)"
        lblTituloModal.Text = "NUEVO SERVICIO"
        lblEstado.ForeColor = Drawing.Color.Blue
        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnGuardar.Visible = True
        btnActivar.Visible = False
        btnInactivar.Visible = False
        tbDescripcion.Focus()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
