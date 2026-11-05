Imports Dapper

' Movimientos bancarios (IgMovimientosBancarios): retiros, cheques, notas de credito/debito
' y transferencias entre cuentas. Los depositos nacen en el programa de Depositos.
' Un movimiento no se edita: se anula y el balance de la cuenta se recalcula en la BD.
' Las reglas (fondos suficientes, cheque unico, misma moneda...) las valida spIgMovimientos_* con THROW.
Partial Public Class ig_Movimientos
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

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
                IgCombos.CuentasContables(ddlContra, pCompania, "-- Ninguna --")
            Catch ex As Exception
                lblMensaje.Text = "No se pudo cargar el catalogo contable. (" & ex.Message & ")"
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
                ddlCuentaDestino.Items.Clear()
                ddlCuentaDestino.Items.Add(New ListItem("-- Seleccione --", "0"))
                For Each c In cuentas
                    Dim texto As String = c.NombreBanco & " - " & c.DescCuenta & " (" & c.NumCuenta & ") " & c.Moneda &
                                          If(c.Estado.Trim() = "A", "", " [inactiva]")
                    ddlFiltroCuenta.Items.Add(New ListItem(texto, c.IdCuenta.ToString()))
                    ddlCuenta.Items.Add(New ListItem(texto, c.IdCuenta.ToString()))
                    ddlCuentaDestino.Items.Add(New ListItem(texto, c.IdCuenta.ToString()))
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
                Dim idCuenta As Integer = CInt(ddlFiltroCuenta.SelectedValue)
                rptMovimientos.DataSource = db.Query(Of dtoIgMovimientoList)(
                    "EXEC spIgMovimientos_List @IdCompania, @Desde, @Hasta, @IdCuenta, @Tipo",
                    New With {.IdCompania = pCompania, .Desde = desde, .Hasta = hasta,
                              .IdCuenta = idCuenta, .Tipo = ddlFiltroTipo.SelectedValue}).ToList()
                rptMovimientos.DataBind()

                ' Con una cuenta elegida se muestra su balance vigente
                lblBalance.Text = Nothing
                If idCuenta > 0 Then
                    Dim cta = db.QueryFirstOrDefault(Of dtoIgCuentasEdit)("EXEC spIgCuentas_Edit @IdCompania, @IdCuenta",
                                  New With {.IdCompania = pCompania, .IdCuenta = idCuenta})
                    If cta IsNot Nothing Then lblBalance.Text = "Balance actual de la cuenta: " & cta.balance.ToString("N2") & " " & cta.Moneda
                End If
            End Using
            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnGuardar.Visible = False
            btnAnular.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        refrescar()
    End Sub

    Function mSelecciona(ByVal pMovimiento As Long) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgMovimientoEdit)("EXEC spIgMovimientos_Edit @IdCompania, @IdMovimiento",
                                                 New With {.IdCompania = pCompania, .IdMovimiento = pMovimiento})
                If dat Is Nothing Then
                    lblMensaje.Text = "El movimiento no existe."
                    Return False
                End If
                tbIdMovimiento.Text = dat.IdMovimiento.ToString()
                ' Deposito y patas de transferencia son de solo consulta: no estan en la lista de tipos manuales
                If ddlTipo.Items.FindByValue(dat.TipoMovimiento) Is Nothing Then
                    ddlTipo.Items.Add(New ListItem(dat.DescTipo, dat.TipoMovimiento))
                End If
                ddlTipo.SelectedValue = dat.TipoMovimiento
                ddlCuenta.SelectedValue = dat.IdCuenta.ToString()
                ddlCuentaDestino.SelectedValue = If(dat.IdCuentaContraparte, 0).ToString()
                tbFecha.Text = dat.FechaMovimiento
                tbMonto.Text = dat.Monto.ToString("0.00")
                tbReferencia.Text = dat.NumeroReferencia
                tbBeneficiario.Text = dat.Beneficiario
                tbConcepto.Text = dat.Concepto
                tbObservacion.Text = dat.Observacion
                lblEstado.Text = dat.DescEstado & " - " & dat.DescTipo
                lblEstado.ForeColor = If(dat.Estado.Trim() = "A", Drawing.Color.Blue, Drawing.Color.Red)
                ' Se puede anular si esta vigente y no nace de un deposito
                btnAnular.Visible = dat.Estado.Trim() = "A" AndAlso String.IsNullOrEmpty(dat.OrigenTabla)
                If dat.Estado.Trim() = "A" AndAlso Not String.IsNullOrEmpty(dat.OrigenTabla) Then
                    lblMensaje.Text = "Este movimiento nace de un deposito; para revertirlo anule el deposito."
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptMovimientos_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptMovimientos.ItemCommand
        If e.CommandName = "select" Then
            If mSelecciona(CLng(ClsFunciones.ValidarNumero(e.CommandArgument))) Then
                CambiarCampos(False)
                tbObservacion.Enabled = btnAnular.Visible
                divListado.Visible = False
                divFormulario.Visible = True
                btnCrear.Enabled = True
                btnGuardar.Visible = False
            End If
        End If
    End Sub

    Protected Sub btnAnular_Click(sender As Object, e As EventArgs) Handles btnAnular.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgMovimientos_Anular @IdCompania, @IdMovimiento, @Observacion",
                           New With {.IdCompania = pCompania, .IdMovimiento = CLng(ClsFunciones.ValidarNumero(tbIdMovimiento.Text)),
                                     .Observacion = tbObservacion.Text})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub mLimpiarCampos()
        tbIdMovimiento.Text = Nothing
        ' Quita los tipos de solo consulta que mSelecciona pudo agregar
        For i As Integer = ddlTipo.Items.Count - 1 To 0 Step -1
            If {"RETIRO", "CHEQUE", "NOTA_CREDITO", "NOTA_DEBITO", "TRANSFERENCIA"}.Contains(ddlTipo.Items(i).Value) = False Then ddlTipo.Items.RemoveAt(i)
        Next
        ddlTipo.SelectedIndex = 0
        ddlCuenta.SelectedIndex = 0
        ddlCuentaDestino.SelectedIndex = 0
        tbFecha.Text = Nothing
        tbMonto.Text = Nothing
        tbReferencia.Text = Nothing
        tbBeneficiario.Text = Nothing
        tbConcepto.Text = Nothing
        tbObservacion.Text = Nothing
        ddlContra.SelectedIndex = 0
    End Sub

    Private Sub CambiarCampos(ByVal habilitado As Boolean)
        ddlTipo.Enabled = habilitado
        ddlCuenta.Enabled = habilitado
        ddlCuentaDestino.Enabled = habilitado
        tbFecha.Enabled = habilitado
        tbMonto.Enabled = habilitado
        tbReferencia.Enabled = habilitado
        tbBeneficiario.Enabled = habilitado
        tbConcepto.Enabled = habilitado
        tbObservacion.Enabled = habilitado
        ddlContra.Enabled = habilitado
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
                    "EXEC spIgMovimientos_Mant @IdCompania, @IdCuenta, @FechaMovimiento, @TipoMovimiento, @Monto, " &
                    "@NumeroReferencia, @Concepto, @Beneficiario, @IdCuentaDestino, @IdUsuario, @IdCuentaContableContra",
                    New With {.IdCompania = pCompania, .IdCuenta = CInt(ddlCuenta.SelectedValue), .FechaMovimiento = fecha,
                              .TipoMovimiento = ddlTipo.SelectedValue, .Monto = monto,
                              .NumeroReferencia = tbReferencia.Text, .Concepto = tbConcepto.Text,
                              .Beneficiario = tbBeneficiario.Text,
                              .IdCuentaDestino = If(ddlTipo.SelectedValue = "TRANSFERENCIA", CInt(ddlCuentaDestino.SelectedValue), 0),
                              .IdUsuario = Class_Seccion.IdUsuario, .IdCuentaContableContra = CInt(ddlContra.SelectedValue)})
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
        CambiarCampos(True)
        tbObservacion.Enabled = False   ' la observacion solo se usa al anular
        tbFecha.Text = Date.Today.ToString("yyyy-MM-dd")
        divListado.Visible = False
        divFormulario.Visible = True
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        btnCrear.Enabled = False
        btnAnular.Visible = False
        btnGuardar.Visible = True
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
