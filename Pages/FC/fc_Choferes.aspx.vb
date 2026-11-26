Imports Dapper
Imports System.Globalization
Imports System.Text.RegularExpressions

Partial Public Class fc_Choferes
    Inherits System.Web.UI.Page

    ' Valores propuestos para un chofer nuevo (dbo.Codigos 60 y 61)
    Private Const SangrePorDefecto As Integer = 1       ' A+
    Private Const LicenciaPorDefecto As Integer = 6     ' Licencia profesional de choferes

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

    ' La lista muestra un grupo a la vez: activos o inactivos
    Private Sub refrescar()
        mLimpiarCampos()
        divListado.Visible = True
        divFormulario.Visible = False
        btnCrear.Enabled = True
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = False
        btnActivar.Visible = False
        btnInactivar.Visible = False

        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptChoferes.DataSource = db.Query(Of dtoChoferesList)("EXEC sp_Choferes_list @IdCompania",
                                                  New With {.IdCompania = pCompania}).
                                            Where(Function(c) If(c.Estado, "").Trim() = ddlFiltro.SelectedValue).
                                            OrderBy(Function(c) c.Apodo).
                                            ToList()
                rptChoferes.DataBind()
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub mSelecciona(ByVal pIdChofer As Integer)
        Try
            Dim dat As dtoChoferesEdit
            Using db = DbConnectionFactory.CrearConexion()
                dat = db.QueryFirstOrDefault(Of dtoChoferesEdit)("EXEC sp_Choferes_edit @IdCompania, @IdChofer",
                                             New With {.IdCompania = pCompania, .IdChofer = pIdChofer})
            End Using

            If dat Is Nothing Then
                refrescar()
                lblMensaje.Text = "El chofer indicado no existe."
                Return
            End If

            Dim activo As Boolean = (If(dat.Estado, "").Trim() = "A")

            mLimpiarCampos()
            tbIdChofer.Text = pIdChofer.ToString()
            tbApodo.Text = dat.Apodo
            tbCedula.Text = ClsFunciones.EditarCedula(dat.Cedula)
            tbNombre.Text = dat.Nombre
            uc_Sangres.SelectedValue = dat.IdSangre
            tbFecNacimiento.Text = FechaTexto(dat.FecNacimiento)
            uc_LicenciaConducir.SelectedValue = dat.IdCategoria
            tbLicencia_FE.Text = FechaTexto(dat.Licencia_FE)
            tbLicencia_FV.Text = FechaTexto(dat.Licencia_FV)
            tbLicencia_PE.Text = FechaTexto(dat.Licencia_PE)
            tbLicencia_RE.Text = dat.Licencia_RE
            tbSalud.Text = dat.Salud
            tbDireccion.Text = dat.Direccion
            tbTelefono.Text = dat.Telefono
            tbCelular.Text = dat.Celular
            tbCorreo.Text = dat.Correo
            lblEstado.Text = dat.DescEstado
            lblEstado.ForeColor = If(activo, Drawing.Color.Blue, Drawing.Color.Red)

            ' Un chofer inactivo solo se puede activar
            btnActivar.Visible = Not activo
            btnInactivar.Visible = activo
            btnGuardar.Visible = activo
            btnEditar.Visible = False
            Bloquear(Not activo)

            divListado.Visible = False
            divFormulario.Visible = True
        Catch ex As Exception
            lblMensaje.Text = "El chofer no puede ser presentado. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub rptchoferesRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptChoferes.ItemCommand
        If e.CommandName = "select" Then
            mSelecciona(ClsFunciones.ValidarNumero(e.CommandArgument))
        End If
    End Sub

    Private Sub ddlFiltro_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlFiltro.SelectedIndexChanged
        refrescar()
    End Sub

    Private Sub CambiarEstado(ByVal pEstado As String)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_Choferes_est @IdCompania, @IdChofer, @Estado",
                           New With {.IdCompania = pCompania, .IdChofer = CInt(tbIdChofer.Text), .Estado = pEstado})
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al cambiar el estado. (" & ex.Message & ")"
            Return
        End Try

        refrescar()
        lblMensaje.Text = If(pEstado = "A", "Chofer activado.", "Chofer inactivado.")
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        CambiarEstado("A")
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        CambiarEstado("I")
    End Sub

    ' Las fechas se presentan dd/MM/yyyy. 31/12/2999 significa "sin dato" y se muestra vacia.
    Protected Function FechaTexto(ByVal pFecha As Date?) As String
        If Not pFecha.HasValue OrElse pFecha.Value.Year >= 2999 Then Return ""
        Return pFecha.Value.ToString("dd/MM/yyyy", CultureInfo.InvariantCulture)
    End Function

    ' Vacia = sin fecha. Devuelve False si el texto no es una fecha valida.
    Private Function LeerFecha(ByVal pTexto As String, ByRef pFecha As Date?) As Boolean
        pFecha = Nothing
        If String.IsNullOrWhiteSpace(pTexto) Then Return True

        Dim d As Date
        If Not Date.TryParseExact(pTexto.Trim(), New String() {"dd/MM/yyyy", "d/M/yyyy"},
                                  CultureInfo.InvariantCulture, DateTimeStyles.None, d) Then Return False
        If d.Year < 1900 Then Return False

        pFecha = d
        Return True
    End Function

    ' Reglas de captura. sp_Choferes_Mant vuelve a validar en la base de datos.
    Private Function Mantenimiento() As Boolean
        Dim nacimiento, emision, vence, fechaPE As Date?
        Dim cedula As String = ClsFunciones.LimpiarDocumento(tbCedula.Text)
        Dim mensaje As String = Nothing

        If tbApodo.Text.Trim() = "" Then
            mensaje = "Debe indicar el apodo del chofer."
        ElseIf tbNombre.Text.Trim() = "" Then
            mensaje = "Debe indicar el nombre del chofer."
        ElseIf uc_Sangres.SelectedValue = 0 Then
            mensaje = "Debe seleccionar el tipo de sangre."
        ElseIf uc_LicenciaConducir.SelectedValue = 0 Then
            mensaje = "Debe seleccionar el tipo de licencia."
        ElseIf cedula <> "" AndAlso Not Regex.IsMatch(cedula, "^[0-9]{11}$") Then
            mensaje = "La cedula debe tener 11 digitos."
        ElseIf Not LeerFecha(tbFecNacimiento.Text, nacimiento) Then
            mensaje = "La fecha de nacimiento no es valida (dd/mm/aaaa)."
        ElseIf nacimiento.HasValue AndAlso nacimiento.Value > Date.Today Then
            mensaje = "La fecha de nacimiento no puede ser futura."
        ElseIf Not LeerFecha(tbLicencia_FE.Text, emision) Then
            mensaje = "La fecha de emision no es valida (dd/mm/aaaa)."
        ElseIf Not LeerFecha(tbLicencia_FV.Text, vence) Then
            mensaje = "La fecha de vencimiento no es valida (dd/mm/aaaa)."
        ElseIf Not LeerFecha(tbLicencia_PE.Text, fechaPE) Then
            mensaje = "La fecha PE no es valida (dd/mm/aaaa)."
        ElseIf emision.HasValue AndAlso vence.HasValue AndAlso vence.Value < emision.Value Then
            mensaje = "El vencimiento de la licencia no puede ser anterior a la emision."
        End If

        If mensaje IsNot Nothing Then
            lblMensaje.Text = mensaje
            Return False
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute(
                    "EXEC sp_Choferes_Mant @IdChofer, @Apodo, @IdCompania, @Cedula, @Nombre, @IdSangre, @FecNacimiento, @IdCategoria, @Licencia_FE, @Licencia_FV, @Licencia_PE, @Licencia_RE, @Salud, @Direccion, @Telefono, @Celular, @Correo, @Estado",
                    New With {.IdChofer = CInt(tbIdChofer.Text),
                              .Apodo = tbApodo.Text.Trim(),
                              .IdCompania = pCompania,
                              .Cedula = cedula,
                              .Nombre = tbNombre.Text.Trim(),
                              .IdSangre = uc_Sangres.SelectedValue,
                              .FecNacimiento = nacimiento,
                              .IdCategoria = uc_LicenciaConducir.SelectedValue,
                              .Licencia_FE = emision,
                              .Licencia_FV = vence,
                              .Licencia_PE = fechaPE,
                              .Licencia_RE = tbLicencia_RE.Text.Trim(),
                              .Salud = tbSalud.Text.Trim(),
                              .Direccion = tbDireccion.Text.Trim(),
                              .Telefono = tbTelefono.Text.Trim(),
                              .Celular = tbCelular.Text.Trim(),
                              .Correo = tbCorreo.Text.Trim(),
                              .Estado = "A"})
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al guardar el chofer. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Dim esNuevo As Boolean = (tbIdChofer.Text = "0")
        If Not Mantenimiento() Then Return

        ' Un chofer nuevo queda activo
        If esNuevo Then ddlFiltro.SelectedValue = "A"
        refrescar()
        lblMensaje.Text = If(esNuevo, "Chofer registrado.", "Chofer actualizado.")
    End Sub

    Private Sub mLimpiarCampos()
        For Each tb In Campos()
            tb.Text = Nothing
        Next
        tbIdChofer.Text = Nothing
        uc_Sangres.SelectedValue = 0
        uc_LicenciaConducir.SelectedValue = 0
    End Sub

    ' Campos que el usuario puede modificar (el IdChofer lo asigna la base de datos)
    Private Function Campos() As TextBox()
        Return New TextBox() {tbApodo, tbCedula, tbNombre, tbFecNacimiento, tbLicencia_FE, tbLicencia_FV,
                              tbLicencia_PE, tbLicencia_RE, tbSalud, tbDireccion, tbTelefono, tbCelular, tbCorreo}
    End Function

    Private Sub Bloquear(ByVal pBloquear As Boolean)
        Dim color As Drawing.Color = If(pBloquear, Drawing.Color.Red, Drawing.Color.Blue)
        For Each tb In Campos()
            tb.Enabled = Not pBloquear
            tb.ForeColor = color
        Next
        tbIdChofer.ForeColor = color
        uc_Sangres.Habilitado = Not pBloquear
        uc_LicenciaConducir.Habilitado = Not pBloquear
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        crearRegistro()
    End Sub

    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click
        btnEditar.Visible = False
        btnGuardar.Visible = True
        Bloquear(False)
    End Sub

    Private Sub crearRegistro()
        mLimpiarCampos()
        Bloquear(False)
        divListado.Visible = False
        divFormulario.Visible = True
        tbIdChofer.Text = "0"
        uc_Sangres.SelectedValue = SangrePorDefecto
        uc_LicenciaConducir.SelectedValue = LicenciaPorDefecto
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True
        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        btnActivar.Visible = False
        btnInactivar.Visible = False
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
