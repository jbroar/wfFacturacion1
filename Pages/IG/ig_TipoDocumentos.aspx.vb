Imports Dapper

' Catalogo igTiposDocumentos. DP (deposito) y CK (cheque) son del sistema: spIgTiposDocumentos_* impide
' cambiarles el codigo o inactivarlos. El resto de reglas (codigo y descripcion unicos) tambien alli.
Partial Public Class ig_TipoDocumentos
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
                rptTipos.DataSource = db.Query(Of dtoIgTipoDocumento)("EXEC spIgTiposDocumentos_List").ToList()
                rptTipos.DataBind()
            End Using
            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            btnCrear.Enabled = True
            btnEditar.Visible = False
            btnGuardar.Visible = False
            btnActivar.Visible = False
            btnInactivar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub rptTipos_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptTipos.ItemCommand
        If e.CommandName <> "select" Then Return
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgTipoDocumento)("EXEC spIgTiposDocumentos_Edit @Id",
                              New With {.Id = CInt(ClsFunciones.ValidarNumero(e.CommandArgument))})
                If dat Is Nothing Then
                    lblMensaje.Text = "El tipo de documento no existe."
                    Return
                End If
                tbId.Text = dat.Id.ToString()
                tbIdTipDoc.Text = dat.IdTipDoc.Trim()
                tbDescripcion.Text = dat.Descripcion
                lblEstado.Text = dat.DescEstado
                Dim activo As Boolean = dat.Estado = 1
                lblEstado.ForeColor = If(activo, Drawing.Color.Blue, Drawing.Color.Red)
                btnActivar.Visible = Not activo
                btnInactivar.Visible = activo
            End Using
            CambiarCampos(False)
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnEditar.Visible = True
            btnGuardar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub CambiarEstado(ByVal nuevo As Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgTiposDocumentos_Est @Id, @Estado",
                           New With {.Id = CInt(ClsFunciones.ValidarNumero(tbId.Text)), .Estado = nuevo})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        CambiarEstado(1)
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        CambiarEstado(2)
    End Sub

    Private Sub mLimpiarCampos()
        tbId.Text = Nothing
        tbIdTipDoc.Text = Nothing
        tbDescripcion.Text = Nothing
    End Sub

    Private Sub CambiarCampos(ByVal habilitado As Boolean)
        tbIdTipDoc.Enabled = habilitado
        tbDescripcion.Enabled = habilitado
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Integer)("EXEC spIgTiposDocumentos_Mant @Id, @IdTipDoc, @Descripcion",
                    New With {.Id = CInt(ClsFunciones.ValidarNumero(tbId.Text)), .IdTipDoc = tbIdTipDoc.Text,
                              .Descripcion = tbDescripcion.Text})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            tbIdTipDoc.Focus()
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        mLimpiarCampos()
        tbId.Text = "0"
        CambiarCampos(True)
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        divListado.Visible = False
        divFormulario.Visible = True
        btnActivar.Visible = False
        btnInactivar.Visible = False
        btnCrear.Enabled = False
        btnEditar.Visible = False
        btnGuardar.Visible = True
    End Sub

    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click
        pnlMensaje.Visible = False
        btnCrear.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        CambiarCampos(True)
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
