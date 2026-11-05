Imports Dapper

' Grupos de conceptos (IgGrupos), propios de cada compania. Reglas (descripcion unica por compania,
' no inactivar con conceptos activos) en spIgGrupos_* con THROW.
Partial Public Class ig_Grupos
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then refrescar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptGrupos.DataSource = db.Query(Of dtoIgGrupo)("EXEC spIgGrupos_list @IdCompania",
                                           New With {.IdCompania = pCompania}).ToList()
                rptGrupos.DataBind()
            End Using
            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            btnCrear.Enabled = True
            btnEditar.Visible = False
            btnGuardar.Visible = False
            btnActivar.Visible = False
            btnInactivar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub rptGrupos_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptGrupos.ItemCommand
        If e.CommandName <> "select" Then Return
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgGrupo)("EXEC spIgGrupos_Edit @IdCompania, @IdGrupo",
                              New With {.IdCompania = pCompania, .IdGrupo = CInt(ClsFunciones.ValidarNumero(e.CommandArgument))})
                If dat Is Nothing Then
                    lblMensaje.Text = "El grupo no existe."
                    Return
                End If
                tbId.Text = dat.IdGrupo.ToString()
                tbDescripcion.Text = dat.Descripcion
                lblEstado.Text = dat.DescEstado
                Dim activo As Boolean = dat.Estado = 1
                lblEstado.ForeColor = If(activo, Drawing.Color.Blue, Drawing.Color.Red)
                btnActivar.Visible = Not activo
                btnInactivar.Visible = activo
            End Using
            tbDescripcion.Enabled = False
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnEditar.Visible = True
            btnGuardar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub CambiarEstado(ByVal nuevo As Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgGrupos_est @IdCompania, @IdGrupo, @Estado",
                           New With {.IdCompania = pCompania, .IdGrupo = CInt(ClsFunciones.ValidarNumero(tbId.Text)), .Estado = nuevo})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        CambiarEstado(1)
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        CambiarEstado(2)
    End Sub

    Private Sub mLimpiarCampos()
        tbId.Text = Nothing
        tbDescripcion.Text = Nothing
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Integer)("EXEC spIgGrupos_Mant @IdGrupo, @IdCompania, @Descripcion",
                    New With {.IdGrupo = CInt(ClsFunciones.ValidarNumero(tbId.Text)), .IdCompania = pCompania,
                              .Descripcion = tbDescripcion.Text})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            tbDescripcion.Focus()
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        mLimpiarCampos()
        tbId.Text = "0"
        tbDescripcion.Enabled = True
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        divListado.Visible = False
        divFormulario.Visible = True
        btnActivar.Visible = False
        btnInactivar.Visible = False
        btnCrear.Enabled = False
        btnEditar.Visible = False
        btnGuardar.Visible = True
    End Sub

    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click
        pnlMensaje.Visible = False
        btnCrear.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        tbDescripcion.Enabled = True
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
