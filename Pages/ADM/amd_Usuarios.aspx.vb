Imports Dapper
Imports System.Data

Partial Public Class amd_Usuarios
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "amd_Usuarios.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        ' Solo el usuario admin puede registrar y mantener usuarios
        If Not EsAdmin() Then Response.Redirect("~/Main.aspx")

        lblMensaje.Text = Nothing

        If Not Page.IsPostBack Then
            refrescar()
        End If
    End Sub

    ' Clave que recibe todo usuario nuevo; debe cambiarla en su primer ingreso (Main.aspx)
    Private Const CLAVE_INICIAL As String = "12345"

    Private Shared Function EsAdmin() As Boolean
        Return String.Equals(Class_Seccion.Usuario, "admin", StringComparison.OrdinalIgnoreCase)
    End Function

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim Pad = db.Query(Of DtoUsuarioList)("EXEC sp_Usuarios_list @IdUsuario",
                                                        New With {.IdUsuario = Class_Seccion.IdUsuario}).ToList()
                rptUsuarios.DataSource = Pad
                rptUsuarios.DataBind()

                BindAplicaciones(db)
            End Using

            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            pnlMensaje.Visible = False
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

    Function mSelecciona(ByVal pUsuario As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoUsuariosEdit)("EXEC sp_Usuarios_edit @IdUsuario",
                                                 New With {.IdUsuario = pUsuario})
                If dat IsNot Nothing Then
                    tbIdUsuario.Text = dat.IdUsuario
                    tbNombreUsr.Text = dat.NombreUsr
                    ucAgencia.SelectedValue = dat.IdAgencia
                    ' La clave existente nunca se muestra
                    lblClave.Text = "********"
                    tbEmail.Text = dat.Email
                    tbEmailNormalizado.Text = dat.EmailNormalizado
                    lblEstado.Text = dat.DescEstado

                    Dim idsApp = db.Query(Of Integer)(
                        "SELECT IdAplicacion FROM UsuariosApp WHERE IdUsuario = @IdUsuario AND Estado = 'A'",
                        New With {.IdUsuario = pUsuario}).ToList()
                    For Each rowApp As RepeaterItem In rpt_Facturas.Items
                        Dim chk As CheckBox = CType(rowApp.FindControl("chkAplicacion"), CheckBox)
                        Dim hid As HiddenField = CType(rowApp.FindControl("hidIdAplicacion"), HiddenField)
                        chk.Checked = idsApp.Contains(CInt(hid.Value))
                    Next

                    If dat.Estado <> "A" Then
                        lblEstado.ForeColor = Drawing.Color.Red
                        btnActivar.Visible = True
                        btnInactivar.Visible = False
                        NoDisponibles()
                    Else
                        lblEstado.ForeColor = Drawing.Color.Blue
                        btnActivar.Visible = False
                        btnInactivar.Visible = True
                        btnEditar.Visible = False
                        btnGuardar.Visible = True
                        Disponibles()
                    End If
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptUsuariosRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptUsuarios.ItemCommand
        If e.CommandName = "select" Then
            Dim pUsuario As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
            mSelecciona(pUsuario)
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnListar.Enabled = True
        End If
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Usuarios_est @IdUsuario, @Estado",
                       New With {.IdUsuario = tbIdUsuario.Text, .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Usuarios_est @IdUsuario, @Estado",
                       New With {.IdUsuario = tbIdUsuario.Text, .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()
        tbNombreUsr.Text = Nothing : tbNombreUsr.ForeColor = Drawing.Color.Black
        ucAgencia.ForeColor = Drawing.Color.Black
        tbIdUsuario.Text = Nothing
        lblClave.Text = Nothing
        tbEmail.Text = Nothing : tbEmail.ForeColor = Drawing.Color.Black
        tbEmailNormalizado.Text = Nothing : tbEmailNormalizado.ForeColor = Drawing.Color.Black
    End Sub

    Sub Disponibles()
        tbNombreUsr.Enabled = True : tbNombreUsr.ForeColor = Drawing.Color.Blue
        ucAgencia.Enabled = True : ucAgencia.ForeColor = Drawing.Color.Blue
        tbEmail.Enabled = True : tbEmail.ForeColor = Drawing.Color.Blue
        tbEmailNormalizado.Enabled = True : tbEmailNormalizado.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbIdUsuario.Enabled = False : tbIdUsuario.ForeColor = Drawing.Color.Red
        tbNombreUsr.Enabled = False : tbNombreUsr.ForeColor = Drawing.Color.Red
        ucAgencia.Enabled = False : ucAgencia.ForeColor = Drawing.Color.Red
        tbEmail.Enabled = False : tbEmail.ForeColor = Drawing.Color.Red
        tbEmailNormalizado.Enabled = False : tbEmailNormalizado.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            refrescar()
            crearRegistro()
        Else
            tbIdUsuario.Focus()
            Return
        End If
    End Sub

    Function Mantenimiento() As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                ' Email y EmailNormalizado son NOT NULL en la tabla Usuarios
                If String.IsNullOrWhiteSpace(tbEmail.Text) Then
                    lblMensaje.Text = "Ingrese el email."
                    Return False
                End If
                Dim emailNorm As String = tbEmailNormalizado.Text.Trim()
                If emailNorm = "" Then emailNorm = tbEmail.Text.Trim().ToUpperInvariant()

                ' sp_Usuarios_mant devuelve el resultado con RETURN, no con SELECT
                Dim prm As New DynamicParameters()
                Dim idUsuario As Integer = CInt(ClsFunciones.ValidarNumero(tbIdUsuario.Text))
                Dim pPassword As String
                Dim nombre As String = tbNombreUsr.Text.Trim()
                If nombre = "" Then
                    lblMensaje.Text = "Ingrese el nombre del usuario."
                    Return False
                End If

                ' Verifica que el usuario no exista ya en la aplicacion (por nombre o por email)
                If db.ExecuteScalar(Of Integer)(
                        "SELECT COUNT(1) FROM Usuarios WHERE NombreUsr = @NombreUsr AND IdUsuario <> @IdUsuario",
                        New With {.NombreUsr = nombre, .IdUsuario = idUsuario}) > 0 Then
                    lblMensaje.Text = "El usuario '" & nombre & "' ya existe en la aplicacion."
                    Return False
                End If
                If db.ExecuteScalar(Of Integer)(
                        "SELECT COUNT(1) FROM Usuarios WHERE (Email = @Email OR EmailNormalizado = @EmailNor) AND IdUsuario <> @IdUsuario",
                        New With {.Email = tbEmail.Text.Trim(), .EmailNor = emailNorm, .IdUsuario = idUsuario}) > 0 Then
                    lblMensaje.Text = "Ya existe un usuario registrado con ese email."
                    Return False
                End If

                If idUsuario = 0 Then
                    pPassword = CLAVE_INICIAL
                Else
                    ' sp_Usuarios_mant reescribe Password: se conserva la actual
                    pPassword = db.ExecuteScalar(Of String)("SELECT Password FROM Usuarios WHERE IdUsuario = @IdUsuario",
                                                            New With {.IdUsuario = idUsuario})
                End If
                prm.Add("@IdUsuario", idUsuario)
                prm.Add("@IdAgencia", ucAgencia.SelectedValue)
                prm.Add("@NombreUsr", nombre)
                prm.Add("@Password", pPassword)
                prm.Add("@Email", tbEmail.Text.Trim())
                prm.Add("@EmailNormalizado", emailNorm)
                prm.Add("@Estado", "A")
                prm.Add("@Ret", dbType:=DbType.Int32, direction:=ParameterDirection.ReturnValue)
                db.Execute("sp_Usuarios_mant", prm, commandType:=CommandType.StoredProcedure)
                Dim iRes As Integer = prm.Get(Of Integer)("@Ret")
                If iRes <> 0 Then
                    lblMensaje.Text = "Actualizacion no realizada"
                    Return False
                End If

                ' En un usuario nuevo el IdUsuario lo genera la BD (identity): se busca el recien creado
                If idUsuario = 0 Then
                    idUsuario = db.ExecuteScalar(Of Integer)(
                        "SELECT ISNULL(MAX(IdUsuario), 0) FROM Usuarios WHERE NombreUsr = @NombreUsr AND Email = @Email",
                        New With {.NombreUsr = nombre, .Email = tbEmail.Text.Trim()})
                End If

                GuardarAplicaciones(db, idUsuario)
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Private Sub GuardarAplicaciones(ByVal db As IDbConnection, ByVal idUsuario As Integer)
        db.Execute("DELETE FROM UsuariosApp WHERE IdUsuario = @IdUsuario",
                   New With {.IdUsuario = idUsuario})

        For Each rowApp As RepeaterItem In rpt_Facturas.Items
            Dim chk As CheckBox = CType(rowApp.FindControl("chkAplicacion"), CheckBox)
            Dim hid As HiddenField = CType(rowApp.FindControl("hidIdAplicacion"), HiddenField)
            If chk.Checked Then
                db.Execute(
                    "INSERT INTO UsuariosApp (IdUsuario, IdAplicacion, Estado) VALUES (@IdUsuario, @IdAplicacion, 'A')",
                    New With {.IdUsuario = idUsuario, .IdAplicacion = CInt(hid.Value)})
            End If
        Next
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        crearRegistro()
    End Sub

    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click
        pnlMensaje.Visible = False
        btnCrear.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        Disponibles()
    End Sub

    Sub crearRegistro()
        Disponibles()
        divListado.Visible = False
        divFormulario.Visible = True

        For Each rowApp As RepeaterItem In rpt_Facturas.Items
            Dim chk As CheckBox = CType(rowApp.FindControl("chkAplicacion"), CheckBox)
            chk.Checked = False
        Next

        lblClave.Text = "Clave inicial " & CLAVE_INICIAL & " (debe cambiarla al ingresar)"
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True
        btnCrear.Enabled = False
        btnEditar.Visible = False
        btnGuardar.Visible = True
    End Sub

#Region "Mantenimiento de Aplicaciones (modal)"

    ' Carga la lista de aplicaciones: todas en el modal, solo las activas como opciones del usuario
    Private Sub BindAplicaciones(ByVal db As IDbConnection)
        Dim datApp = db.Query(Of DtoAplicacionList)("EXEC sp_Aplicaciones_list").ToList()
        rptAppsMant.DataSource = datApp
        rptAppsMant.DataBind()
        rpt_Facturas.DataSource = datApp.Where(Function(a) a.Estado.Trim() = "A").ToList()
        rpt_Facturas.DataBind()
    End Sub

    ' Igual que BindAplicaciones, pero conserva los checks que el usuario ya habia marcado en el formulario
    Private Sub RecargarAplicaciones()
        Dim marcadas As New List(Of Integer)
        For Each rowApp As RepeaterItem In rpt_Facturas.Items
            If CType(rowApp.FindControl("chkAplicacion"), CheckBox).Checked Then
                marcadas.Add(CInt(CType(rowApp.FindControl("hidIdAplicacion"), HiddenField).Value))
            End If
        Next

        Using db = DbConnectionFactory.CrearConexion()
            BindAplicaciones(db)
        End Using

        For Each rowApp As RepeaterItem In rpt_Facturas.Items
            Dim id As Integer = CInt(CType(rowApp.FindControl("hidIdAplicacion"), HiddenField).Value)
            CType(rowApp.FindControl("chkAplicacion"), CheckBox).Checked = marcadas.Contains(id)
        Next
    End Sub

    Private Sub LimpiarModalApp()
        hfIdApp.Value = "0"
        hfEstadoApp.Value = "A"
        tbAplicacion.Text = Nothing
        lblTituloApp.Text = "Registrar Aplicacion"
    End Sub

    Private Sub MostrarModal(ByVal idModal As String)
        ' Se espera a 'load' porque jQuery/bootstrap se cargan despues del contenido en el master
        ClientScript.RegisterStartupScript(Me.GetType(), "mostrar_" & idModal,
            "window.addEventListener('load', function () { $('#" & idModal & "').modal('show'); });", True)
    End Sub

    Private Function MantAplicacion(ByVal db As IDbConnection, ByVal id As Integer, ByVal nombre As String, ByVal estado As String) As Integer
        Dim prm As New DynamicParameters()
        prm.Add("@Id", id)
        prm.Add("@Aplicacion", nombre)
        prm.Add("@Estado", estado)
        prm.Add("@Ret", dbType:=DbType.Int32, direction:=ParameterDirection.ReturnValue)
        db.Execute("sp_Aplicaciones_mant", prm, commandType:=CommandType.StoredProcedure)
        Return prm.Get(Of Integer)("@Ret")
    End Function

    Protected Sub btnGuardarApp_Click(sender As Object, e As EventArgs) Handles btnGuardarApp.Click
        Try
            Dim nombre As String = tbAplicacion.Text.Trim()
            Dim id As Integer = CInt(ClsFunciones.ValidarNumero(hfIdApp.Value))
            If nombre = "" Then
                lblMensajeApp.Text = "Ingrese el nombre de la aplicacion."
            Else
                Using db = DbConnectionFactory.CrearConexion()
                    Dim existe As Integer = db.ExecuteScalar(Of Integer)(
                        "SELECT COUNT(1) FROM Aplicaciones WHERE Aplicacion = @Aplicacion AND Id <> @Id",
                        New With {.Aplicacion = nombre, .Id = id})
                    If existe > 0 Then
                        lblMensajeApp.Text = "La aplicacion ya existe."
                    ElseIf MantAplicacion(db, id, nombre, hfEstadoApp.Value) <> 0 Then
                        lblMensajeApp.Text = "Actualizacion no realizada"
                    Else
                        LimpiarModalApp()
                    End If
                End Using
                ' La aplicacion queda en la lista del modal y disponible de inmediato como opcion del usuario
                RecargarAplicaciones()
            End If
        Catch ex As Exception
            lblMensajeApp.Text = "Error al guardar la aplicacion. (" & ex.Message & ")"
        End Try
        MostrarModal("modalAplicacion")
    End Sub

    Protected Sub btnNuevaApp_Click(sender As Object, e As EventArgs) Handles btnNuevaApp.Click
        LimpiarModalApp()
        MostrarModal("modalAplicacion")
    End Sub

    Protected Sub rptAppsMant_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptAppsMant.ItemCommand
        Try
            If e.CommandName = "editar" Then
                Using db = DbConnectionFactory.CrearConexion()
                    Dim a = db.QueryFirstOrDefault(Of DtoAplicacionList)("EXEC sp_Aplicaciones_edit @Id",
                                                                         New With {.Id = CInt(e.CommandArgument)})
                    If a IsNot Nothing Then
                        hfIdApp.Value = a.Id.ToString()
                        hfEstadoApp.Value = a.Estado.Trim()
                        tbAplicacion.Text = a.Aplicacion
                        lblTituloApp.Text = "Editar Aplicacion"
                    End If
                End Using
            ElseIf e.CommandName = "estado" Then
                Dim partes() As String = e.CommandArgument.ToString().Split("|"c)
                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_Aplicaciones_est @Id, @Estado",
                               New With {.Id = CInt(partes(0)), .Estado = partes(1)})
                End Using
                LimpiarModalApp()
                RecargarAplicaciones()
            End If
        Catch ex As Exception
            lblMensajeApp.Text = "Error en el mantenimiento de aplicaciones. (" & ex.Message & ")"
        End Try
        MostrarModal("modalAplicacion")
    End Sub

#End Region

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class

'==========================================================================================================
'==========================================================================================================
'Imports System.Data
'Imports Dapper

'Partial Public Class amd_Usuarios
'    Inherits System.Web.UI.Page

'    Dim pPrograma As String = "amd_Usuarios.aspx"
'    Dim pCompania As Integer

'    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
'        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
'            pCompania = Class_Seccion.Compania
'        Else
'            Response.Redirect("~/Main.aspx")
'        End If

'        ' Solo el usuario admin puede registrar y mantener usuarios
'        If Not EsAdmin() Then Response.Redirect("~/Main.aspx")

'        lblMensaje.Text = Nothing

'        If Not Page.IsPostBack Then
'            refrescar()
'        End If
'    End Sub

'    ' Clave que recibe todo usuario nuevo; debe cambiarla en su primer ingreso (Main.aspx)
'    Private Const CLAVE_INICIAL As String = "12345"

'    Private Shared Function EsAdmin() As Boolean
'        Return String.Equals(Class_Seccion.Usuario, "admin", StringComparison.OrdinalIgnoreCase)
'    End Function

'    Private Sub refrescar()
'        Try
'            Using db = DbConnectionFactory.CrearConexion()
'                Dim Pad = db.Query(Of DtoUsuarioList)("EXEC sp_Usuarios_list @IdUsuario",
'                                                        New With {.IdUsuario = Class_Seccion.IdUsuario}).ToList()
'                rptUsuarios.DataSource = Pad
'                rptUsuarios.DataBind()

'                BindAplicaciones(db)
'            End Using

'            mLimpiarCampos()
'            divListado.Visible = True
'            divFormulario.Visible = False
'            pnlMensaje.Visible = False
'            btnCrear.Enabled = True
'            btnListar.Enabled = True
'            btnEditar.Visible = False
'            btnGuardar.Visible = False
'            btnActivar.Visible = False
'            btnInactivar.Visible = False

'        Catch ex As Exception
'            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
'        End Try
'    End Sub

'    Function mSelecciona(ByVal pUsuario As Integer) As Boolean
'        Try
'            Using db = DbConnectionFactory.CrearConexion()
'                Dim dat = db.QueryFirstOrDefault(Of dtoUsuariosEdit)("EXEC sp_Usuarios_edit @IdUsuario",
'                                                 New With {.IdUsuario = pUsuario})
'                If dat IsNot Nothing Then
'                    tbIdUsuario.Text = dat.IdUsuario
'                    tbNombreUsr.Text = dat.NombreUsr
'                    ucAgencia.SelectedValue = dat.IdAgencia
'                    ' La clave existente nunca se muestra
'                    lblClave.Text = "********"
'                    tbEmail.Text = dat.Email
'                    tbEmailNormalizado.Text = dat.EmailNormalizado
'                    lblEstado.Text = dat.DescEstado

'                    Dim idsApp = db.Query(Of Integer)(
'                        "SELECT IdAplicacion FROM UsuariosApp WHERE IdUsuario = @IdUsuario AND Estado = 'A'",
'                        New With {.IdUsuario = pUsuario}).ToList()
'                    For Each rowApp As RepeaterItem In rpt_Facturas.Items
'                        Dim chk As CheckBox = CType(rowApp.FindControl("chkAplicacion"), CheckBox)
'                        Dim hid As HiddenField = CType(rowApp.FindControl("hidIdAplicacion"), HiddenField)
'                        chk.Checked = idsApp.Contains(CInt(hid.Value))
'                    Next

'                    If dat.Estado <> "A" Then
'                        lblEstado.ForeColor = Drawing.Color.Red
'                        btnActivar.Visible = True
'                        btnInactivar.Visible = False
'                        NoDisponibles()
'                    Else
'                        lblEstado.ForeColor = Drawing.Color.Blue
'                        btnActivar.Visible = False
'                        btnInactivar.Visible = True
'                        btnEditar.Visible = False
'                        btnGuardar.Visible = True
'                        Disponibles()
'                    End If
'                End If
'            End Using
'        Catch ex As Exception
'            lblMensaje.Text = ex.Message
'            Return False
'        End Try
'        Return True
'    End Function

'    Protected Sub rptUsuariosRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptUsuarios.ItemCommand
'        If e.CommandName = "select" Then
'            Dim pUsuario As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
'            mSelecciona(pUsuario)
'            divListado.Visible = False
'            divFormulario.Visible = True
'            btnCrear.Enabled = True
'            btnListar.Enabled = True
'        End If
'    End Sub

'    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
'        Using db = DbConnectionFactory.CrearConexion()
'            db.Execute("EXEC sp_Usuarios_est @IdUsuario, @Estado",
'                       New With {.IdUsuario = tbIdUsuario.Text, .Estado = "A"})
'        End Using
'        refrescar()
'    End Sub

'    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
'        Using db = DbConnectionFactory.CrearConexion()
'            db.Execute("EXEC sp_Usuarios_est @IdUsuario, @Estado",
'                       New With {.IdUsuario = tbIdUsuario.Text, .Estado = "I"})
'        End Using
'        refrescar()
'    End Sub

'    Private Sub mLimpiarCampos()
'        tbNombreUsr.Text = Nothing : tbNombreUsr.ForeColor = Drawing.Color.Black
'        ucAgencia.ForeColor = Drawing.Color.Black
'        tbIdUsuario.Text = Nothing
'        lblClave.Text = Nothing
'        tbEmail.Text = Nothing : tbEmail.ForeColor = Drawing.Color.Black
'        tbEmailNormalizado.Text = Nothing : tbEmailNormalizado.ForeColor = Drawing.Color.Black
'    End Sub

'    Sub Disponibles()
'        tbNombreUsr.Enabled = True : tbNombreUsr.ForeColor = Drawing.Color.Blue
'        ucAgencia.Enabled = True : ucAgencia.ForeColor = Drawing.Color.Blue
'        tbEmail.Enabled = True : tbEmail.ForeColor = Drawing.Color.Blue
'        tbEmailNormalizado.Enabled = True : tbEmailNormalizado.ForeColor = Drawing.Color.Blue
'    End Sub

'    Sub NoDisponibles()
'        tbIdUsuario.Enabled = False : tbIdUsuario.ForeColor = Drawing.Color.Red
'        tbNombreUsr.Enabled = False : tbNombreUsr.ForeColor = Drawing.Color.Red
'        ucAgencia.Enabled = False : ucAgencia.ForeColor = Drawing.Color.Red
'        tbEmail.Enabled = False : tbEmail.ForeColor = Drawing.Color.Red
'        tbEmailNormalizado.Enabled = False : tbEmailNormalizado.ForeColor = Drawing.Color.Red
'    End Sub

'    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
'        If Mantenimiento() Then
'            refrescar()
'            crearRegistro()
'        Else
'            tbIdUsuario.Focus()
'            Return
'        End If
'    End Sub

'    Function Mantenimiento() As Boolean
'        Try
'            Using db = DbConnectionFactory.CrearConexion()
'                ' Email y EmailNormalizado son NOT NULL en la tabla Usuarios
'                If String.IsNullOrWhiteSpace(tbEmail.Text) Then
'                    lblMensaje.Text = "Ingrese el email."
'                    Return False
'                End If
'                Dim emailNorm As String = tbEmailNormalizado.Text.Trim()
'                If emailNorm = "" Then emailNorm = tbEmail.Text.Trim().ToUpperInvariant()

'                ' sp_Usuarios_mant devuelve el resultado con RETURN, no con SELECT
'                Dim prm As New DynamicParameters()
'                Dim idUsuario As Integer = CInt(ClsFunciones.ValidarNumero(tbIdUsuario.Text))
'                Dim pPassword As String
'                Dim nombre As String = tbNombreUsr.Text.Trim()
'                If nombre = "" Then
'                    lblMensaje.Text = "Ingrese el nombre del usuario."
'                    Return False
'                End If

'                ' Verifica que el usuario no exista ya en la aplicacion (por nombre o por email)
'                If db.ExecuteScalar(Of Integer)(
'                        "SELECT COUNT(1) FROM Usuarios WHERE NombreUsr = @NombreUsr AND IdUsuario <> @IdUsuario",
'                        New With {.NombreUsr = nombre, .IdUsuario = idUsuario}) > 0 Then
'                    lblMensaje.Text = "El usuario '" & nombre & "' ya existe en la aplicacion."
'                    Return False
'                End If
'                If db.ExecuteScalar(Of Integer)(
'                        "SELECT COUNT(1) FROM Usuarios WHERE (Email = @Email OR EmailNormalizado = @EmailNor) AND IdUsuario <> @IdUsuario",
'                        New With {.Email = tbEmail.Text.Trim(), .EmailNor = emailNorm, .IdUsuario = idUsuario}) > 0 Then
'                    lblMensaje.Text = "Ya existe un usuario registrado con ese email."
'                    Return False
'                End If

'                If idUsuario = 0 Then
'                    pPassword = CLAVE_INICIAL
'                Else
'                    ' sp_Usuarios_mant reescribe Password: se conserva la actual
'                    pPassword = db.ExecuteScalar(Of String)("SELECT Password FROM Usuarios WHERE IdUsuario = @IdUsuario",
'                                                            New With {.IdUsuario = idUsuario})
'                End If
'                prm.Add("@IdUsuario", idUsuario)
'                prm.Add("@IdAgencia", ucAgencia.SelectedValue)
'                prm.Add("@NombreUsr", nombre)
'                prm.Add("@Password", pPassword)
'                prm.Add("@Email", tbEmail.Text.Trim())
'                prm.Add("@EmailNormalizado", emailNorm)
'                prm.Add("@Estado", "A")
'                prm.Add("@Ret", dbType:=DbType.Int32, direction:=ParameterDirection.ReturnValue)
'                db.Execute("sp_Usuarios_mant", prm, commandType:=CommandType.StoredProcedure)
'                Dim iRes As Integer = prm.Get(Of Integer)("@Ret")
'                If iRes <> 0 Then
'                    lblMensaje.Text = "Actualizacion no realizada"
'                    Return False
'                End If

'                ' En un usuario nuevo el IdUsuario lo genera la BD (identity): se busca el recien creado
'                If idUsuario = 0 Then
'                    idUsuario = db.ExecuteScalar(Of Integer)(
'                        "SELECT ISNULL(MAX(IdUsuario), 0) FROM Usuarios WHERE NombreUsr = @NombreUsr AND Email = @Email",
'                        New With {.NombreUsr = nombre, .Email = tbEmail.Text.Trim()})
'                End If

'                GuardarAplicaciones(db, idUsuario)
'            End Using
'        Catch ex As Exception
'            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
'            Return False
'        End Try
'        Return True
'    End Function

'    Private Sub GuardarAplicaciones(ByVal db As IDbConnection, ByVal idUsuario As Integer)
'        db.Execute("DELETE FROM UsuariosApp WHERE IdUsuario = @IdUsuario",
'                   New With {.IdUsuario = idUsuario})

'        For Each rowApp As RepeaterItem In rpt_Facturas.Items
'            Dim chk As CheckBox = CType(rowApp.FindControl("chkAplicacion"), CheckBox)
'            Dim hid As HiddenField = CType(rowApp.FindControl("hidIdAplicacion"), HiddenField)
'            If chk.Checked Then
'                db.Execute(
'                    "INSERT INTO UsuariosApp (IdUsuario, IdAplicacion, Estado) VALUES (@IdUsuario, @IdAplicacion, 'A')",
'                    New With {.IdUsuario = idUsuario, .IdAplicacion = CInt(hid.Value)})
'            End If
'        Next
'    End Sub

'    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
'        refrescar()
'    End Sub

'    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
'        crearRegistro()
'    End Sub

'    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click
'        pnlMensaje.Visible = False
'        btnCrear.Enabled = True
'        btnEditar.Visible = False
'        btnGuardar.Visible = True
'        Disponibles()
'    End Sub

'    Sub crearRegistro()
'        Disponibles()
'        divListado.Visible = False
'        divFormulario.Visible = True

'        For Each rowApp As RepeaterItem In rpt_Facturas.Items
'            Dim chk As CheckBox = CType(rowApp.FindControl("chkAplicacion"), CheckBox)
'            chk.Checked = False
'        Next

'        lblClave.Text = "Clave inicial " & CLAVE_INICIAL & " (debe cambiarla al ingresar)"
'        lblEstado.Text = "(NUEVO)"
'        lblEstado.ForeColor = Drawing.Color.Blue
'        lblEstado.Font.Bold = True
'        btnCrear.Enabled = False
'        btnEditar.Visible = False
'        btnGuardar.Visible = True
'    End Sub

'#Region "Mantenimiento de Aplicaciones (modal)"

'    ' Carga la lista de aplicaciones: todas en el modal, solo las activas como opciones del usuario
'    Private Sub BindAplicaciones(ByVal db As IDbConnection)
'        Dim datApp = db.Query(Of DtoAplicacionList)("EXEC sp_Aplicaciones_list").ToList()
'        rptAppsMant.DataSource = datApp
'        rptAppsMant.DataBind()
'        rpt_Facturas.DataSource = datApp.Where(Function(a) a.Estado.Trim() = "A").ToList()
'        rpt_Facturas.DataBind()
'    End Sub

'    ' Igual que BindAplicaciones, pero conserva los checks que el usuario ya habia marcado en el formulario
'    Private Sub RecargarAplicaciones()
'        Dim marcadas As New List(Of Integer)
'        For Each rowApp As RepeaterItem In rpt_Facturas.Items
'            If CType(rowApp.FindControl("chkAplicacion"), CheckBox).Checked Then
'                marcadas.Add(CInt(CType(rowApp.FindControl("hidIdAplicacion"), HiddenField).Value))
'            End If
'        Next

'        Using db = DbConnectionFactory.CrearConexion()
'            BindAplicaciones(db)
'        End Using

'        For Each rowApp As RepeaterItem In rpt_Facturas.Items
'            Dim id As Integer = CInt(CType(rowApp.FindControl("hidIdAplicacion"), HiddenField).Value)
'            CType(rowApp.FindControl("chkAplicacion"), CheckBox).Checked = marcadas.Contains(id)
'        Next
'    End Sub

'    Private Sub LimpiarModalApp()
'        hfIdApp.Value = "0"
'        hfEstadoApp.Value = "A"
'        tbAplicacion.Text = Nothing
'        lblTituloApp.Text = "Registrar Aplicacion"
'    End Sub

'    Private Sub MostrarModal(ByVal idModal As String)
'        ' Se espera a 'load' porque jQuery/bootstrap se cargan despues del contenido en el master
'        ClientScript.RegisterStartupScript(Me.GetType(), "mostrar_" & idModal,
'            "window.addEventListener('load', function () { $('#" & idModal & "').modal('show'); });", True)
'    End Sub

'    Private Function MantAplicacion(ByVal db As IDbConnection, ByVal id As Integer, ByVal nombre As String, ByVal estado As String) As Integer
'        Dim prm As New DynamicParameters()
'        prm.Add("@Id", id)
'        prm.Add("@Aplicacion", nombre)
'        prm.Add("@Estado", estado)
'        prm.Add("@Ret", dbType:=DbType.Int32, direction:=ParameterDirection.ReturnValue)
'        db.Execute("sp_Aplicaciones_mant", prm, commandType:=CommandType.StoredProcedure)
'        Return prm.Get(Of Integer)("@Ret")
'    End Function

'    Protected Sub btnGuardarApp_Click(sender As Object, e As EventArgs) Handles btnGuardarApp.Click
'        Try
'            Dim nombre As String = tbAplicacion.Text.Trim()
'            Dim id As Integer = CInt(ClsFunciones.ValidarNumero(hfIdApp.Value))
'            If nombre = "" Then
'                lblMensajeApp.Text = "Ingrese el nombre de la aplicacion."
'            Else
'                Using db = DbConnectionFactory.CrearConexion()
'                    Dim existe As Integer = db.ExecuteScalar(Of Integer)(
'                        "SELECT COUNT(1) FROM Aplicaciones WHERE Aplicacion = @Aplicacion AND Id <> @Id",
'                        New With {.Aplicacion = nombre, .Id = id})
'                    If existe > 0 Then
'                        lblMensajeApp.Text = "La aplicacion ya existe."
'                    ElseIf MantAplicacion(db, id, nombre, hfEstadoApp.Value) <> 0 Then
'                        lblMensajeApp.Text = "Actualizacion no realizada"
'                    Else
'                        LimpiarModalApp()
'                    End If
'                End Using
'                ' La aplicacion queda en la lista del modal y disponible de inmediato como opcion del usuario
'                RecargarAplicaciones()
'            End If
'        Catch ex As Exception
'            lblMensajeApp.Text = "Error al guardar la aplicacion. (" & ex.Message & ")"
'        End Try
'        MostrarModal("modalAplicacion")
'    End Sub

'    Protected Sub btnNuevaApp_Click(sender As Object, e As EventArgs) Handles btnNuevaApp.Click
'        LimpiarModalApp()
'        MostrarModal("modalAplicacion")
'    End Sub

'    Protected Sub rptAppsMant_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptAppsMant.ItemCommand
'        Try
'            If e.CommandName = "editar" Then
'                Using db = DbConnectionFactory.CrearConexion()
'                    Dim a = db.QueryFirstOrDefault(Of DtoAplicacionList)("EXEC sp_Aplicaciones_edit @Id",
'                                                                         New With {.Id = CInt(e.CommandArgument)})
'                    If a IsNot Nothing Then
'                        hfIdApp.Value = a.Id.ToString()
'                        hfEstadoApp.Value = a.Estado.Trim()
'                        tbAplicacion.Text = a.Aplicacion
'                        lblTituloApp.Text = "Editar Aplicacion"
'                    End If
'                End Using
'            ElseIf e.CommandName = "estado" Then
'                Dim partes() As String = e.CommandArgument.ToString().Split("|"c)
'                Using db = DbConnectionFactory.CrearConexion()
'                    db.Execute("EXEC sp_Aplicaciones_est @Id, @Estado",
'                               New With {.Id = CInt(partes(0)), .Estado = partes(1)})
'                End Using
'                LimpiarModalApp()
'                RecargarAplicaciones()
'            End If
'        Catch ex As Exception
'            lblMensajeApp.Text = "Error en el mantenimiento de aplicaciones. (" & ex.Message & ")"
'        End Try
'        MostrarModal("modalAplicacion")
'    End Sub

'#End Region

'    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
'        pnlMensaje.Visible = lblMensaje.Text <> Nothing
'    End Sub

'End Class
