Imports Dapper

' Catalogo IgTiposCuentas (Corriente, Ahorros...) que usan las cuentas bancarias.
' Reglas (nombre unico, no inactivar con cuentas activas) en spIgTiposCuentas_* con THROW.
Partial Public Class ig_TiposCuentas
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) Then Response.Redirect("~/Main.aspx")
        If Not Page.IsPostBack Then refrescar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptTipos.DataSource = db.Query(Of dtoIgTipoCuenta)("EXEC spIgTiposCuentas_List").ToList()
                rptTipos.DataBind()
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

    Protected Sub rptTipos_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptTipos.ItemCommand
        If e.CommandName <> "select" Then Return
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgTipoCuenta)("EXEC spIgTiposCuentas_Edit @Id",
                              New With {.Id = CInt(ClsFunciones.ValidarNumero(e.CommandArgument))})
                If dat Is Nothing Then
                    lblMensaje.Text = "El tipo de cuenta no existe."
                    Return
                End If
                tbId.Text = dat.Id.ToString()
                tbNombre.Text = dat.Nombre
                tbOrden.Text = dat.Orden.ToString()
                lblEstado.Text = dat.DescEstado
                Dim activo As Boolean = dat.Estado = 1
                lblEstado.ForeColor = If(activo, Drawing.Color.Blue, Drawing.Color.Red)
                btnActivar.Visible = Not activo
                btnInactivar.Visible = activo
            End Using
            CambiarCampos(False)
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
                db.Execute("EXEC spIgTiposCuentas_Est @Id, @Estado",
                           New With {.Id = CInt(ClsFunciones.ValidarNumero(tbId.Text)), .Estado = nuevo})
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
        tbNombre.Text = Nothing
        tbOrden.Text = Nothing
    End Sub

    Private Sub CambiarCampos(ByVal habilitado As Boolean)
        tbNombre.Enabled = habilitado
        tbOrden.Enabled = habilitado
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Dim orden As Integer = 0
        If tbOrden.Text.Trim() <> "" AndAlso Not Integer.TryParse(tbOrden.Text, orden) Then
            lblMensaje.Text = "El orden debe ser un numero entero."
            Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Integer)("EXEC spIgTiposCuentas_Mant @Id, @Nombre, @Orden, @UsuarioId",
                    New With {.Id = CInt(ClsFunciones.ValidarNumero(tbId.Text)), .Nombre = tbNombre.Text, .Orden = orden,
                              .UsuarioId = Class_Seccion.IdUsuario})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        mLimpiarCampos()
        tbId.Text = "0"
        tbOrden.Text = "0"
        CambiarCampos(True)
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
        CambiarCampos(True)
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
