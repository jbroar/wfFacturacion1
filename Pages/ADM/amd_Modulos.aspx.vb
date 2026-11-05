Imports System.Data
Imports Dapper

' Mantenimiento de modulos (tabla Aplicaciones) y de la asignacion de modulos
' a usuarios (tabla UsuariosApp). Main.aspx lee UsuariosApp para mostrar el menu.
Partial Public Class amd_Modulos
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) Then
            Response.Redirect("~/Main.aspx")
        End If

        lblMensaje.Text = Nothing

        If Not Page.IsPostBack Then
            CargarUsuarios()
            CargarModulos()
            CargarModulosUsuario()
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

#Region "Carga de datos"

    Private Sub CargarUsuarios()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim usuarios = db.Query(Of DtoUsuarioList)("SELECT IdUsuario, NombreUsr FROM Usuarios ORDER BY NombreUsr").ToList()
                ddlUsuario.Items.Clear()
                ddlUsuario.Items.Add(New ListItem("-- Seleccione un usuario --", "0"))
                For Each u In usuarios
                    ddlUsuario.Items.Add(New ListItem(u.NombreUsr, u.IdUsuario.ToString()))
                Next
            End Using
        Catch ex As Exception
            lblMensaje.Text = "No se pudo cargar la lista de usuarios. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub CargarModulos()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptModulos.DataSource = db.Query(Of DtoAplicacionList)("EXEC sp_Aplicaciones_list").ToList()
                rptModulos.DataBind()
            End Using
        Catch ex As Exception
            lblMensaje.Text = "No se pudo cargar la lista de modulos. (" & ex.Message & ")"
        End Try
    End Sub

    Private Function IdUsuarioSeleccionado() As Integer
        Dim id As Integer
        Integer.TryParse(ddlUsuario.SelectedValue, id)
        Return id
    End Function

    Private Sub CargarModulosUsuario()
        Dim idUsuario As Integer = IdUsuarioSeleccionado()
        btnAsignarModulo.Enabled = idUsuario > 0

        If idUsuario = 0 Then
            rptUsuarioModulos.DataSource = Nothing
            rptUsuarioModulos.DataBind()
            Return
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptUsuarioModulos.DataSource = db.Query(Of DtoUsuarioAppList)(
                    "SELECT ua.IdUsuario, ua.IdAplicacion, a.Aplicacion, ua.Estado " &
                    "FROM UsuariosApp ua INNER JOIN Aplicaciones a ON a.Id = ua.IdAplicacion " &
                    "WHERE ua.IdUsuario = @IdUsuario ORDER BY a.Aplicacion",
                    New With {.IdUsuario = idUsuario}).ToList()
                rptUsuarioModulos.DataBind()
            End Using
        Catch ex As Exception
            lblMensaje.Text = "No se pudieron cargar los modulos del usuario. (" & ex.Message & ")"
        End Try
    End Sub

#End Region

#Region "Modal de modulos"

    Protected Sub btnNuevoModulo_Click(sender As Object, e As EventArgs) Handles btnNuevoModulo.Click
        hfIdModulo.Value = "0"
        tbModulo.Text = Nothing
        lblTituloModulo.Text = "Registrar Modulo"
        MostrarModal("modalModulo")
    End Sub

    Protected Sub rptModulos_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptModulos.ItemCommand
        Dim idModulo As Integer = CInt(ClsFunciones.ValidarNumero(e.CommandArgument))
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim mod1 = db.QueryFirstOrDefault(Of DtoAplicacionList)("EXEC sp_Aplicaciones_edit @Id", New With {.Id = idModulo})
                If mod1 Is Nothing Then Return

                If e.CommandName = "editar" Then
                    hfIdModulo.Value = idModulo.ToString()
                    tbModulo.Text = mod1.Aplicacion
                    lblTituloModulo.Text = "Editar Modulo"
                    MostrarModal("modalModulo")

                ElseIf e.CommandName = "estado" Then
                    Dim nuevo As String = If(mod1.Estado.Trim() = "A", "I", "A")
                    If EjecutarSp(db, "sp_Aplicaciones_est", New With {.Id = idModulo, .Estado = nuevo}) <> 0 Then
                        lblMensaje.Text = "No se pudo cambiar el estado del modulo."
                    End If
                    CargarModulos()
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub btnGuardarModulo_Click(sender As Object, e As EventArgs) Handles btnGuardarModulo.Click
        Dim nombre As String = tbModulo.Text.Trim()
        Dim idModulo As Integer = CInt(ClsFunciones.ValidarNumero(hfIdModulo.Value))

        If nombre = "" Then
            lblMensaje.Text = "Ingrese el nombre del modulo."
            MostrarModal("modalModulo")
            Return
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim existe As Integer = db.ExecuteScalar(Of Integer)(
                    "SELECT COUNT(1) FROM Aplicaciones WHERE Aplicacion = @Aplicacion AND Id <> @Id",
                    New With {.Aplicacion = nombre, .Id = idModulo})
                If existe > 0 Then
                    lblMensaje.Text = "Ya existe un modulo con ese nombre."
                    MostrarModal("modalModulo")
                    Return
                End If

                ' Un modulo nuevo se registra Activo; al editar se conserva su estado
                Dim estado As String = "A"
                If idModulo > 0 Then
                    estado = db.ExecuteScalar(Of String)("SELECT Estado FROM Aplicaciones WHERE Id = @Id", New With {.Id = idModulo})
                    estado = If(estado, "A").Trim()
                End If

                If EjecutarSp(db, "sp_Aplicaciones_mant", New With {.Id = idModulo, .Aplicacion = nombre, .Estado = estado}) <> 0 Then
                    lblMensaje.Text = "Registro de modulo no realizado."
                    MostrarModal("modalModulo")
                    Return
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al guardar el modulo. (" & ex.Message & ")"
            MostrarModal("modalModulo")
            Return
        End Try

        CargarModulos()
    End Sub

