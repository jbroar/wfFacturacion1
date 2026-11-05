Imports Dapper

' Catalogo IgTiposEstados. Es un catalogo de codigos (el Id lo asigna el usuario al crear y luego no cambia):
' no tiene estado propio ni se elimina porque lo referencian todas las tablas del modulo.
Partial Public Class ig_TiposEstados
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) Then Response.Redirect("~/Main.aspx")
        If Not Page.IsPostBack Then refrescar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptTipos.DataSource = db.Query(Of dtoIgTipoSimple)("EXEC spIgTiposEstados_List").ToList()
                rptTipos.DataBind()
            End Using
            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            btnCrear.Enabled = True
            btnEditar.Visible = False
            btnGuardar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub rptTipos_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptTipos.ItemCommand
        If e.CommandName <> "select" Then Return
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgTipoSimple)("EXEC spIgTiposEstados_Edit @Id",
                              New With {.Id = CInt(ClsFunciones.ValidarNumero(e.CommandArgument))})
                If dat Is Nothing Then
                    lblMensaje.Text = "El estado no existe."
                    Return
                End If
                hfNuevo.Value = "0"
                tbId.Text = dat.Id.ToString()
                tbDescripcion.Text = dat.Descripcion
            End Using
            tbId.Enabled = False
            tbDescripcion.Enabled = False
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnEditar.Visible = True
            btnGuardar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub mLimpiarCampos()
        hfNuevo.Value = "0"
        tbId.Text = Nothing
        tbDescripcion.Text = Nothing
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Dim id As Integer
        If Not Integer.TryParse(tbId.Text, id) Then
            lblMensaje.Text = "El codigo debe ser un numero entero."
            Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Integer)("EXEC spIgTiposEstados_Mant @Id, @Descripcion, @EsNuevo",
                    New With {.Id = id, .Descripcion = tbDescripcion.Text, .EsNuevo = (hfNuevo.Value = "1")})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        mLimpiarCampos()
        hfNuevo.Value = "1"
        tbId.Enabled = True
        tbDescripcion.Enabled = True
        divListado.Visible = False
        divFormulario.Visible = True
        btnCrear.Enabled = False
        btnEditar.Visible = False
        btnGuardar.Visible = True
    End Sub

    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click
        pnlMensaje.Visible = False
        btnCrear.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        tbId.Enabled = False          ' el codigo no cambia
        tbDescripcion.Enabled = True
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
