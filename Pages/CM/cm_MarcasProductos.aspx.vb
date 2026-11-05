Imports Dapper

Partial Public Class cm_MarcasProductos
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "cm_MarcasProductos.aspx"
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
                Dim lista = db.Query(Of dtoMarcasProductosList)(
                    "EXEC sp_MarcasProductos_list @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()
                rptMarcasProductos.DataSource = lista
                rptMarcasProductos.DataBind()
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
                Dim dat = db.QueryFirstOrDefault(Of dtoMarcasProductosEdit)(
                    "EXEC sp_MarcasProductos_edit @IdCompania, @IdMarca",
                    New With {.IdCompania = pCompania, .IdMarca = pId})
                If dat IsNot Nothing Then
                    tbIdMarca.Text = dat.IdMarca
                    tbDescripcion.Text = dat.Descripcion
                    lblEstado.Text = dat.DescEstado

                    If dat.Estado = "I" Then
                        lblEstado.ForeColor = Drawing.Color.Red
                        btnActivar.Visible = True
                        btnInactivar.Visible = False
                    Else
                        lblEstado.ForeColor = Drawing.Color.Blue
                        btnActivar.Visible = False
                        btnInactivar.Visible = True
                    End If
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptMarcasProductos_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptMarcasProductos.ItemCommand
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
            db.Execute("EXEC sp_MarcasProductos_est @IdCompania, @IdMarca, @Estado",
                       New With {.IdCompania = pCompania, .IdMarca = tbIdMarca.Text, .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_MarcasProductos_est @IdCompania, @IdMarca, @Estado",
                       New With {.IdCompania = pCompania, .IdMarca = tbIdMarca.Text, .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()
        tbIdMarca.Text = Nothing
        tbDescripcion.Text = Nothing
    End Sub

    Sub Disponibles()
        tbDescripcion.Enabled = True : tbDescripcion.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbDescripcion.Enabled = False : tbDescripcion.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            refrescar()
            crearRegistro()
            tbDescripcion.Focus()
        End If
    End Sub

    Function Mantenimiento() As Boolean
        If tbDescripcion.Text.Trim = String.Empty Then
            lblMensaje.Text = "Debe ingresar la descripcion."
            Return False
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim existe As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_MarcasProductos_exist @IdCompania, @IdMarca",
                    New With {.IdCompania = pCompania, .IdMarca = tbIdMarca.Text})

                Dim iRes As Integer
                If existe = 0 Then
                    iRes = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_MarcasProductos_insert @IdCompania, @Descripcion, @Estado",
                        New With {.IdCompania = pCompania, .Descripcion = tbDescripcion.Text.Trim, .Estado = "A"})
                Else
                    iRes = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_MarcasProductos_update @IdCompania, @IdMarca, @Descripcion, @Estado",
                        New With {.IdCompania = pCompania, .IdMarca = tbIdMarca.Text,
                                  .Descripcion = tbDescripcion.Text.Trim, .Estado = "A"})
                End If

                If iRes <> 0 Then
                    lblMensaje.Text = "Actualizacion no realizada."
                    Return False
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al guardar registro. (" & ex.Message & ")"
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
        tbIdMarca.Text = "0"
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True
        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        btnActivar.Visible = False
        btnInactivar.Visible = False
        tbDescripcion.Text = Nothing
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