#End Region

#Region "Asignacion de modulos a usuarios"

    Protected Sub ddlUsuario_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlUsuario.SelectedIndexChanged
        CargarModulosUsuario()
    End Sub

    Protected Sub btnAsignarModulo_Click(sender As Object, e As EventArgs) Handles btnAsignarModulo.Click
        Dim idUsuario As Integer = IdUsuarioSeleccionado()
        If idUsuario = 0 Then Return

        Try
            Using db = DbConnectionFactory.CrearConexion()
                ' Solo modulos activos que el usuario aun no tiene asignados
                Dim disponibles = db.Query(Of DtoAplicacionList)(
                    "SELECT Id, Aplicacion FROM Aplicaciones " &
                    "WHERE Estado = 'A' AND Id NOT IN (SELECT IdAplicacion FROM UsuariosApp WHERE IdUsuario = @IdUsuario) " &
                    "ORDER BY Aplicacion",
                    New With {.IdUsuario = idUsuario}).ToList()

                If disponibles.Count = 0 Then
                    lblMensaje.Text = "El usuario ya tiene todos los modulos activos asignados."
                    Return
                End If

                ddlModuloAsignar.Items.Clear()
                For Each m In disponibles
                    ddlModuloAsignar.Items.Add(New ListItem(m.Aplicacion, m.Id.ToString()))
                Next
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return
        End Try

        lblUsuarioAsignar.Text = ddlUsuario.SelectedItem.Text
        MostrarModal("modalAsignar")
    End Sub

    Protected Sub btnGuardarAsignacion_Click(sender As Object, e As EventArgs) Handles btnGuardarAsignacion.Click
        Dim idUsuario As Integer = IdUsuarioSeleccionado()
        Dim idModulo As Integer = CInt(ClsFunciones.ValidarNumero(ddlModuloAsignar.SelectedValue))
        If idUsuario = 0 OrElse idModulo = 0 Then Return

        Try
            Using db = DbConnectionFactory.CrearConexion()
                ' La PK es (IdUsuario, IdAplicacion): si ya existe solo se reactiva
                db.Execute(
                    "IF EXISTS (SELECT 1 FROM UsuariosApp WHERE IdUsuario = @IdUsuario AND IdAplicacion = @IdAplicacion) " &
                    "UPDATE UsuariosApp SET Estado = 'A' WHERE IdUsuario = @IdUsuario AND IdAplicacion = @IdAplicacion " &
                    "ELSE INSERT INTO UsuariosApp (IdUsuario, IdAplicacion, Estado) VALUES (@IdUsuario, @IdAplicacion, 'A')",
                    New With {.IdUsuario = idUsuario, .IdAplicacion = idModulo})
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al asignar el modulo. (" & ex.Message & ")"
        End Try

        CargarModulosUsuario()
    End Sub

    Protected Sub rptUsuarioModulos_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptUsuarioModulos.ItemCommand
        Dim idUsuario As Integer = IdUsuarioSeleccionado()
        Dim idModulo As Integer = CInt(ClsFunciones.ValidarNumero(e.CommandArgument))
        If idUsuario = 0 Then Return

        Try
            Using db = DbConnectionFactory.CrearConexion()
                If e.CommandName = "estado" Then
                    db.Execute(
                        "UPDATE UsuariosApp SET Estado = CASE WHEN RTRIM(Estado) = 'A' THEN 'I' ELSE 'A' END " &
                        "WHERE IdUsuario = @IdUsuario AND IdAplicacion = @IdAplicacion",
                        New With {.IdUsuario = idUsuario, .IdAplicacion = idModulo})
                ElseIf e.CommandName = "quitar" Then
                    db.Execute("DELETE FROM UsuariosApp WHERE IdUsuario = @IdUsuario AND IdAplicacion = @IdAplicacion",
                               New With {.IdUsuario = idUsuario, .IdAplicacion = idModulo})
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try

        CargarModulosUsuario()
    End Sub

#End Region

#Region "Utilidades"

    ' Los sp_Aplicaciones_* devuelven su resultado con RETURN (0 = ok), no con SELECT
    Private Function EjecutarSp(ByVal db As IDbConnection, ByVal nombreSp As String, ByVal parametros As Object) As Integer
        Dim prm As New DynamicParameters(parametros)
        prm.Add("@Ret", dbType:=DbType.Int32, direction:=ParameterDirection.ReturnValue)
        db.Execute(nombreSp, prm, commandType:=CommandType.StoredProcedure)
        Return prm.Get(Of Integer)("@Ret")
    End Function

    Private Sub MostrarModal(ByVal idModal As String)
        ' Se espera a 'load' porque jQuery/bootstrap se cargan despues del contenido en el master
        ClientScript.RegisterStartupScript(Me.GetType(), "mostrar_" & idModal,
            "window.addEventListener('load', function () { $('#" & idModal & "').modal('show'); });", True)
    End Sub

#End Region

End Class
