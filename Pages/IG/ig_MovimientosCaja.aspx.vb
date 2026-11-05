Imports Dapper

' Movimientos de caja manuales (entradas / salidas de efectivo). Las salidas por deposito en efectivo
' nacen en el programa de Depositos. Un movimiento no se edita: se anula y la BD recalcula el balance.
' Reglas (efectivo suficiente, contrapartida contable) en spIgMovimientosCaja_* con THROW.
Partial Public Class ig_MovimientosCaja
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
            Try
                IgCombos.Cajas(ddlFiltroCaja, pCompania, "Todas", False)
                IgCombos.Cajas(ddlCaja, pCompania, "-- Seleccione --", False)
                IgCombos.CuentasContables(ddlContra, pCompania, "-- Ninguna --")
            Catch ex As Exception
                lblMensaje.Text = "No se pudieron cargar los combos. (" & ex.Message & ")"
            End Try
            refrescar()
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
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
                Dim idCaja As Integer = CInt(ddlFiltroCaja.SelectedValue)
                rptMovimientos.DataSource = db.Query(Of dtoIgMovCajaList)("EXEC spIgMovimientosCaja_List @IdCompania, @Desde, @Hasta, @IdCaja",
                    New With {.IdCompania = pCompania, .Desde = desde, .Hasta = hasta, .IdCaja = idCaja}).ToList()
                rptMovimientos.DataBind()

                lblBalance.Text = Nothing
                If idCaja > 0 Then
                    Dim caja = db.QueryFirstOrDefault(Of dtoIgCaja)("EXEC spIgCajas_Edit @IdCompania, @IdCaja",
                                    New With {.IdCompania = pCompania, .IdCaja = idCaja})
                    If caja IsNot Nothing Then lblBalance.Text = "Balance actual de la caja: " & caja.Balance.ToString("N2") & " " & caja.Moneda
                End If
            End Using
            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            btnCrear.Enabled = True
            btnGuardar.Visible = False
            btnAnular.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        refrescar()
    End Sub

    Function mSelecciona(ByVal pId As Long) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgMovCajaEdit)("EXEC spIgMovimientosCaja_Edit @IdCompania, @IdMovimientoCaja",
                                                 New With {.IdCompania = pCompania, .IdMovimientoCaja = pId})
                If dat Is Nothing Then
                    lblMensaje.Text = "El movimiento no existe."
                    Return False
                End If
                tbId.Text = dat.IdMovimientoCaja.ToString()
                ddlCaja.SelectedValue = dat.IdCaja.ToString()
                ddlTipo.SelectedValue = dat.TipoMovimiento
                tbFecha.Text = dat.FechaMovimiento
                tbMonto.Text = dat.Monto.ToString("0.00")
                tbConcepto.Text = dat.Concepto
                Dim idCC As String = If(dat.IdCuentaContableContra, 0).ToString()
                ddlContra.SelectedValue = If(ddlContra.Items.FindByValue(idCC) Is Nothing, "0", idCC)
                tbObservacion.Text = dat.Observacion
                lblEstado.Text = dat.DescEstado
                lblEstado.ForeColor = If(dat.Estado.Trim() = "A", Drawing.Color.Blue, Drawing.Color.Red)
                Dim esDeposito As Boolean = Not String.IsNullOrEmpty(dat.OrigenTabla)
                btnAnular.Visible = dat.Estado.Trim() = "A" AndAlso Not esDeposito
                If dat.Estado.Trim() = "A" AndAlso esDeposito Then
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
        If e.CommandName = "select" AndAlso mSelecciona(CLng(ClsFunciones.ValidarNumero(e.CommandArgument))) Then
            CambiarCampos(False)
            tbObservacion.Enabled = btnAnular.Visible
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnGuardar.Visible = False
        End If
    End Sub

    Protected Sub btnAnular_Click(sender As Object, e As EventArgs) Handles btnAnular.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgMovimientosCaja_Anular @IdCompania, @IdMovimientoCaja, @Observacion",
                           New With {.IdCompania = pCompania, .IdMovimientoCaja = CLng(ClsFunciones.ValidarNumero(tbId.Text)),
                                     .Observacion = tbObservacion.Text})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub mLimpiarCampos()
        tbId.Text = Nothing
        ddlCaja.SelectedIndex = 0
        ddlTipo.SelectedIndex = 0
        tbFecha.Text = Nothing
        tbMonto.Text = Nothing
        tbConcepto.Text = Nothing
        ddlContra.SelectedIndex = 0
        tbObservacion.Text = Nothing
    End Sub

    Private Sub CambiarCampos(ByVal habilitado As Boolean)
        ddlCaja.Enabled = habilitado
        ddlTipo.Enabled = habilitado
        tbFecha.Enabled = habilitado
        tbMonto.Enabled = habilitado
        tbConcepto.Enabled = habilitado
        ddlContra.Enabled = habilitado
        tbObservacion.Enabled = habilitado
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Dim fecha As Date
        If Not Date.TryParse(tbFecha.Text, fecha) Then
            lblMensaje.Text = "Indique una fecha valida."
            Return
        End If
        Dim monto As Decimal
        If Not Decimal.TryParse(tbMonto.Text, monto) Then
            lblMensaje.Text = "El monto no es un numero valido."
            Return
        End If
        If CInt(ddlCaja.SelectedValue) = 0 Then
            lblMensaje.Text = "Seleccione la caja."
            Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Long)(
                    "EXEC spIgMovimientosCaja_Mant @IdCompania, @IdCaja, @FechaMovimiento, @TipoMovimiento, @Monto, @Concepto, @IdCuentaContableContra, @IdUsuario",
                    New With {.IdCompania = pCompania, .IdCaja = CInt(ddlCaja.SelectedValue), .FechaMovimiento = fecha,
                              .TipoMovimiento = ddlTipo.SelectedValue, .Monto = monto, .Concepto = tbConcepto.Text,
                              .IdCuentaContableContra = CInt(ddlContra.SelectedValue), .IdUsuario = Class_Seccion.IdUsuario})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            tbMonto.Focus()
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        mLimpiarCampos()
        CambiarCampos(True)
        tbObservacion.Enabled = False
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
