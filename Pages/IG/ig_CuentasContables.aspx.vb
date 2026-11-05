Imports Dapper

' Catalogo contable (IgCuentasContables). Las reglas (codigo unico, tipo no editable con comprobantes,
' no inactivar si esta enlazada a banco/caja activos) las valida spIgCuentasContables_* con THROW.
Partial Public Class ig_CuentasContables
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then refrescar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptCuentas.DataSource = db.Query(Of dtoIgCuentaContable)("EXEC spIgCuentasContables_List @IdCompania",
                                            New With {.IdCompania = pCompania}).ToList()
                rptCuentas.DataBind()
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

    Function mSelecciona(ByVal pId As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgCuentaContable)("EXEC spIgCuentasContables_Edit @IdCompania, @IdCuentaContable",
                                                 New With {.IdCompania = pCompania, .IdCuentaContable = pId})
                If dat Is Nothing Then
                    lblMensaje.Text = "La cuenta contable no existe."
                    Return False
                End If
                tbId.Text = dat.IdCuentaContable.ToString()
                tbCodigo.Text = dat.Codigo
                tbNombre.Text = dat.Nombre
                ddlTipo.SelectedValue = dat.TipoCuenta
                chkAcepta.Checked = dat.AceptaMovimiento
                lblEstado.Text = dat.DescEstado
                Dim activa As Boolean = dat.Estado.Trim() = "A"
                lblEstado.ForeColor = If(activa, Drawing.Color.Blue, Drawing.Color.Red)
                btnActivar.Visible = Not activa
                btnInactivar.Visible = activa
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptCuentas_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptCuentas.ItemCommand
        If e.CommandName = "select" AndAlso mSelecciona(CInt(ClsFunciones.ValidarNumero(e.CommandArgument))) Then
            CambiarCampos(False)
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnEditar.Visible = True
            btnGuardar.Visible = False
        End If
    End Sub

    Private Sub CambiarEstado(ByVal nuevo As String)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgCuentasContables_Est @IdCompania, @IdCuentaContable, @Estado",
                           New With {.IdCompania = pCompania, .IdCuentaContable = CInt(ClsFunciones.ValidarNumero(tbId.Text)), .Estado = nuevo})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        CambiarEstado("A")
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        CambiarEstado("I")
    End Sub

    Private Sub mLimpiarCampos()
        tbId.Text = Nothing
        tbCodigo.Text = Nothing
        tbNombre.Text = Nothing
        ddlTipo.SelectedIndex = 0
        chkAcepta.Checked = True
    End Sub

    Private Sub CambiarCampos(ByVal habilitado As Boolean)
        tbCodigo.Enabled = habilitado
        tbNombre.Enabled = habilitado
        ddlTipo.Enabled = habilitado
        chkAcepta.Enabled = habilitado
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Integer)("EXEC spIgCuentasContables_Mant @IdCuentaContable, @IdCompania, @Codigo, @Nombre, @TipoCuenta, @AceptaMovimiento",
                    New With {.IdCuentaContable = CInt(ClsFunciones.ValidarNumero(tbId.Text)), .IdCompania = pCompania,
                              .Codigo = tbCodigo.Text, .Nombre = tbNombre.Text, .TipoCuenta = ddlTipo.SelectedValue,
                              .AceptaMovimiento = chkAcepta.Checked})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            tbCodigo.Focus()
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        mLimpiarCampos()
        CambiarCampos(True)
        divListado.Visible = False
        divFormulario.Visible = True
        lblEstado.Text = "(NUEVA)"
        lblEstado.ForeColor = Drawing.Color.Blue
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
