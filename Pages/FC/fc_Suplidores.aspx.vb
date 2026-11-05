Imports Dapper

Partial Public Class fc_Suplidores
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_Suplidores.aspx"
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
                Dim Pad = db.Query(Of dtoSuplidoresList)("EXEC sp_Suplidores_list").ToList()
                rptSuplidores.DataSource = Pad
                rptSuplidores.DataBind()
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

    Function mSelecciona(ByVal pId As Integer) As Boolean
        Try
            btnEditar.Visible = True
            btnListar.Enabled = True
            NoDisponibles()

            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoSuplidoresEdit)("EXEC sp_Suplidores_edit @Id",
                                                 New With {.Id = pId})
                If dat IsNot Nothing Then
                    ' sp_Suplidores_edit no devuelve Id en el resultado; se usa el parametro recibido
                    tbId.Text = pId.ToString()
                    tbNombreCompania.Text = dat.NombreCompania
                    tbdireccion.Text = dat.direccion
                    tbTelefono.Text = dat.Telefono
                    tbCelular.Text = dat.Celular
                    tbContacto.Text = dat.Contacto
                    tbRNC.Text = dat.RNC
                    tbEstado.Text = dat.Estado
                    lblEstado.Text = dat.DescEstado

                    If dat.Estado = "I" Then
                        lblEstado.ForeColor = Drawing.Color.Red
                        btnActivar.Visible = True
                        btnInactivar.Visible = False
                    ElseIf dat.Estado = "A" Then
                        lblEstado.ForeColor = Drawing.Color.Blue
                        btnActivar.Visible = False
                        btnInactivar.Visible = True
                    Else
                        btnActivar.Visible = False
                        btnInactivar.Visible = False
                        btnEditar.Visible = False
                        btnGuardar.Visible = False
                    End If
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptSuplidoresRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptSuplidores.ItemCommand
        If e.CommandName = "select" Then
            Dim pId As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
            mSelecciona(pId)
            NoDisponibles()
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnEditar.Visible = True
            btnGuardar.Visible = False
        End If
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Suplidores_est @Id, @Estado",
                       New With {.Id = tbId.Text, .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Suplidores_est @Id, @Estado",
                       New With {.Id = tbId.Text, .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()
        tbId.Text = Nothing
        tbNombreCompania.Text = Nothing
        tbdireccion.Text = Nothing
        tbTelefono.Text = Nothing
        tbCelular.Text = Nothing
        tbContacto.Text = Nothing
        tbRNC.Text = Nothing
        tbEstado.Text = Nothing
    End Sub

    Sub Disponibles()
        tbId.Enabled = True : tbId.ForeColor = Drawing.Color.Blue
        tbNombreCompania.Enabled = True : tbNombreCompania.ForeColor = Drawing.Color.Blue
        tbdireccion.Enabled = True : tbdireccion.ForeColor = Drawing.Color.Blue
        tbTelefono.Enabled = True : tbTelefono.ForeColor = Drawing.Color.Blue
        tbCelular.Enabled = True : tbCelular.ForeColor = Drawing.Color.Blue
        tbContacto.Enabled = True : tbContacto.ForeColor = Drawing.Color.Blue
        tbRNC.Enabled = True : tbRNC.ForeColor = Drawing.Color.Blue
        tbEstado.Enabled = True : tbEstado.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbId.Enabled = False : tbId.ForeColor = Drawing.Color.Red
        tbNombreCompania.Enabled = False : tbNombreCompania.ForeColor = Drawing.Color.Red
        tbdireccion.Enabled = False : tbdireccion.ForeColor = Drawing.Color.Red
        tbTelefono.Enabled = False : tbTelefono.ForeColor = Drawing.Color.Red
        tbCelular.Enabled = False : tbCelular.ForeColor = Drawing.Color.Red
        tbContacto.Enabled = False : tbContacto.ForeColor = Drawing.Color.Red
        tbRNC.Enabled = False : tbRNC.ForeColor = Drawing.Color.Red
        tbEstado.Enabled = False : tbEstado.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Mantenimiento()
        refrescar()
        crearRegistro()
        tbId.Focus()
    End Sub

    Function Mantenimiento() As Boolean
        Try
            Dim pId As Integer = If(tbId.Text Is Nothing OrElse tbId.Text.Trim() = "", 0, CInt(tbId.Text))
            Dim pEstado As String = If(pId = 0, "A", tbEstado.Text)

            Using db = DbConnectionFactory.CrearConexion()
                ' sp_Suplidores_mant hace insert o update segun exista el Id; no acepta @IdCompania
                ' (la tabla Suplidores no distingue por compania). sp_Suplidores_exist/insert/update
                ' con @IdCompania y @Suplidor no coinciden con las firmas reales de esos SPs.
                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Suplidores_mant @Id, @nombreCompania, @direccion, @Telefono, @Celular, @Contacto, @RNC, @Estado",
                    New With {.Id = pId,
                              .nombreCompania = tbNombreCompania.Text,
                              .direccion = tbdireccion.Text,
                              .Telefono = tbTelefono.Text,
                              .Celular = tbCelular.Text,
                              .Contacto = tbContacto.Text,
                              .RNC = tbRNC.Text,
                              .Estado = pEstado})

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
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        Disponibles()
    End Sub

    Sub crearRegistro()
        Disponibles()
        divListado.Visible = False
        divFormulario.Visible = True
        tbId.Text = 0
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
