Imports Dapper
Imports System.Text.RegularExpressions

Partial Public Class servLavadores
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not ((Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0) Then
            Response.Redirect("~/Main.aspx")
        End If

        lblMensaje.Text = Nothing

        If Not Page.IsPostBack Then
            refrescar()
        End If
    End Sub

    Private Sub refrescar()
        mLimpiarCampos()
        divFormulario.Visible = False
        btnCrear.Enabled = True

        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptLavadores.DataSource = db.Query(Of dtoLvLavador)("EXEC sp_ServLavadores_list").ToList()
            End Using
            rptLavadores.DataBind()
        Catch ex As Exception
            lblMensaje.Text = "La lista de lavadores no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub mSelecciona(ByVal pId As Integer)
        Try
            Dim dat As dtoLvLavador
            Using db = DbConnectionFactory.CrearConexion()
                dat = db.Query(Of dtoLvLavador)("EXEC sp_ServLavadores_edit @Id", New With {.Id = pId}).FirstOrDefault()
            End Using

            If dat Is Nothing Then
                refrescar()
                lblMensaje.Text = "El lavador indicado no existe."
                Return
            End If

            Dim activo As Boolean = (dat.Estado.Trim() = "A")

            tbId.Text = dat.Id.ToString()
            tbNombre.Text = dat.Nombre
            tbDocumento.Text = dat.DocumentoEditado
            lblEstado.Text = dat.DescEstado
            lblEstado.ForeColor = If(activo, Drawing.Color.Blue, Drawing.Color.Red)
            lblTituloModal.Text = "EDITAR LAVADOR"

            ' Un lavador inactivo solo se puede activar
            btnActivar.Visible = Not activo
            btnInactivar.Visible = activo
            btnGuardar.Visible = activo
            Bloquear(Not activo)

            divFormulario.Visible = True
        Catch ex As Exception
            lblMensaje.Text = "El lavador no puede ser presentado. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub rptLavadores_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptLavadores.ItemCommand
        If e.CommandName = "select" Then
            mSelecciona(ClsFunciones.ValidarNumero(e.CommandArgument))
        End If
    End Sub

    ' Reglas de captura. sp_ServLavadores_mant aplica las mismas en la base de datos.
    ' Devuelve el mensaje de error, o Nothing si los datos son validos.
    Private Function Validar(ByVal pNombre As String, ByVal pDocumento As String) As String
        If pNombre.Length < 3 OrElse pNombre.Length > 80 Then
            Return "El nombre debe tener entre 3 y 80 caracteres."
        End If

        If pDocumento = "" Then
            Return "Debe indicar la cedula del lavador."
        End If

        If Not Regex.IsMatch(pDocumento, "^[0-9]{11}$") Then
            Return "La cedula debe tener 11 digitos."
        End If

        Return Nothing
    End Function

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        ' Nombre sin espacios sobrantes; cedula sin guiones, espacios ni marcas de la mascara
        Dim nombre As String = Regex.Replace(tbNombre.Text.Trim(), "\s+", " ")
        Dim documento As String = Regex.Replace(tbDocumento.Text, "[\s_-]", "")

        Dim mensaje As String = Validar(nombre, documento)
        If mensaje IsNot Nothing Then
            lblMensajeModal.Text = mensaje
            Return
        End If

        Dim id As Integer = ClsFunciones.ValidarNumero(tbId.Text)

        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_ServLavadores_mant @Id, @Nombre, @Documento",
                           New With {.Id = id, .Nombre = nombre, .Documento = documento})
            End Using
        Catch ex As Exception
            lblMensajeModal.Text = "Error al guardar el lavador. (" & ex.Message & ")"
            Return
        End Try

        refrescar()
        lblMensaje.Text = If(id = 0, "Lavador registrado.", "Lavador actualizado.")
    End Sub

    Private Sub CambiarEstado(ByVal pEstado As String)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_ServLavadores_est @Id, @Estado",
                           New With {.Id = ClsFunciones.ValidarNumero(tbId.Text), .Estado = pEstado})
            End Using
        Catch ex As Exception
            lblMensajeModal.Text = "Error al cambiar el estado. (" & ex.Message & ")"
            Return
        End Try

        refrescar()
        lblMensaje.Text = If(pEstado = "A", "Lavador activado.", "Lavador inactivado.")
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        CambiarEstado("A")
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        CambiarEstado("I")
    End Sub

    Private Sub mLimpiarCampos()
        tbId.Text = Nothing
        tbNombre.Text = Nothing
        tbDocumento.Text = Nothing
    End Sub

    Private Sub Bloquear(ByVal pBloquear As Boolean)
        tbNombre.Enabled = Not pBloquear
        tbDocumento.Enabled = Not pBloquear
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        mLimpiarCampos()
        Bloquear(False)
        tbId.Text = "0"
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblTituloModal.Text = "NUEVO LAVADOR"
        btnGuardar.Visible = True
        btnActivar.Visible = False
        btnInactivar.Visible = False
        btnCrear.Enabled = False
        divFormulario.Visible = True
    End Sub

    Protected Sub btnCancelar_Click(sender As Object, e As EventArgs) Handles btnCancelar.Click
        refrescar()
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
