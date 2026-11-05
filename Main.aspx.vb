Imports Dapper

Partial Public Class Main
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Page.IsPostBack Then
            ' Si ya hay sesion activa, ir directo al menu
            If Class_Seccion.Compania > 0 AndAlso Class_Seccion.IdUsuario > 0 Then
                MostrarMenu()
            Else
                MostrarLogin()
            End If
        End If
    End Sub

    Private Sub MostrarLogin()
        divLogin.Visible = True
        divMenu.Visible = False
    End Sub

    ' Id de cada aplicacion segun la tabla Aplicaciones
    Private Const APP_FACTURACION As Integer = 1
    Private Const APP_RODAJES As Integer = 2
    Private Const APP_INGGASTOS As Integer = 3
    Private Const APP_COMPRAS As Integer = 4
    Private Const APP_CONTROLES As Integer = 5
    Private Const APP_ENVIOS As Integer = 6
    Private Const APP_LAVADOS As Integer = 7

    Private Sub MostrarMenu()
        divLogin.Visible = False
        divMenu.Visible = True
        lblNombreComp.Text = Class_Seccion.Compania_Nombre
        lblNomUsuario.Text = Class_Seccion.Usuario
        AplicarPermisos()
    End Sub

    Private Sub AplicarPermisos()
        lnkFacturacion.Visible = False
        lnkRodajes.Visible = False
        lnkIngGastos.Visible = False
        lnkCompras.Visible = False
        LnkControles.Visible = False
        lnkEnvios.Visible = False
        lnkLavados.Visible = False

        Dim idsApp As New List(Of Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                idsApp = db.Query(Of Integer)(
                    "SELECT IdAplicacion FROM UsuariosApp WHERE IdUsuario = @IdUsuario AND Estado = 'A'",
                    New With {.IdUsuario = Class_Seccion.IdUsuario}).ToList()
            End Using
        Catch ex As Exception
            lblMensaje.Text = "No se pudieron cargar los permisos del usuario. (" & ex.Message & ")"
            pnlMensaje.Visible = True
        End Try

        lnkFacturacion.Visible = idsApp.Contains(APP_FACTURACION)
        lnkRodajes.Visible = idsApp.Contains(APP_RODAJES)
        lnkIngGastos.Visible = idsApp.Contains(APP_INGGASTOS)
        lnkCompras.Visible = idsApp.Contains(APP_COMPRAS)
        LnkControles.Visible = idsApp.Contains(APP_CONTROLES)
        lnkEnvios.Visible = idsApp.Contains(APP_ENVIOS)
        lnkLavados.Visible = idsApp.Contains(APP_LAVADOS)
    End Sub

    Private Const MAX_INTENTOS As Integer = 3
    Private Const MSG_USUARIO_SUSPENDIDO As String = "Usuario Suspendido o Inactivado"

    Protected Sub btnLogin_Click(sender As Object, e As EventArgs) Handles btnLogin.Click
        lblError.Text = String.Empty

        Dim usuario As String = tbUsuario.Text.Trim()
        Dim password As String = tbPassword.Text.Trim()

        If String.IsNullOrEmpty(usuario) Then
            lblError.Text = "Ingrese el usuario."
            Return
        End If
        If String.IsNullOrEmpty(password) Then
            lblError.Text = "Ingrese la contrasena."
            Return
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()

                ' Validar usuario y contrasena en tabla Usuarios
                Dim cand = db.QueryFirstOrDefault(Of dtoLoginUsuario)(
                    "SELECT IdUsuario, NombreUsr, Estado, IdAgencia FROM Usuarios WHERE NombreUsr = @NombreUsr",
                    New With {.NombreUsr = usuario})

                If cand Is Nothing Then
                    lblError.Text = "Usuario o contrasena invalidos."
                    tbPassword.Text = String.Empty
                    Return
                End If

                ' Solo ingresan los usuarios con Estado = 'A'
                If cand.Estado Is Nothing OrElse cand.Estado.Trim() <> "A" Then
                    lblError.Text = MSG_USUARIO_SUSPENDIDO
                    tbPassword.Text = String.Empty
                    Return
                End If

                Dim usr = db.QueryFirstOrDefault(Of dtoLoginUsuario)(
                    "SELECT IdUsuario, NombreUsr, Estado, IdAgencia FROM Usuarios " &
                    "WHERE IdUsuario = @IdUsuario AND Password = @Password AND Estado = 'A'",
                    New With {.IdUsuario = cand.IdUsuario, .Password = password})

                If usr Is Nothing Then
                    ' Al tercer intento fallido el usuario pasa a Suspendido ('S')
                    Dim intentos = db.QueryFirst(Of Integer)(
                        "UPDATE Usuarios SET IntentosFallidos = IntentosFallidos + 1, " &
                        "Estado = CASE WHEN IntentosFallidos + 1 >= @Max THEN 'S' ELSE Estado END " &
                        "OUTPUT inserted.IntentosFallidos WHERE IdUsuario = @IdUsuario",
                        New With {.IdUsuario = cand.IdUsuario, .Max = MAX_INTENTOS})
                    lblError.Text = If(intentos >= MAX_INTENTOS, MSG_USUARIO_SUSPENDIDO, "Usuario o contrasena invalidos.")
                    tbPassword.Text = String.Empty
                    Return
                End If

                db.Execute("UPDATE Usuarios SET IntentosFallidos = 0 WHERE IdUsuario = @IdUsuario",
                           New With {.IdUsuario = usr.IdUsuario})

                ' Clave inicial (secuencia 12345): el usuario debe cambiarla antes de entrar
                If password = CLAVE_INICIAL Then
                    ViewState("IdUsrCambio") = usr.IdUsuario
                    LimpiarModalClave()
                    MostrarModal("modalClave")
                    Return
                End If

                If Not CompletarLogin(db, usr) Then Return

            End Using

            MostrarMenu()

        Catch ex As Exception
            lblError.Text = "Error al iniciar sesion: " & ex.Message
        End Try
    End Sub

    ' Carga la compania y la sesion del usuario ya validado
    Private Function CompletarLogin(ByVal db As IDbConnection, ByVal usr As dtoLoginUsuario) As Boolean
        ' Obtener datos de la compania
        Dim comp = db.QueryFirstOrDefault(Of dtoLoginCompania)(
            "SELECT IdCompania, NombreComp, Direccion, Telefono, rnc FROM Companias WHERE IdCompania = @IdCompania",
            New With {.IdCompania = 1})

        If comp Is Nothing Then
            lblError.Text = "Compania no encontrada."
            Return False
        End If

        ' Guardar en sesion
        Class_Seccion.Compania = CInt(comp.IdCompania)
        Class_Seccion.Compania_Nombre = CStr(comp.NombreComp)
        Class_Seccion.Compania_Direccion = CStr(comp.Direccion)
        Class_Seccion.Compania_Telefono = CStr(comp.Telefono)
        Class_Seccion.Compania_RNC = CStr(comp.rnc)

        Class_Seccion.IdUsuario = CInt(usr.IdUsuario)
        Class_Seccion.IdAgencia = CInt(usr.IdAgencia)
        Class_Seccion.Usuario = CStr(usr.NombreUsr)

        ' Proceso de cierre del dia anterior
        Try
            db.Execute("EXEC sp_IngresosDia @IdCompania, @Fecha, @IdUsuario",
                       New With {.IdCompania = Class_Seccion.Compania, .IdUsuario = Class_Seccion.IdUsuario,
                                 .Fecha = Date.Today.AddDays(-1)})
        Catch
            ' No bloquear el login si el SP falla
        End Try
        Return True
    End Function

    Protected Sub btnSalir_Click(sender As Object, e As EventArgs) Handles btnSalir.Click
        Session.Clear()
        Session.Abandon()
        Class_Seccion.Compania = 0
        Class_Seccion.IdUsuario = 0
        Class_Seccion.Usuario = String.Empty
        Class_Seccion.Compania_Nombre = String.Empty
        MostrarLogin()
        tbUsuario.Text = String.Empty
        tbPassword.Text = String.Empty
    End Sub

    Protected Sub lnkFacturacion_Click(sender As Object, e As EventArgs) Handles lnkFacturacion.Click
        Response.Redirect("~/base_Facturacion.aspx")
    End Sub

    Protected Sub lnkIngGastos_Click(sender As Object, e As EventArgs) Handles lnkIngGastos.Click
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

    Private Sub lnkRodajes_Click(sender As Object, e As EventArgs) Handles lnkRodajes.Click
        Response.Redirect("~/base_Rodajes.aspx")
    End Sub

    Private Sub lnkCompras_Click(sender As Object, e As EventArgs) Handles lnkCompras.Click
        Response.Redirect("~/base_Compras.aspx")
    End Sub

    Private Sub lnkControles_Click(sender As Object, e As EventArgs) Handles LnkControles.Click
        Response.Redirect("~/base_Controles.aspx")
    End Sub

    Private Sub lnkEnvios_Click(sender As Object, e As EventArgs) Handles lnkEnvios.Click
        Response.Redirect("~/base_Envios.aspx")
    End Sub

    Private Sub lnkLavados_Click(sender As Object, e As EventArgs) Handles lnkLavados.Click
        Response.Redirect("~/base_Lavados.aspx")
    End Sub

#Region "Cambio de clave (clave inicial 12345)"

    ' Secuencia asignada a todo usuario nuevo; obliga a cambiar la clave en el primer ingreso
    Private Const CLAVE_INICIAL As String = "12345"
    Private Const CLAVE_MIN_LARGO As Integer = 6

    Private Sub LimpiarModalClave()
        lblErrorClave.Text = String.Empty
    End Sub

    Private Sub MostrarModal(ByVal idModal As String)
        ' Se espera a 'load' porque jQuery/bootstrap se cargan despues del contenido
        ClientScript.RegisterStartupScript(Me.GetType(), "mostrar_" & idModal,
            "window.addEventListener('load', function () { $('#" & idModal & "').modal({backdrop: 'static', keyboard: false}); });", True)
    End Sub

    Protected Sub btnCambiarClave_Click(sender As Object, e As EventArgs) Handles btnCambiarClave.Click
        Dim idUsr As Integer = If(ViewState("IdUsrCambio") IsNot Nothing, CInt(ViewState("IdUsrCambio")), 0)
        If idUsr = 0 Then
            lblError.Text = "Su sesion de cambio de clave expiro. Ingrese nuevamente."
            Return
        End If

        ' La clave inicial ya se valido en el login: no se muestra ni se vuelve a pedir
        Dim actual As String = CLAVE_INICIAL
        Dim nueva As String = tbClaveNueva.Text
        Dim confirma As String = tbClaveConfirma.Text

        Dim msg As String = Nothing
        If nueva = "" OrElse confirma = "" Then
            msg = "Complete todos los campos."
        ElseIf nueva <> confirma Then
            msg = "La nueva clave y su confirmacion no coinciden."
        ElseIf nueva.Length < CLAVE_MIN_LARGO Then
            msg = "La nueva clave debe tener al menos " & CLAVE_MIN_LARGO & " caracteres."
        ElseIf nueva = CLAVE_INICIAL OrElse nueva = actual Then
            msg = "La nueva clave debe ser diferente a la actual."
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim usr = db.QueryFirstOrDefault(Of dtoLoginUsuario)(
                    "SELECT IdUsuario, NombreUsr, Estado, IdAgencia FROM Usuarios " &
                    "WHERE IdUsuario = @IdUsuario AND Password = @Password AND Estado = 'A'",
                    New With {.IdUsuario = idUsr, .Password = actual})

                If msg Is Nothing AndAlso usr Is Nothing Then msg = "La clave ya fue cambiada. Ingrese nuevamente."

                If msg IsNot Nothing Then
                    lblErrorClave.Text = msg
                    MostrarModal("modalClave")
                    Return
                End If

                db.Execute("UPDATE Usuarios SET Password = @Password WHERE IdUsuario = @IdUsuario",
                           New With {.Password = nueva, .IdUsuario = idUsr})

                ViewState("IdUsrCambio") = Nothing
                If Not CompletarLogin(db, usr) Then Return
            End Using

            MostrarMenu()
        Catch ex As Exception
            lblErrorClave.Text = "No se pudo cambiar la clave. (" & ex.Message & ")"
            MostrarModal("modalClave")
        End Try
    End Sub

#End Region

End Class
