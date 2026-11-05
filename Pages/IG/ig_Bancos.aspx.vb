Imports Dapper

' Mantenimiento de IgBancos. Las reglas (codigo/nombre unicos, no inactivar con cuentas activas)
' las valida spIgBancos_* con THROW; aqui solo se muestra el mensaje.
Partial Public Class ig_Bancos
    Inherits System.Web.UI.Page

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
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptBancos.DataSource = db.Query(Of dtoIgBanco)("EXEC spIgBancos_List").ToList()
                rptBancos.DataBind()
            End Using
            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnEditar.Visible = False
            btnGuardar.Visible = False
            btnActivar.Visible = False
            btnInactivar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Function mSelecciona(ByVal pBanco As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgBanco)("EXEC spIgBancos_Edit @IdBanco", New With {.IdBanco = pBanco})
                If dat Is Nothing Then
                    lblMensaje.Text = "El banco no existe."
                    Return False
                End If
                tbIdBanco.Text = dat.IdBanco.ToString()
                tbCodigo.Text = dat.Codigo
                tbNombre.Text = dat.Nombre
                lblEstado.Text = dat.DescEstado
                If dat.Estado.Trim() <> "A" Then
                    lblEstado.ForeColor = Drawing.Color.Red
                    btnActivar.Visible = True
                    btnInactivar.Visible = False
                Else
                    lblEstado.ForeColor = Drawing.Color.Blue
                    btnActivar.Visible = False
                    btnInactivar.Visible = True
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptBancos_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptBancos.ItemCommand
        If e.CommandName = "select" Then
            If mSelecciona(CInt(ClsFunciones.ValidarNumero(e.CommandArgument))) Then
                NoDisponibles()
                divListado.Visible = False
                divFormulario.Visible = True
                btnCrear.Enabled = True
                btnEditar.Visible = True
                btnGuardar.Visible = False
            End If
        End If
    End Sub

    Private Sub CambiarEstado(ByVal nuevo As String)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgBancos_Est @IdBanco, @Estado",
                           New With {.IdBanco = CInt(ClsFunciones.ValidarNumero(tbIdBanco.Text)), .Estado = nuevo})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        CambiarEstado("A")
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        CambiarEstado("I")
    End Sub

    Private Sub mLimpiarCampos()
        tbIdBanco.Text = Nothing
        tbCodigo.Text = Nothing
        tbNombre.Text = Nothing
    End Sub

    Sub Disponibles()
        tbCodigo.Enabled = True
        tbNombre.Enabled = True
        tbCodigo.ForeColor = Drawing.Color.Blue
        tbNombre.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbCodigo.Enabled = False
        tbNombre.Enabled = False
        tbCodigo.ForeColor = Drawing.Color.Red
        tbNombre.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            refrescar()
        Else
            tbCodigo.Focus()
        End If
    End Sub

    Function Mantenimiento() As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Integer)("EXEC spIgBancos_Mant @IdBanco, @Codigo, @Nombre",
                    New With {.IdBanco = CInt(ClsFunciones.ValidarNumero(tbIdBanco.Text)),
                              .Codigo = tbCodigo.Text,
                              .Nombre = tbNombre.Text})
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        mLimpiarCampos()
        Disponibles()
        divListado.Visible = False
        divFormulario.Visible = True
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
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
        Disponibles()
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
