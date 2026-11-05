Imports Dapper

' Catalogo de cajas (IgCajas). El balance no se edita: lo calculan los movimientos de caja.
' Reglas (codigo unico, moneda fija con movimientos, no inactivar con balance) en spIgCajas_* con THROW.
Partial Public Class ig_Cajas
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then
            Try
                IgCombos.CuentasContables(ddlCuentaContable, pCompania, "-- Sin contabilidad --", "ACTIVO")
            Catch ex As Exception
                lblMensaje.Text = "No se pudo cargar el catalogo contable. (" & ex.Message & ")"
            End Try
            refrescar()
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptCajas.DataSource = db.Query(Of dtoIgCaja)("EXEC spIgCajas_List @IdCompania", New With {.IdCompania = pCompania}).ToList()
                rptCajas.DataBind()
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
                Dim dat = db.QueryFirstOrDefault(Of dtoIgCaja)("EXEC spIgCajas_Edit @IdCompania, @IdCaja",
                                                 New With {.IdCompania = pCompania, .IdCaja = pId})
                If dat Is Nothing Then
                    lblMensaje.Text = "La caja no existe."
                    Return False
                End If
                tbId.Text = dat.IdCaja.ToString()
                tbCodigo.Text = dat.Codigo
                tbNombre.Text = dat.Nombre
                tbResponsable.Text = dat.Responsable
                ddlMoneda.SelectedValue = dat.Moneda
                tbSaldoInicial.Text = dat.SaldoInicial.ToString("N2")
                tbBalance.Text = dat.Balance.ToString("N2")
                ' La cuenta contable podria estar inactiva y no figurar en el combo
                Dim idCC As String = If(dat.IdCuentaContable, 0).ToString()
                ddlCuentaContable.SelectedValue = If(ddlCuentaContable.Items.FindByValue(idCC) Is Nothing, "0", idCC)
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

    Protected Sub rptCajas_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptCajas.ItemCommand
        If e.CommandName = "select" AndAlso mSelecciona(CInt(ClsFunciones.ValidarNumero(e.CommandArgument))) Then
            CambiarCampos(False, False)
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
                db.Execute("EXEC spIgCajas_Est @IdCompania, @IdCaja, @Estado",
                           New With {.IdCompania = pCompania, .IdCaja = CInt(ClsFunciones.ValidarNumero(tbId.Text)), .Estado = nuevo})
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
        tbResponsable.Text = Nothing
        ddlMoneda.SelectedIndex = 0
        tbSaldoInicial.Text = Nothing
        tbBalance.Text = Nothing
        ddlCuentaContable.SelectedIndex = 0
    End Sub

    ' El saldo inicial solo se define al crear la caja
    Private Sub CambiarCampos(ByVal habilitado As Boolean, ByVal esNueva As Boolean)
        tbCodigo.Enabled = habilitado
        tbNombre.Enabled = habilitado
        tbResponsable.Enabled = habilitado
        ddlMoneda.Enabled = habilitado
        ddlCuentaContable.Enabled = habilitado
        tbSaldoInicial.Enabled = habilitado AndAlso esNueva
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Dim idCaja As Integer = CInt(ClsFunciones.ValidarNumero(tbId.Text))
        Dim saldo As Decimal = 0
        If idCaja = 0 AndAlso tbSaldoInicial.Text.Trim() <> "" AndAlso Not Decimal.TryParse(tbSaldoInicial.Text, saldo) Then
            lblMensaje.Text = "El saldo inicial no es un numero valido."
            Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Integer)(
                    "EXEC spIgCajas_Mant @IdCaja, @IdCompania, @Codigo, @Nombre, @Responsable, @Moneda, @SaldoInicial, @IdCuentaContable",
                    New With {.IdCaja = idCaja, .IdCompania = pCompania, .Codigo = tbCodigo.Text, .Nombre = tbNombre.Text,
                              .Responsable = tbResponsable.Text, .Moneda = ddlMoneda.SelectedValue, .SaldoInicial = saldo,
                              .IdCuentaContable = CInt(ddlCuentaContable.SelectedValue)})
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
        CambiarCampos(True, True)
        tbSaldoInicial.Text = "0.00"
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
        CambiarCampos(True, False)
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
