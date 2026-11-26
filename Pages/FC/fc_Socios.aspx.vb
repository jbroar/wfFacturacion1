Imports Dapper

Partial Public Class fc_Socios
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_Socios.aspx"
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
                Dim Pad = db.Query(Of DtoSocioList)("EXEC sp_Socios_list @IdCompania",
                                   New With {.IdCompania = pCompania}).ToList()
                rptSocios.DataSource = Pad
                rptSocios.DataBind()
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

    Function mSelecciona(ByVal ppSocio As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoSociosEdit)("EXEC sp_Socios_edit @IdCompania, @IdSocio",
                                                 New With {.IdCompania = pCompania, .IdSocio = ppSocio})
                If dat IsNot Nothing Then
                    tbIdSocio.Text = dat.IdSocio
                    tbCedula.Text = ClsFunciones.EditarCedula(dat.Cedula)
                    tbNombre.Text = dat.Nombre
                    tbDireccion.Text = dat.Direccion
                    tbTelefono.Text = dat.Telefono
                    tbCelular.Text = dat.Celular
                    tbCorreo1.Text = dat.Correo1
                    tbCorreo2.Text = dat.Correo2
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

    Protected Sub rptSociosRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptSocios.ItemCommand
        If e.CommandName = "select" Then
            Dim pSocio As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
            mSelecciona(pSocio)
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnListar.Enabled = True
        End If
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Socios_est @IdCompania, @IdSocio, @Estado",
                       New With {.IdCompania = pCompania, .IdSocio = tbIdSocio.Text, .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Socios_est @IdCompania, @IdSocio, @Estado",
                       New With {.IdCompania = pCompania, .IdSocio = tbIdSocio.Text, .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()
        tbIdSocio.Text = Nothing : tbIdSocio.ForeColor = Drawing.Color.Black
        tbCedula.Text = Nothing : tbCedula.ForeColor = Drawing.Color.Black
        tbNombre.Text = Nothing : tbNombre.ForeColor = Drawing.Color.Black
        tbDireccion.Text = Nothing : tbDireccion.ForeColor = Drawing.Color.Black
        tbTelefono.Text = Nothing : tbTelefono.ForeColor = Drawing.Color.Black
        tbCelular.Text = Nothing : tbCelular.ForeColor = Drawing.Color.Black
        tbCorreo1.Text = Nothing : tbCorreo1.ForeColor = Drawing.Color.Black
        tbCorreo2.Text = Nothing : tbCorreo2.ForeColor = Drawing.Color.Black
    End Sub

    Sub Disponibles()
        tbIdSocio.Enabled = True : tbIdSocio.ForeColor = Drawing.Color.Blue
        tbCedula.Enabled = True : tbCedula.ForeColor = Drawing.Color.Blue
        tbNombre.Enabled = True : tbNombre.ForeColor = Drawing.Color.Blue
        tbDireccion.Enabled = True : tbDireccion.ForeColor = Drawing.Color.Blue
        tbTelefono.Enabled = True : tbTelefono.ForeColor = Drawing.Color.Blue
        tbCelular.Enabled = True : tbCelular.ForeColor = Drawing.Color.Blue
        tbCorreo1.Enabled = True : tbCorreo1.ForeColor = Drawing.Color.Blue
        tbCorreo2.Enabled = True : tbCorreo2.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbIdSocio.Enabled = False : tbIdSocio.ForeColor = Drawing.Color.Red
        tbCedula.Enabled = False : tbCedula.ForeColor = Drawing.Color.Red
        tbNombre.Enabled = False : tbNombre.ForeColor = Drawing.Color.Red
        tbDireccion.Enabled = False : tbDireccion.ForeColor = Drawing.Color.Red
        tbTelefono.Enabled = False : tbTelefono.ForeColor = Drawing.Color.Red
        tbCelular.Enabled = False : tbCelular.ForeColor = Drawing.Color.Red
        tbCorreo1.Enabled = False : tbCorreo1.ForeColor = Drawing.Color.Red
        tbCorreo2.Enabled = False : tbCorreo2.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            refrescar()
            crearRegistro()
        Else
            tbIdSocio.Focus()
            Return
        End If
    End Sub

    Function Mantenimiento() As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Socios_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdSocio, @Cedula, @Nombre, @Direccion, @Telefono, @Celular, @Correo1, @Correo2, @Estado",
                    New With {.Usuario = Class_Seccion.Usuario,
                              .Programa = pPrograma,
                              .FechaUdt = Today.Date,
                              .IdCompania = pCompania,
                              .IdSocio = tbIdSocio.Text,
                              .Cedula = ClsFunciones.LimpiarDocumento(tbCedula.Text),
                              .Nombre = tbNombre.Text,
                              .Direccion = tbDireccion.Text,
                              .Telefono = tbTelefono.Text,
                              .Celular = tbCelular.Text,
                              .Correo1 = tbCorreo1.Text,
                              .Correo2 = tbCorreo2.Text,
                              .Estado = "A"})
                If iRes <> 0 Then
                    lblMensaje.Text = "Actualizacion no realizada"
                    Return False
                End If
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
        btnEditar.Visible = False
        btnGuardar.Visible = True
        Disponibles()
    End Sub

    Sub crearRegistro()
        Disponibles()
        divListado.Visible = False
        divFormulario.Visible = True

        Using db = DbConnectionFactory.CrearConexion()
            Dim pRec As Integer = db.ExecuteScalar(Of Integer)(
                "DECLARE @r INT; EXEC @r = spMax_ID @IdCompania, @Tabla, @Fecha; SELECT ISNULL(@r, 0)",
                New With {.IdCompania = pCompania, .Tabla = "socios", .Fecha = Date.Today})
            tbIdSocio.Text = pRec + 1
        End Using

        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True
        btnCrear.Enabled = False
        btnEditar.Visible = False
        btnGuardar.Visible = True
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
