Imports Dapper

Partial Public Class cm_VentaProductos
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "cm_VentaProductos.aspx"
    Dim pCompania As Integer

    <Serializable()>
    Public Class VentaDetalle
        Public Property IdProducto As Integer
        Public Property Codigo As String
        Public Property Descripcion As String
        Public Property Cantidad As Decimal
        Public Property PrecioUnit As Decimal
        Public Property PorcITBIS As Decimal
        Public Property MontoITBIS As Decimal
        Public Property Subtotal As Decimal
        Public Property StockActual As Decimal
    End Class

    ' Columna "Opc." del detalle (está dentro del Repeater, no es un campo de la página)
    Protected Property MostrarOpc As Boolean
        Get
            Return ViewState("MostrarOpc") IsNot Nothing AndAlso CBool(ViewState("MostrarOpc"))
        End Get
        Set(value As Boolean)
            ViewState("MostrarOpc") = value
        End Set
    End Property

    Private Property ListaDetalle As List(Of VentaDetalle)
        Get
            If ViewState("ListaVentaDetalle") Is Nothing Then
                ViewState("ListaVentaDetalle") = New List(Of VentaDetalle)
            End If
            Return CType(ViewState("ListaVentaDetalle"), List(Of VentaDetalle))
        End Get
        Set(value As List(Of VentaDetalle))
            ViewState("ListaVentaDetalle") = value
        End Set
    End Property

    ' ============================================================
    ' CICLO DE VIDA
    ' ============================================================
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            CargarProductos()
            refrescar()
        End If

        lblMensaje.Text = Nothing
    End Sub

    Private Sub CargarProductos()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoProductosSelect)(
                    "EXEC sp_Productos_select @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()
                drpProductos.Items.Clear()
                drpProductos.Items.Add(New Web.UI.WebControls.ListItem("-- Seleccione producto --", "0"))
                For Each p In lista
                    drpProductos.Items.Add(New Web.UI.WebControls.ListItem(p.Descripcion, p.IdProducto.ToString))
                Next
            End Using
        Catch ex As Exception
        End Try
    End Sub

    ' ============================================================
    ' LISTADO
    ' ============================================================
    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoVentasProductosList)(
                    "EXEC sp_VentasProductos_list @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()
                rptVentas.DataSource = lista
                rptVentas.DataBind()
            End Using

            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            pnlMensaje.Visible = False
            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnGuardar.Visible = False
            btnConfirmar.Visible = False
            btnAnular.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Error al cargar lista. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub rptVentas_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptVentas.ItemCommand
        Dim pIdVenta As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)

        Select Case e.CommandName
            Case "editar"
                mSelecciona(pIdVenta)
                divListado.Visible = False
                divFormulario.Visible = True

            Case "confirmar"
                EjecutarConfirmar(pIdVenta)

            Case "anular"
                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_VentasProductos_anular @IdCompania, @IdVenta, @pUsuario",
                               New With {.IdCompania = pCompania, .IdVenta = pIdVenta,
                                         .pUsuario = Class_Seccion.Usuario})
                End Using
                lblMensaje.Text = "Venta anulada."
                refrescar()
        End Select
    End Sub

    ' ============================================================
    ' FORMULARIO - Seleccionar
    ' ============================================================
    Function mSelecciona(ByVal pIdVenta As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoVentasProductosEdit)(
                    "EXEC sp_VentasProductos_edit @IdCompania, @IdVenta",
                    New With {.IdCompania = pCompania, .IdVenta = pIdVenta})

                If dat IsNot Nothing Then
                    tbIdVenta.Text = dat.IdVenta
                    tbNumVenta.Text = dat.NumVenta
                    tbCliente.Text = dat.Cliente
                    tbFecVenta.Text = If(dat.FecVenta <> "", CDate(dat.FecVenta).ToString("yyyy-MM-dd"), "")
                    tbObservacion.Text = dat.Observacion
                    lblEstado.Text = dat.Estado

                    Select Case dat.Estado
                        Case "PENDIENTE"
                            lblEstado.ForeColor = Drawing.Color.DarkOrange
                            btnGuardar.Visible = True
                            btnConfirmar.Visible = True
                            btnAnular.Visible = True
                            divAgregar.Visible = True
                            MostrarOpc = True
                        Case "CONFIRMADA"
                            lblEstado.ForeColor = Drawing.Color.Green
                            btnGuardar.Visible = False
                            btnConfirmar.Visible = False
                            btnAnular.Visible = False
                            divAgregar.Visible = False
                            MostrarOpc = False
                        Case Else ' ANULADA
                            lblEstado.ForeColor = Drawing.Color.Red
                            btnGuardar.Visible = False
                            btnConfirmar.Visible = False
                            btnAnular.Visible = False
                            divAgregar.Visible = False
                            MostrarOpc = False
                    End Select

                    Dim datd = db.Query(Of dtoVentasProductosDetList)(
                        "EXEC sp_VentasProductosDet_list @IdVenta",
                        New With {.IdVenta = pIdVenta}).ToList()

                    ListaDetalle = New List(Of VentaDetalle)
                    For Each r In datd
                        Dim item As New VentaDetalle
                        item.IdProducto = r.IdProducto
                        item.Codigo = r.Codigo
                        item.Descripcion = r.Descripcion
                        item.Cantidad = r.Cantidad
                        item.PrecioUnit = r.PrecioUnit
                        item.PorcITBIS = r.PorcITBIS
                        item.MontoITBIS = r.MontoITBIS
                        item.Subtotal = r.Subtotal
                        item.StockActual = r.StockActual
                        ListaDetalle.Add(item)
                    Next
                End If
            End Using

            ActualizarDetalle()
            btnCrear.Enabled = True
            btnListar.Enabled = True
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    ' ============================================================
    ' DETALLE
    ' ============================================================
    Private Sub drpProductos_SelectedIndexChanged(sender As Object, e As EventArgs) Handles drpProductos.SelectedIndexChanged
        lblStockDisp.Text = ""
        If drpProductos.SelectedValue = "0" Then Return
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim prod = db.QueryFirstOrDefault(Of dtoProductosEdit)(
                    "EXEC sp_Productos_edit @IdCompania, @IdProducto",
                    New With {.IdCompania = pCompania, .IdProducto = drpProductos.SelectedValue})
                If prod IsNot Nothing Then
                    tbAddPrecio.Text = prod.PrecioVenta.ToString("N2")
                    tbAddITBIS.Text = prod.ITBIS.ToString("N2")
                    lblStockDisp.Text = prod.StockActual.ToString("N2")
                    lblStockDisp.ForeColor = If(prod.StockActual <= 0, Drawing.Color.Red, Drawing.Color.DarkGreen)
                    CalcularFilaAgregar()
                End If
            End Using
        Catch ex As Exception
        End Try
        tbAddCantidad.Focus()
    End Sub

    Private Sub tbAddCantidad_TextChanged(sender As Object, e As EventArgs) Handles tbAddCantidad.TextChanged, tbAddPrecio.TextChanged, tbAddITBIS.TextChanged
        CalcularFilaAgregar()
    End Sub

    Private Sub CalcularFilaAgregar()
        Dim cant As Decimal = 0
        Dim precio As Decimal = 0
        Dim itbis As Decimal = 0
        Decimal.TryParse(tbAddCantidad.Text.Replace(",", ""), cant)
        Decimal.TryParse(tbAddPrecio.Text.Replace(",", ""), precio)
        Decimal.TryParse(tbAddITBIS.Text.Replace(",", ""), itbis)
        Dim sub1 As Decimal = cant * precio
        Dim montoITBIS As Decimal = Math.Round(sub1 * itbis / 100, 2)
        tbAddSubtotal.Text = (sub1 + montoITBIS).ToString("N2")
    End Sub

    Protected Sub btnAdd_Click(sender As Object, e As EventArgs) Handles btnAdd.Click
        If drpProductos.SelectedValue = "0" Then
            lblMensaje.Text = "Debe seleccionar un producto."
            Return
        End If

        Dim cant As Decimal = 0
        Dim precio As Decimal = 0
        Dim itbis As Decimal = 0
        If Not Decimal.TryParse(tbAddCantidad.Text.Replace(",", ""), cant) OrElse cant <= 0 Then
            lblMensaje.Text = "Cantidad inválida."
            Return
        End If
        If Not Decimal.TryParse(tbAddPrecio.Text.Replace(",", ""), precio) OrElse precio <= 0 Then
            lblMensaje.Text = "Precio inválido."
            Return
        End If
        Decimal.TryParse(tbAddITBIS.Text.Replace(",", ""), itbis)

        ' Verificar stock disponible
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim prod = db.QueryFirstOrDefault(Of dtoProductosEdit)(
                    "EXEC sp_Productos_edit @IdCompania, @IdProducto",
                    New With {.IdCompania = pCompania, .IdProducto = drpProductos.SelectedValue})
                If prod IsNot Nothing AndAlso prod.StockActual < cant Then
                    Dim cantEnLista As Decimal = 0
                    Dim enLista = ListaDetalle.FirstOrDefault(Function(x) x.IdProducto = CInt(drpProductos.SelectedValue))
                    If enLista IsNot Nothing Then cantEnLista = enLista.Cantidad
                    If prod.StockActual < (cant + cantEnLista) Then
                        lblMensaje.Text = "Stock insuficiente. Disponible: " & prod.StockActual.ToString("N2")
                        Return
                    End If
                End If
            End Using
        Catch ex As Exception
        End Try

        Dim sub1 As Decimal = Math.Round(cant * precio, 2)
        Dim montoITBIS As Decimal = Math.Round(sub1 * itbis / 100, 2)

        Dim pId As Integer = CInt(drpProductos.SelectedValue)
        Dim existe = ListaDetalle.FirstOrDefault(Function(x) x.IdProducto = pId)

        If existe Is Nothing Then
            Dim item As New VentaDetalle
            item.IdProducto = pId
            item.Codigo = drpProductos.SelectedItem.Text.Split("-"c)(0).Trim
            item.Descripcion = drpProductos.SelectedItem.Text
            item.Cantidad = cant
            item.PrecioUnit = precio
            item.PorcITBIS = itbis
            item.MontoITBIS = montoITBIS
            item.Subtotal = sub1 + montoITBIS
            ListaDetalle.Add(item)
        Else
            existe.Cantidad += cant
            existe.Subtotal = Math.Round(existe.Cantidad * existe.PrecioUnit, 2)
            existe.MontoITBIS = Math.Round(existe.Subtotal * existe.PorcITBIS / 100, 2)
            existe.Subtotal += existe.MontoITBIS
        End If

        ActualizarDetalle()
        drpProductos.SelectedIndex = 0
        tbAddCantidad.Text = "1"
        tbAddPrecio.Text = "0.00"
        tbAddITBIS.Text = Class_Seccion.PorcITBIS.ToString("0.00")
        tbAddSubtotal.Text = "0.00"
        lblStockDisp.Text = ""
    End Sub

    Protected Sub rptDetalle_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptDetalle.ItemCommand
        If e.CommandName = "eliminar" Then
            Dim pId As Integer = CInt(e.CommandArgument)
            Dim item = ListaDetalle.FirstOrDefault(Function(x) x.IdProducto = pId)
            If item IsNot Nothing Then ListaDetalle.Remove(item)
            ActualizarDetalle()
        End If
    End Sub

    Private Sub ActualizarDetalle()
        rptDetalle.DataSource = ListaDetalle
        rptDetalle.DataBind()
        CalcularTotales()
    End Sub

    Private Sub CalcularTotales()
        Dim subTotal As Decimal = 0
        Dim totalITBIS As Decimal = 0
        If ListaDetalle.Count > 0 Then
            subTotal = ListaDetalle.Sum(Function(x) x.Subtotal - x.MontoITBIS)
            totalITBIS = ListaDetalle.Sum(Function(x) x.MontoITBIS)
        End If
        tbSubTotal.Text = subTotal.ToString("N2")
        tbTotalITBIS.Text = totalITBIS.ToString("N2")
        tbTotal.Text = (subTotal + totalITBIS).ToString("N2")
    End Sub

    ' ============================================================
    ' GUARDAR
    ' ============================================================
    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            lblMensaje.Text = "Venta guardada."
            pnlMensaje.CssClass = "alert alert-success"
            mSelecciona(CInt(tbIdVenta.Text))
            divListado.Visible = False
            divFormulario.Visible = True
        End If
    End Sub

    Function Mantenimiento() As Boolean
        If tbCliente.Text.Trim = "" Then
            lblMensaje.Text = "Debe indicar el nombre del cliente."
            pnlMensaje.CssClass = "alert alert-warning"
            Return False
        End If

        Dim fecVenta As Date
        If Not Date.TryParseExact(tbFecVenta.Text, "dd/MM/yyyy",
                System.Globalization.CultureInfo.InvariantCulture,
                System.Globalization.DateTimeStyles.None, fecVenta) Then
            lblMensaje.Text = "Fecha de venta inválida (use dd/MM/yyyy)."
            pnlMensaje.CssClass = "alert alert-warning"
            Return False
        End If

        If ListaDetalle.Count = 0 Then
            lblMensaje.Text = "Debe agregar al menos un producto."
            pnlMensaje.CssClass = "alert alert-warning"
            Return False
        End If

        Dim dSubTotal As Decimal = 0
        Dim dITBIS As Decimal = 0
        Decimal.TryParse(tbSubTotal.Text.Replace(",", ""), dSubTotal)
        Decimal.TryParse(tbTotalITBIS.Text.Replace(",", ""), dITBIS)
        Dim dTotal As Decimal = dSubTotal + dITBIS

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim pIdVenta As Integer = CInt(tbIdVenta.Text)
                Dim existe As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_VentasProductos_exist @IdCompania, @IdVenta",
                    New With {.IdCompania = pCompania, .IdVenta = pIdVenta})

                If existe = 0 Then
                    pIdVenta = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_VentasProductos_insert @pPrograma, @pUsuario, @IdCompania, @Cliente, @FecVenta, @Observacion, @SubTotal, @TotalITBIS, @Total",
                        New With {.pPrograma = pPrograma, .pUsuario = Class_Seccion.Usuario,
                                  .IdCompania = pCompania,
                                  .Cliente = tbCliente.Text.Trim,
                                  .FecVenta = fecVenta,
                                  .Observacion = tbObservacion.Text.Trim,
                                  .SubTotal = dSubTotal,
                                  .TotalITBIS = dITBIS,
                                  .Total = dTotal})
                    tbIdVenta.Text = pIdVenta
                Else
                    db.Execute(
                        "EXEC sp_VentasProductos_update @pPrograma, @pUsuario, @IdCompania, @IdVenta, @Cliente, @FecVenta, @Observacion, @SubTotal, @TotalITBIS, @Total",
                        New With {.pPrograma = pPrograma, .pUsuario = Class_Seccion.Usuario,
                                  .IdCompania = pCompania,
                                  .IdVenta = pIdVenta,
                                  .Cliente = tbCliente.Text.Trim,
                                  .FecVenta = fecVenta,
                                  .Observacion = tbObservacion.Text.Trim,
                                  .SubTotal = dSubTotal,
                                  .TotalITBIS = dITBIS,
                                  .Total = dTotal})
                End If

                db.Execute("EXEC sp_VentasProductosDet_delete @IdVenta",
                           New With {.IdVenta = pIdVenta})

                For Each item In ListaDetalle
                    db.Execute(
                        "EXEC sp_VentasProductosDet_insert @IdVenta, @IdProducto, @Cantidad, @PrecioUnit, @PorcITBIS, @MontoITBIS, @Subtotal",
                        New With {.IdVenta = pIdVenta,
                                  .IdProducto = item.IdProducto,
                                  .Cantidad = item.Cantidad,
                                  .PrecioUnit = item.PrecioUnit,
                                  .PorcITBIS = item.PorcITBIS,
                                  .MontoITBIS = item.MontoITBIS,
                                  .Subtotal = item.Subtotal})
                Next
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al guardar. (" & ex.Message & ")"
            pnlMensaje.CssClass = "alert alert-danger"
            Return False
        End Try
        Return True
    End Function

    ' ============================================================
    ' CONFIRMAR
    ' ============================================================
    Protected Sub btnConfirmar_Click(sender As Object, e As EventArgs) Handles btnConfirmar.Click
        If Not Mantenimiento() Then Return
        EjecutarConfirmar(CInt(tbIdVenta.Text))
    End Sub

    Private Sub EjecutarConfirmar(pIdVenta As Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim result = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_VentasProductos_confirmar @IdCompania, @IdVenta, @pUsuario",
                    New With {.IdCompania = pCompania, .IdVenta = pIdVenta,
                              .pUsuario = Class_Seccion.Usuario})
                Select Case result
                    Case 0
                        lblMensaje.Text = "Venta confirmada. Inventario actualizado."
                        refrescar()
                    Case -1
                        lblMensaje.Text = "La venta no está en estado PENDIENTE."
                        pnlMensaje.Visible = True
                        pnlMensaje.CssClass = "alert alert-warning"
                    Case -2
                        lblMensaje.Text = "Stock insuficiente en uno o más productos. Revise las cantidades."
                        pnlMensaje.Visible = True
                        pnlMensaje.CssClass = "alert alert-danger"
                End Select
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al confirmar. (" & ex.Message & ")"
            pnlMensaje.Visible = True
            pnlMensaje.CssClass = "alert alert-danger"
        End Try
    End Sub

    ' ============================================================
    ' ANULAR
    ' ============================================================
    Protected Sub btnAnular_Click(sender As Object, e As EventArgs) Handles btnAnular.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_VentasProductos_anular @IdCompania, @IdVenta, @pUsuario",
                           New With {.IdCompania = pCompania, .IdVenta = tbIdVenta.Text,
                                     .pUsuario = Class_Seccion.Usuario})
            End Using
            lblMensaje.Text = "Venta anulada."
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = "Error al anular. (" & ex.Message & ")"
            pnlMensaje.Visible = True
        End Try
    End Sub

    ' ============================================================
    ' NAVEGACION
    ' ============================================================
    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        crearRegistro()
    End Sub

    Sub crearRegistro()
        ListaDetalle = New List(Of VentaDetalle)
        ActualizarDetalle()
        mLimpiarCampos()

        divListado.Visible = False
        divFormulario.Visible = True
        divAgregar.Visible = True
        MostrarOpc = True

        tbIdVenta.Text = "0"
        tbFecVenta.Text = Format(Today.Date, "yyyy-MM-dd")
        lblEstado.Text = "(NUEVA)"
        lblEstado.ForeColor = Drawing.Color.DarkOrange
        lblEstado.Font.Bold = True

        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnGuardar.Visible = True
        btnConfirmar.Visible = True
        btnAnular.Visible = False
    End Sub

    Private Sub mLimpiarCampos()
        tbIdVenta.Text = "0"
        tbNumVenta.Text = ""
        tbCliente.Text = ""
        tbFecVenta.Text = ""
        tbObservacion.Text = ""
        tbSubTotal.Text = "0.00"
        tbTotalITBIS.Text = "0.00"
        tbTotal.Text = "0.00"
        tbAddCantidad.Text = "1"
        tbAddPrecio.Text = "0.00"
        tbAddITBIS.Text = Class_Seccion.PorcITBIS.ToString("0.00")
        tbAddSubtotal.Text = "0.00"
        lblStockDisp.Text = ""
        divAgregar.Visible = False
        MostrarOpc = False
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
        If pnlMensaje.Visible AndAlso String.IsNullOrEmpty(pnlMensaje.CssClass) Then
            pnlMensaje.CssClass = "alert alert-warning"
        End If
    End Sub

End Class
