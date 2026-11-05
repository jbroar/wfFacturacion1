Imports Dapper

Partial Public Class fc_Choferes
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_Choferes.aspx"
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

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim Pad = db.Query(Of dtoChoferesList)("EXEC sp_Choferes_list @IdCompania",
                                   New With {.IdCompania = pCompania}).ToList()
                rptChoferes.DataSource = Pad
                rptChoferes.DataBind()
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

    Function mSelecciona(ByVal pIdChofer As Integer) As Boolean
        Try
            NoDisponibles()
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoChoferesEdit)("EXEC sp_Choferes_edit @IdCompania, @IdChofer",
                                                 New With {.IdCompania = pCompania, .IdChofer = pIdChofer})
                If dat IsNot Nothing Then
                    tbIdChofer.Text = pIdChofer
                    tbApodo.Text = dat.Apodo
                    tbCedula.Text = dat.Cedula
                    tbNombre.Text = dat.Nombre
                    uc_Sangres.SelectedValue = dat.IdSangre
                    tbFecNacimiento.Text = If(String.IsNullOrWhiteSpace(dat.FecNacimiento), "", ClsFunciones.ParseFecha(dat.FecNacimiento).ToString("dd/MM/yyyy"))
                    uc_LicenciaConducir.SelectedValue = dat.IdCategoria
                    tbLicencia_FE.Text = dat.Licencia_FE
                    tbLicencia_FV.Text = dat.Licencia_FV
                    tbLicencia_PE.Text = dat.Licencia_PE
                    tbLicencia_RE.Text = dat.Licencia_RE
                    tbSalud.Text = dat.Salud
                    tbDireccion.Text = dat.Direccion
                    tbTelefono.Text = dat.Telefono
                    tbCelular.Text = dat.Celular
                    tbCorreo.Text = dat.Correo
                    lblEstado.Text = dat.DescEstado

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

    Protected Sub rptchoferesRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptChoferes.ItemCommand
        If e.CommandName = "select" Then
            Dim pIdChoferes As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
            mSelecciona(pIdChoferes)
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnListar.Enabled = True

        End If
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Choferes_est @IdCompania, @IdChofer, @Estado",
                       New With {.IdCompania = pCompania, .IdChofer = tbIdChofer.Text, .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Choferes_est @IdCompania, @IdChofer, @Estado",
                       New With {.IdCompania = pCompania, .IdChofer = tbIdChofer.Text, .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()
        tbIdChofer.Text = Nothing : tbIdChofer.ForeColor = Drawing.Color.Black
        tbApodo.Text = Nothing : tbApodo.ForeColor = Drawing.Color.Black
        tbCedula.Text = Nothing : tbCedula.ForeColor = Drawing.Color.Black
        tbNombre.Text = Nothing : tbNombre.ForeColor = Drawing.Color.Black
        tbIdSangre.Text = Nothing
        tbFecNacimiento.Text = Nothing : tbFecNacimiento.ForeColor = Drawing.Color.Black
        tbIdCategoria.Text = Nothing
        tbLicencia_FE.Text = Nothing : tbLicencia_FE.ForeColor = Drawing.Color.Black
        tbLicencia_FV.Text = Nothing : tbLicencia_FV.ForeColor = Drawing.Color.Black
        tbLicencia_PE.Text = Nothing : tbLicencia_PE.ForeColor = Drawing.Color.Black
        tbLicencia_RE.Text = Nothing : tbLicencia_RE.ForeColor = Drawing.Color.Black
        tbSalud.Text = Nothing : tbSalud.ForeColor = Drawing.Color.Black
        tbDireccion.Text = Nothing : tbDireccion.ForeColor = Drawing.Color.Black
        tbTelefono.Text = Nothing : tbTelefono.ForeColor = Drawing.Color.Black
        tbCelular.Text = Nothing : tbCelular.ForeColor = Drawing.Color.Black
        tbCorreo.Text = Nothing : tbCorreo.ForeColor = Drawing.Color.Black
    End Sub

    Sub Disponibles()
        tbIdChofer.Enabled = True : tbIdChofer.ForeColor = Drawing.Color.Blue
        tbApodo.Enabled = True : tbApodo.ForeColor = Drawing.Color.Blue
        tbCedula.Enabled = True : tbCedula.ForeColor = Drawing.Color.Blue
        tbNombre.Enabled = True : tbNombre.ForeColor = Drawing.Color.Blue
        tbFecNacimiento.Enabled = True : tbFecNacimiento.ForeColor = Drawing.Color.Blue
        tbLicencia_FE.Enabled = True : tbLicencia_FE.ForeColor = Drawing.Color.Blue
        tbLicencia_FV.Enabled = True : tbLicencia_FV.ForeColor = Drawing.Color.Blue
        tbLicencia_PE.Enabled = True : tbLicencia_PE.ForeColor = Drawing.Color.Blue
        tbLicencia_RE.Enabled = True : tbLicencia_RE.ForeColor = Drawing.Color.Blue
        tbSalud.Enabled = True : tbSalud.ForeColor = Drawing.Color.Blue
        tbDireccion.Enabled = True : tbDireccion.ForeColor = Drawing.Color.Blue
        tbTelefono.Enabled = True : tbTelefono.ForeColor = Drawing.Color.Blue
        tbCelular.Enabled = True : tbCelular.ForeColor = Drawing.Color.Blue
        tbCorreo.Enabled = True : tbCorreo.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbIdChofer.Enabled = False : tbIdChofer.ForeColor = Drawing.Color.Red
        tbApodo.Enabled = False : tbApodo.ForeColor = Drawing.Color.Red
        tbCedula.Enabled = False : tbCedula.ForeColor = Drawing.Color.Red
        tbNombre.Enabled = False : tbNombre.ForeColor = Drawing.Color.Red
        tbFecNacimiento.Enabled = False : tbFecNacimiento.ForeColor = Drawing.Color.Red
        tbLicencia_FE.Enabled = False : tbLicencia_FE.ForeColor = Drawing.Color.Red
        tbLicencia_FV.Enabled = False : tbLicencia_FV.ForeColor = Drawing.Color.Red
        tbLicencia_PE.Enabled = False : tbLicencia_PE.ForeColor = Drawing.Color.Red
        tbLicencia_RE.Enabled = False : tbLicencia_RE.ForeColor = Drawing.Color.Red
        tbSalud.Enabled = False : tbSalud.ForeColor = Drawing.Color.Red
        tbDireccion.Enabled = False : tbDireccion.ForeColor = Drawing.Color.Red
        tbTelefono.Enabled = False : tbTelefono.ForeColor = Drawing.Color.Red
        tbCelular.Enabled = False : tbCelular.ForeColor = Drawing.Color.Red
        tbCorreo.Enabled = False : tbCorreo.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            refrescar()
            crearRegistro()
        Else
            tbIdChofer.Focus()
            Return
        End If

    End Sub

    ' Las fechas se escriben dd/MM/yyyy; el procedimiento recibe tipo date, asi que se envia como Date (o nulo si esta vacia).
    Private Function FechaODbNull(texto As String) As Date?
        If String.IsNullOrWhiteSpace(texto) Then Return Nothing
        Return CDate(texto)
    End Function
    Function Mantenimiento() As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute(
                    "EXEC sp_Choferes_Mant @IdChofer, @Apodo, @IdCompania, @Cedula, @Nombre, @IdSangre, @FecNacimiento, @IdCategoria, @Licencia_FE, @Licencia_FV, @Licencia_PE, @Licencia_RE, @Salud, @Direccion, @Telefono, @Celular, @Correo, @Estado",
                    New With {.IdChofer = tbIdChofer.Text,
                              .Apodo = tbApodo.Text,
                              .IdCompania = pCompania,
                              .Cedula = tbCedula.Text,
                              .Nombre = tbNombre.Text,
                              .IdSangre = uc_Sangres.SelectedValue,
                              .FecNacimiento = FechaODbNull(tbFecNacimiento.Text),
                              .IdCategoria = uc_LicenciaConducir.SelectedValue,
                              .Licencia_FE = FechaODbNull(tbLicencia_FE.Text),
                              .Licencia_FV = FechaODbNull(tbLicencia_FV.Text),
                              .Licencia_PE = FechaODbNull(tbLicencia_PE.Text),
                              .Licencia_RE = tbLicencia_RE.Text,
                              .Salud = tbSalud.Text,
                              .Direccion = tbDireccion.Text,
                              .Telefono = tbTelefono.Text,
                              .Celular = tbCelular.Text,
                              .Correo = tbCorreo.Text,
                              .Estado = "A"})
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        crearRegistro()
    End Sub

    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click
        pnlMensaje.Visible = False
        btnCrear.Enabled = True
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        Disponibles()
    End Sub

    Sub crearRegistro()
        Disponibles()
        divListado.Visible = False
        divFormulario.Visible = True
        tbIdChofer.Text = 0
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True
        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
