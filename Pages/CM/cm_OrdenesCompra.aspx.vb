Imports Dapper

Partial Public Class cm_OrdenesCompra
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "cm_OrdenesCompra.aspx"
    Dim pCompania As Integer

    ' ============================================================
    ' Clase serializable para el detalle en ViewState
    ' ============================================================
    <Serializable()>
    Public Class OrdenDetalle
        Public Property IdProducto As Integer
        Public Property Codigo As String
        Public Property Descripcion As String
        Public Property Cantidad As Decimal
        Public Property PrecioUnit As Decimal
        Public Property PorcITBIS As Decimal
        Public Property MontoITBIS As Decimal
        Public Property Subtotal As Decimal
    End Class

    ' Controla la columna "Opc." (th y td de cada fila)
    Protected Property MostrarOpc As Boolean
        Get
            Return ViewState("MostrarOpc") IsNot Nothing AndAlso CBool(ViewState("MostrarOpc"))
        End Get
        Set(value As Boolean)
            ViewState("MostrarOpc") = value
        End Set
    End Property

    Private Property ListaDetalle As List(Of OrdenDetalle)
        Get
            If ViewState("ListaOrdenDetalle") Is Nothing Then
                ViewState("ListaOrdenDetalle") = New List(Of OrdenDetalle)
            End If
            Return CType(ViewState("ListaOrdenDetalle"), List(Of OrdenDetalle))
        End Get
        Set(value As List(Of OrdenDetalle))
            ViewState("ListaOrdenDetalle") = value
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
                Dim lista = db.Query(Of dtoOrdenesCompraList)(
                    "EXEC sp_OrdenesCompra_list @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()
                rptOrdenes.DataSource = lista
                rptOrdenes.DataBind()
            End Using

            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            pnlMensaje.Visible = False
            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnGuardar.Visible = False
            btnAprobar.Visible = False
            btnAnular.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Error al cargar lista. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub rptOrdenes_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptOrdenes.ItemCommand
        Dim pIdOrden As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)

        Select Case e.CommandName
            Case "editar"
                mSelecciona(pIdOrden)
                divListado.Visible = False
                divFormulario.Visible = True

            Case "aprobar"
                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_OrdenesCompra_aprobar @IdCompania, @IdOrden, @pUsuario",
                               New With {.IdCompania = pCompania, .IdOrden = pIdOrden,
                                         .pUsuario = Class_Seccion.Usuario})
                End Using
                lblMensaje.Text = "Orden aprobada correctamente."
                refrescar()

            Case "anular"
                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_OrdenesCompra_anular @IdCompania, @IdOrden, @pUsuario",
                               New With {.IdCompania = pCompania, .IdOrden = pIdOrden,
                                         .pUsuario = Class_Seccion.Usuario})
                End Using
                lblMensaje.Text = "Orden anulada."
                refrescar()
        End Select
    End Sub

    ' ============================================================
    ' FORMULARIO - Seleccionar y cargar
    ' ============================================================
    Function mSelecciona(ByVal pIdOrden As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoOrdenesCompraEdit)(
                    "EXEC sp_OrdenesCompra_edit @IdCompania, @IdOrden",
                    New With {.IdCompania = pCompania, .IdOrden = pIdOrden})

                If dat IsNot Nothing Then
                    tbIdOrden.Text = dat.IdOrden
                    tbNumOrden.Text = dat.NumOrden
                    CallByName(uc_Suplidores, "SelectedValue", CallType.Set, dat.IdSuplidor.ToString)
                    tbFecOrden.Text = If(dat.FecOrden <> "", CDate(dat.FecOrden).ToString("dd/MM/yyyy"), "")
                    tbFecVencimiento.Text = If(dat.FecVencimiento <> "", CDate(dat.FecVencimiento).ToString("dd/MM/yyyy"), "")
                    tbObservacion.Text = dat.Observacion
                    lblEstado.Text = dat.Estado

                    Dim esBorrador As Boolean = dat.Estado = "BORRADOR"

                    Select Case dat.Estado
                        Case "BORRADOR"
                            lblEstado.ForeColor = Drawing.Color.DarkOrange
                            btnGuardar.Visible = True
                            btnAprobar.Visible = True
                            btnAnular.Visible = True
                            divAgregar.Visible = True
                            thOpc.Visible = True
                            MostrarOpc = True
                        Case "APROBADA"
                            lblEstado.ForeColor = Drawing.Color.Green
                            btnGuardar.Visible = False
                            btnAprobar.Visible = False
                            btnAnular.Visible = True
                            divAgregar.Visible = False
                            thOpc.Visible = False
                            MostrarOpc = False
                        Case Else ' ANULADA
                            lblEstado.ForeColor = Drawing.Color.Red
                            btnGuardar.Visible = False
                            btnAprobar.Visible = False
                            btnAnular.Visible = False
                            divAgregar.Visible = False
                            thOpc.Visible = False
                            MostrarOpc = False
                    End Select

                    ' Cargar detalle desde BD al ViewState
                    Dim datd = db.Query(Of dtoOrdenesCompraDetList)(
                        "EXEC sp_OrdenesCompraDet_list @IdOrden",
                        New With {.IdOrden = pIdOrden}).ToList()

                    ListaDetalle = New List(Of OrdenDetalle)
                    For Each r In datd
                        Dim item As New OrdenDetalle
                        item.IdProducto = r.IdProducto
                        item.Codigo = r.Codigo
                        item.Descripcion = r.Descripcion
                        item.Cantidad = r.Cantidad
                        item.PrecioUnit = r.PrecioUnit
                        item.PorcITBIS = r.PorcITBIS
                        item.MontoITBIS = r.MontoITBIS
                        item.Subtotal = r.Subtotal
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
    ' DETALLE - Agregar/Eliminar/Calcular
    ' ============================================================
    Private Sub drpProductos_SelectedIndexChanged(sender As Object, e As EventArgs) Handles drpProductos.SelectedIndexChanged
        If drpProductos.SelectedValue <> "0" Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim prod = db.QueryFirstOrDefault(Of dtoProductosEdit)(
                        "EXEC sp_Productos_edit @IdCompania, @IdProducto",
                        New With {.IdCompania = pCompania, .IdProducto = drpProductos.SelectedValue})
                    If prod IsNot Nothing Then
                        tbAddPrecio.Text = prod.PrecioCompra.ToString("N2")
                        tbAddITBIS.Text = prod.ITBIS.ToString("N2")
                        CalcularFilaAgregar()
                    End If
                End Using
            Catch ex As Exception
            End Try
        End If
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

    Private Sub btnAdd_Click(sender As Object, e As EventArgs) Handles btnAdd.Click
        If drpProductos.SelectedValue = "0" Then
            lblMensaje.Text = "Debe seleccionar un producto."
            Return
        End If

        Dim cant As Decimal = 0
        Dim precio As Decimal = 0
        Dim itbis As Decimal = 0
        If Not Decimal.TryParse(tbAddCantidad.Text.Replace(",", ""), cant) OrElse cant <= 0 Then
            lblMensaje.Text = "Cantidad invalida."
            Return
        End If
        If Not Decimal.TryParse(tbAddPrecio.Text.Replace(",", ""), precio) OrElse precio <= 0 Then
            lblMensaje.Text = "Precio invalido."
            Return
        End If
        Decimal.TryParse(tbAddITBIS.Text.Replace(",", ""), itbis)

        Dim sub1 As Decimal = Math.Round(cant * precio, 2)
        Dim montoITBIS As Decimal = Math.Round(sub1 * itbis / 100, 2)

        Dim pId As Integer = CInt(drpProductos.SelectedValue)
        Dim existe = ListaDetalle.FirstOrDefault(Function(x) x.IdProducto = pId)

        If existe Is Nothing Then
            Dim item As New OrdenDetalle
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
            refrescar()
            crearRegistro()
        End If
    End Sub

    Function Mantenimiento() As Boolean
        If CStr(CallByName(uc_Suplidores, "SelectedValue", CallType.Get)) = "0" Then
            lblMensaje.Text = "Debe seleccionar un suplidor."
            Return False
        End If
        Dim fecOrden As Date
        If Not Date.TryParseExact(tbFecOrden.Text, "dd/MM/yyyy",
                System.Globalization.CultureInfo.InvariantCulture,
                System.Globalization.DateTimeStyles.None, fecOrden) Then
            lblMensaje.Text = "Fecha de orden invalida (use dd/MM/yyyy)."
            Return False
        End If
        If ListaDetalle.Count = 0 Then
            lblMensaje.Text = "Debe agregar al menos un producto."
            Return False
        End If

        Dim fecVenc As Object = DBNull.Value
        If tbFecVencimiento.Text.Trim <> "" Then
            Dim fv As Date
            If Date.TryParseExact(tbFecVencimiento.Text, "dd/MM/yyyy",
                    System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, fv) Then
                fecVenc = fv
            End If
        End If

        Dim dSubTotal As Decimal = 0
        Dim dITBIS As Decimal = 0
        Decimal.TryParse(tbSubTotal.Text.Replace(",", ""), dSubTotal)
        Decimal.TryParse(tbTotalITBIS.Text.Replace(",", ""), dITBIS)
        Dim dTotal As Decimal = dSubTotal + dITBIS

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim pIdOrden As Integer = CInt(tbIdOrden.Text)
                Dim existe As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_OrdenesCompra_exist @IdCompania, @IdOrden",
                    New With {.IdCompania = pCompania, .IdOrden = pIdOrden})

                If existe = 0 Then
                    ' INSERT - retorna el nuevo IdOrden
                    pIdOrden = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_OrdenesCompra_insert @pPrograma, @pUsuario, @IdCompania, @IdSuplidor, @FecOrden, @FecVencimiento, @Observacion, @SubTotal, @TotalITBIS, @Total",
                        New With {.pPrograma = pPrograma, .pUsuario = Class_Seccion.Usuario,
                                  .IdCompania = pCompania,
                                  .IdSuplidor = CStr(CallByName(uc_Suplidores, "SelectedValue", CallType.Get)),
                                  .FecOrden = fecOrden,
                                  .FecVencimiento = fecVenc,
                                  .Observacion = tbObservacion.Text.Trim,
                                  .SubTotal = dSubTotal,
                                  .TotalITBIS = dITBIS,
                                  .Total = dTotal})
                    tbIdOrden.Text = pIdOrden
                Else
                    ' UPDATE
                    db.Execute(
                        "EXEC sp_OrdenesCompra_update @pPrograma, @pUsuario, @IdCompania, @IdOrden, @IdSuplidor, @FecOrden, @FecVencimiento, @Observacion, @SubTotal, @TotalITBIS, @Total",
                        New With {.pPrograma = pPrograma, .pUsuario = Class_Seccion.Usuario,
                                  .IdCompania = pCompania,
                                  .IdOrden = pIdOrden,
                                  .IdSuplidor = CStr(CallByName(uc_Suplidores, "SelectedValue", CallType.Get)),
                                  .FecOrden = fecOrden,
                                  .FecVencimiento = fecVenc,
                                  .Observacion = tbObservacion.Text.Trim,
                                  .SubTotal = dSubTotal,
                                  .TotalITBIS = dITBIS,
                                  .Total = dTotal})
                End If

                ' Reemplazar detalle completo
                db.Execute("EXEC sp_OrdenesCompraDet_delete @IdOrden",
                           New With {.IdOrden = pIdOrden})

                For Each item In ListaDetalle
                    db.Execute(
                        "EXEC sp_OrdenesCompraDet_insert @IdOrden, @IdProducto, @Cantidad, @PrecioUnit, @PorcITBIS, @MontoITBIS, @Subtotal",
                        New With {.IdOrden = pIdOrden,
                                  .IdProducto = item.IdProducto,
                                  .Cantidad = item.Cantidad,
                                  .PrecioUnit = item.PrecioUnit,
                                  .PorcITBIS = item.PorcITBIS,
                                  .MontoITBIS = item.MontoITBIS,
                                  .Subtotal = item.Subtotal})
                Next
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al guardar orden. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    ' ============================================================
    ' APROBAR / ANULAR desde formulario
    ' ============================================================
    Protected Sub btnAprobar_Click(sender As Object, e As EventArgs) Handles btnAprobar.Click
        If tbIdOrden.Text = "0" Then
            If Not Mantenimiento() Then Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_OrdenesCompra_aprobar @IdCompania, @IdOrden, @pUsuario",
                           New With {.IdCompania = pCompania, .IdOrden = tbIdOrden.Text,
                                     .pUsuario = Class_Seccion.Usuario})
            End Using
            lblMensaje.Text = "Orden aprobada correctamente."
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = "Error al aprobar. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnAnular_Click(sender As Object, e As EventArgs) Handles btnAnular.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_OrdenesCompra_anular @IdCompania, @IdOrden, @pUsuario",
                           New With {.IdCompania = pCompania, .IdOrden = tbIdOrden.Text,
                                     .pUsuario = Class_Seccion.Usuario})
            End Using
            lblMensaje.Text = "Orden anulada."
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = "Error al anular. (" & ex.Message & ")"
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
        ListaDetalle = New List(Of OrdenDetalle)
        ActualizarDetalle()
        mLimpiarCampos()

        divListado.Visible = False
        divFormulario.Visible = True
        divAgregar.Visible = True
        thOpc.Visible = True
        MostrarOpc = True

        tbIdOrden.Text = "0"
        tbFecOrden.Text = Format(Today.Date, "dd/MM/yyyy")
        tbFecVencimiento.Text = ""

        lblEstado.Text = "(NUEVA)"
        lblEstado.ForeColor = Drawing.Color.DarkOrange
        lblEstado.Font.Bold = True

        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnGuardar.Visible = True
        btnAprobar.Visible = True
        btnAnular.Visible = False
    End Sub

    Private Sub mLimpiarCampos()
        tbIdOrden.Text = "0"
        tbNumOrden.Text = ""
        tbFecOrden.Text = ""
        tbFecVencimiento.Text = ""
        tbObservacion.Text = ""
        tbSubTotal.Text = "0.00"
        tbTotalITBIS.Text = "0.00"
        tbTotal.Text = "0.00"
        tbAddCantidad.Text = "1"
        tbAddPrecio.Text = "0.00"
        tbAddITBIS.Text = Class_Seccion.PorcITBIS.ToString("0.00")
        tbAddSubtotal.Text = "0.00"
        divAgregar.Visible = False
        thOpc.Visible = False
        MostrarOpc = False
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
