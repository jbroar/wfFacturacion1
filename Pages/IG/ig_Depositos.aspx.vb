Imports Dapper

' Mantenimiento de depositos bancarios (IgDepositos).
' Estados: P = Pendiente (editable), C = Confirmado, X = Anulado.
' Las reglas de negocio las valida spIgDepositos_* con THROW; aqui solo se muestra el mensaje.
Partial Public Class ig_Depositos
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Private Property EstadoDeposito As String
        Get
            Return CStr(If(ViewState("EstadoDeposito"), ""))
        End Get
        Set(value As String)
            ViewState("EstadoDeposito") = value
        End Set
    End Property

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then
            tbDesde.Text = New Date(Date.Today.Year, Date.Today.Month, 1).ToString("yyyy-MM-dd")
            tbHasta.Text = Date.Today.ToString("yyyy-MM-dd")
            CargarCuentas()
            Try
                IgCombos.Cajas(ddlCaja, pCompania, "-- Seleccione --", False)
                IgCombos.CuentasContables(ddlContra, pCompania, "-- Ninguna --")
            Catch ex As Exception
                lblMensaje.Text = "No se pudieron cargar las cajas y cuentas contables. (" & ex.Message & ")"
            End Try
            refrescar()
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Sub CargarCuentas()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim cuentas = db.Query(Of dtoIgCuentaCombo)(
                    "SELECT c.IdCuenta, c.DescCuenta, c.NumCuenta, NombreBanco = b.Nombre, c.Moneda, c.Estado " &
                    "FROM IgCuentas c INNER JOIN IgBancos b ON b.IdBanco = c.IdBanco " &
                    "WHERE c.IdCompania = @IdCompania ORDER BY b.Nombre, c.NumCuenta",
                    New With {.IdCompania = pCompania}).ToList()

                ddlFiltroCuenta.Items.Clear()
                ddlFiltroCuenta.Items.Add(New ListItem("Todas", "0"))
                ddlCuenta.Items.Clear()
                ddlCuenta.Items.Add(New ListItem("-- Seleccione --", "0"))
                For Each c In cuentas
                    Dim texto As String = c.NombreBanco & " - " & c.DescCuenta & " (" & c.NumCuenta & ") " & c.Moneda &
                                          If(c.Estado.Trim() = "A", "", " [inactiva]")
                    ddlFiltroCuenta.Items.Add(New ListItem(texto, c.IdCuenta.ToString()))
                    ddlCuenta.Items.Add(New ListItem(texto, c.IdCuenta.ToString()))
                Next
            End Using
        Catch ex As Exception
            lblMensaje.Text = "No se pudo cargar la lista de cuentas. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub refrescar()
        Dim desde, hasta As Date
        If Not Date.TryParse(tbDesde.Text, desde) OrElse Not Date.TryParse(tbHasta.Text, hasta) Then
            lblMensaje.Text = "Indique un rango de fechas valido."
            Return
        End If
        If desde > hasta Then
            lblMensaje.Text = "La fecha 'desde' no puede ser mayor que 'hasta'."
            Return
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptDepositos.DataSource = db.Query(Of dtoIgDepositoList)(
                    "EXEC spIgDepositos_List @IdCompania, @Desde, @Hasta, @IdCuenta, @Estado",
                    New With {.IdCompania = pCompania, .Desde = desde, .Hasta = hasta,
                              .IdCuenta = CInt(ddlFiltroCuenta.SelectedValue), .Estado = ddlFiltroEstado.SelectedValue}).ToList()
                rptDepositos.DataBind()
            End Using
            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            btnCrear.Enabled = True
            btnListar.Enabled = True
            OcultarAcciones()
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub OcultarAcciones()
        btnEditar.Visible = False
        btnGuardar.Visible = False
        btnConfirmar.Visible = False
        btnAnular.Visible = False
    End Sub

    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        refrescar()
    End Sub

    Function mSelecciona(ByVal pDeposito As Long) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgDepositoEdit)("EXEC spIgDepositos_Edit @IdCompania, @IdDeposito",
                                                 New With {.IdCompania = pCompania, .IdDeposito = pDeposito})
                If dat Is Nothing Then
                    lblMensaje.Text = "El deposito no existe."
                    Return False
                End If
                tbIdDeposito.Text = dat.IdDeposito.ToString()
                ddlCuenta.SelectedValue = dat.IdCuenta.ToString()
                tbFecha.Text = dat.FechaDeposito
                tbMonto.Text = dat.Monto.ToString("0.00")
                ddlTipo.SelectedValue = dat.TipoDeposito
                tbReferencia.Text = dat.NumeroReferencia
                tbComprobante.Text = dat.NumeroComprobante
                tbConcepto.Text = dat.Concepto
                tbOrigen.Text = dat.OrigenFondos
                tbBeneficiario.Text = dat.Beneficiario
                tbObservacion.Text = dat.Observacion
                Dim idCaja As String = If(dat.IdCaja, 0).ToString()
                ddlCaja.SelectedValue = If(ddlCaja.Items.FindByValue(idCaja) Is Nothing, "0", idCaja)
                Dim idCC As String = If(dat.IdCuentaContableContra, 0).ToString()
                ddlContra.SelectedValue = If(ddlContra.Items.FindByValue(idCC) Is Nothing, "0", idCC)
                lblEstado.Text = dat.DescEstado
                EstadoDeposito = dat.Estado.Trim()
                lblEstado.ForeColor = If(EstadoDeposito = "X", Drawing.Color.Red, Drawing.Color.Blue)
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptDepositos_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptDepositos.ItemCommand
        If e.CommandName = "select" Then
            If mSelecciona(CLng(ClsFunciones.ValidarNumero(e.CommandArgument))) Then
                NoDisponibles()
                divListado.Visible = False
                divFormulario.Visible = True
                btnCrear.Enabled = True
                OcultarAcciones()
                ' Pendiente: editar/confirmar/anular. Confirmado: solo anular (motivo en Observacion).
                btnEditar.Visible = EstadoDeposito = "P"
                btnConfirmar.Visible = EstadoDeposito = "P"
                btnAnular.Visible = EstadoDeposito = "P" OrElse EstadoDeposito = "C"
                tbObservacion.Enabled = btnAnular.Visible
            End If
        End If
    End Sub

    Protected Sub btnConfirmar_Click(sender As Object, e As EventArgs) Handles btnConfirmar.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgDepositos_Confirmar @IdCompania, @IdDeposito, @IdUsuario",
                           New With {.IdCompania = pCompania, .IdDeposito = CLng(ClsFunciones.ValidarNumero(tbIdDeposito.Text)),
                                     .IdUsuario = Class_Seccion.IdUsuario})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub btnAnular_Click(sender As Object, e As EventArgs) Handles btnAnular.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgDepositos_Anular @IdCompania, @IdDeposito, @Observacion",
                           New With {.IdCompania = pCompania, .IdDeposito = CLng(ClsFunciones.ValidarNumero(tbIdDeposito.Text)),
                                     .Observacion = tbObservacion.Text})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub mLimpiarCampos()
        tbIdDeposito.Text = Nothing
        ddlCuenta.SelectedIndex = 0
        tbFecha.Text = Nothing
        tbMonto.Text = Nothing
        ddlTipo.SelectedIndex = 0
        tbReferencia.Text = Nothing
        tbComprobante.Text = Nothing
        tbConcepto.Text = Nothing
        tbOrigen.Text = Nothing
        tbBeneficiario.Text = Nothing
        tbObservacion.Text = Nothing
        ddlCaja.SelectedIndex = 0
        ddlContra.SelectedIndex = 0
        EstadoDeposito = ""
    End Sub

    Private Sub CambiarCampos(ByVal habilitado As Boolean)
        ddlCuenta.Enabled = habilitado
        tbFecha.Enabled = habilitado
        tbMonto.Enabled = habilitado
        ddlTipo.Enabled = habilitado
        tbReferencia.Enabled = habilitado
        tbComprobante.Enabled = habilitado
        tbConcepto.Enabled = habilitado
        tbOrigen.Enabled = habilitado
        tbBeneficiario.Enabled = habilitado
        tbObservacion.Enabled = habilitado
        ddlCaja.Enabled = habilitado
        ddlContra.Enabled = habilitado
    End Sub

    Sub Disponibles()
        CambiarCampos(True)
    End Sub

    Sub NoDisponibles()
        CambiarCampos(False)
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            refrescar()
        Else
            tbMonto.Focus()
        End If
    End Sub

    Function Mantenimiento() As Boolean
        Dim fecha As Date
        If Not Date.TryParse(tbFecha.Text, fecha) Then
            lblMensaje.Text = "Indique una fecha valida."
            Return False
        End If
        Dim monto As Decimal
        If Not Decimal.TryParse(tbMonto.Text, monto) Then
            lblMensaje.Text = "El monto no es un numero valido."
            Return False
        End If
        If CInt(ddlCuenta.SelectedValue) = 0 Then
            lblMensaje.Text = "Seleccione la cuenta bancaria."
            Return False
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Long)(
                    "EXEC spIgDepositos_Mant @IdDeposito, @IdCompania, @IdCuenta, @FechaDeposito, @Monto, @TipoDeposito, " &
                    "@NumeroReferencia, @NumeroComprobante, @Concepto, @OrigenFondos, @Beneficiario, @Observacion, @IdUsuario, @IdCaja, @IdCuentaContableContra",
                    New With {.IdDeposito = CLng(ClsFunciones.ValidarNumero(tbIdDeposito.Text)), .IdCompania = pCompania,
                              .IdCuenta = CInt(ddlCuenta.SelectedValue), .FechaDeposito = fecha, .Monto = monto,
                              .TipoDeposito = ddlTipo.SelectedValue, .NumeroReferencia = tbReferencia.Text,
                              .NumeroComprobante = tbComprobante.Text, .Concepto = tbConcepto.Text,
                              .OrigenFondos = tbOrigen.Text, .Beneficiario = tbBeneficiario.Text,
                              .Observacion = tbObservacion.Text, .IdUsuario = Class_Seccion.IdUsuario,
                              .IdCaja = CInt(ddlCaja.SelectedValue), .IdCuentaContableContra = CInt(ddlContra.SelectedValue)})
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
        Disponibles()
        tbFecha.Text = Date.Today.ToString("yyyy-MM-dd")
        divListado.Visible = False
        divFormulario.Visible = True
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        btnCrear.Enabled = False
        OcultarAcciones()
        btnGuardar.Visible = True
    End Sub

    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click
        pnlMensaje.Visible = False
        btnCrear.Enabled = True
        OcultarAcciones()
        btnGuardar.Visible = True
        Disponibles()
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
