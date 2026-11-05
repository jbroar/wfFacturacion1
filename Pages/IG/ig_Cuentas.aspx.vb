Imports Dapper

' Mantenimiento de cuentas bancarias (IgCuentas). Las reglas de negocio las valida
' spIgCuentas_Mant / spIgCuentas_Est con THROW; aqui solo se muestra el mensaje.
' El balance no se edita: se calcula con los movimientos (Fase 2); al crear parte del saldo inicial.
Partial Public Class ig_Cuentas
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then
            CargarBancos()
            Try
                IgCombos.TiposCuentas(ddlTipoCuenta, Nothing)
            Catch ex As Exception
                lblMensaje.Text = "No se pudieron cargar los tipos de cuenta. (" & ex.Message & ")"
            End Try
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

    Private Sub CargarBancos()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim bancos = db.Query(Of dtoIgBanco)("EXEC spIgBancos_List").ToList()
                ddlBanco.Items.Clear()
                ddlBanco.Items.Add(New ListItem("-- Seleccione --", "0"))
                For Each b In bancos
                    ddlBanco.Items.Add(New ListItem(b.Nombre & If(b.Estado.Trim() = "A", "", " (inactivo)"), b.IdBanco.ToString()))
                Next
            End Using
        Catch ex As Exception
            lblMensaje.Text = "No se pudo cargar la lista de bancos. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptig_Cuentas.DataSource = db.Query(Of dtoIgCuentasList)("EXEC spIgCuentas_List @IdCompania",
                                               New With {.IdCompania = pCompania}).ToList()
                rptig_Cuentas.DataBind()
            End Using
            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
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

    Function mSelecciona(ByVal pCuenta As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgCuentasEdit)("EXEC spIgCuentas_Edit @IdCompania, @IdCuenta",
                                                 New With {.IdCompania = pCompania, .IdCuenta = pCuenta})
                If dat Is Nothing Then
                    lblMensaje.Text = "La cuenta no existe."
                    Return False
                End If
                tbCuenta.Text = dat.IdCuenta.ToString()
                tbDescripcion.Text = dat.DescCuenta
                ddlBanco.SelectedValue = dat.idbanco.ToString()
                tbNumCuenta.Text = dat.NumCuenta
                IgCombos.TiposCuentas(ddlTipoCuenta, Nothing, dat.IdTipoCuenta)
                ddlTipoCuenta.SelectedValue = dat.IdTipoCuenta.ToString()
                ddlMoneda.SelectedValue = dat.Moneda
                tbSaldoInicial.Text = dat.SaldoInicial.ToString("N2")
                tbBalance.Text = dat.balance.ToString("N2")
                ' La cuenta contable podria estar inactiva y no figurar en el combo
                Dim idCC As String = If(dat.IdCuentaContable, 0).ToString()
                ddlCuentaContable.SelectedValue = If(ddlCuentaContable.Items.FindByValue(idCC) Is Nothing, "0", idCC)
                lblEstado.Text = dat.DescEstado
                If dat.Estado.Trim() <> "A" Then
                    lblEstado.ForeColor = Drawing.Color.Red
                    btnActivar.Visible = True
                    btnInactivar.Visible = False
                Else
                    lblEstado.ForeColor = Drawing.Color.Blue
                    btnActivar.Visible = False
                    btnInactivar.Visible = True
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptig_Cuentas_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptig_Cuentas.ItemCommand
        If e.CommandName = "select" Then
            If mSelecciona(CInt(ClsFunciones.ValidarNumero(e.CommandArgument))) Then
                NoDisponibles()
                divListado.Visible = False
                divFormulario.Visible = True
                btnCrear.Enabled = True
                btnEditar.Visible = True
                btnGuardar.Visible = False
            End If
        End If
    End Sub

    ' nuevo: 1 = activa, 2 = inactiva (IgTiposEstados)
    Private Sub CambiarEstado(ByVal nuevo As Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgCuentas_Est @IdCuenta, @Estado",
                           New With {.IdCuenta = CInt(ClsFunciones.ValidarNumero(tbCuenta.Text)), .Estado = nuevo})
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
        tbCuenta.Text = Nothing
        tbDescripcion.Text = Nothing
        ddlBanco.SelectedIndex = 0
        tbNumCuenta.Text = Nothing
        ddlTipoCuenta.SelectedIndex = 0
        ddlMoneda.SelectedIndex = 0
        tbSaldoInicial.Text = Nothing
        tbBalance.Text = Nothing
        ddlCuentaContable.SelectedIndex = 0
    End Sub

    Sub Disponibles(ByVal esNueva As Boolean)
        tbDescripcion.Enabled = True
        ddlBanco.Enabled = True
        tbNumCuenta.Enabled = True
        ddlTipoCuenta.Enabled = True
        ddlMoneda.Enabled = True
        ddlCuentaContable.Enabled = True
        ' El saldo inicial solo se define al crear la cuenta
        tbSaldoInicial.Enabled = esNueva
    End Sub

    Sub NoDisponibles()
        tbDescripcion.Enabled = False
        ddlBanco.Enabled = False
        tbNumCuenta.Enabled = False
        ddlTipoCuenta.Enabled = False
        ddlMoneda.Enabled = False
        ddlCuentaContable.Enabled = False
        tbSaldoInicial.Enabled = False
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            refrescar()
        Else
            tbDescripcion.Focus()
        End If
    End Sub

    Function Mantenimiento() As Boolean
        Dim idCuenta As Integer = CInt(ClsFunciones.ValidarNumero(tbCuenta.Text))
        Dim saldo As Decimal = 0
        If idCuenta = 0 AndAlso tbSaldoInicial.Text.Trim() <> "" AndAlso Not Decimal.TryParse(tbSaldoInicial.Text, saldo) Then
            lblMensaje.Text = "El saldo inicial no es un numero valido."
            Return False
        End If
        If saldo < 0 Then
            lblMensaje.Text = "El saldo inicial no puede ser negativo."
            Return False
        End If
        If CInt(ddlBanco.SelectedValue) = 0 Then
            lblMensaje.Text = "Seleccione el banco."
            Return False
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Integer)(
                    "EXEC spIgCuentas_Mant @IdCuenta, @IdCompania, @NumCuenta, @DescCuenta, @IdBanco, @IdTipoCuenta, @Moneda, @SaldoInicial, @IdCuentaContable",
                    New With {.IdCuenta = idCuenta, .IdCompania = pCompania,
                              .NumCuenta = tbNumCuenta.Text, .DescCuenta = tbDescripcion.Text,
                              .IdBanco = CInt(ddlBanco.SelectedValue),
                              .IdTipoCuenta = CInt(ddlTipoCuenta.SelectedValue), .Moneda = ddlMoneda.SelectedValue,
                              .SaldoInicial = saldo, .IdCuentaContable = CInt(ddlCuentaContable.SelectedValue)})
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        mLimpiarCampos()
        Disponibles(True)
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
        Disponibles(False)
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
