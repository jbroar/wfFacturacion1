Imports Dapper

Partial Public Class cm_Recepciones
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "cm_Recepciones.aspx"
    Dim pCompania As Integer

    ' ============================================================
    ' Clase serializable para el detalle en ViewState
    ' ============================================================
    <Serializable()>
    Public Class RecepcionDetalle
        Public Property IdProducto As Integer
        Public Property Codigo As String
        Public Property Descripcion As String
        Public Property CantOrdenada As Decimal
        Public Property CantRecibida As Decimal
        Public Property PrecioUnit As Decimal
        Public Property PorcITBIS As Decimal
        Public Property MontoITBIS As Decimal
        Public Property Subtotal As Decimal
    End Class

    Private Property ListaDetalle As List(Of RecepcionDetalle)
        Get
            If ViewState("ListaRecepcionDetalle") Is Nothing Then
                ViewState("ListaRecepcionDetalle") = New List(Of RecepcionDetalle)
            End If
            Return CType(ViewState("ListaRecepcionDetalle"), List(Of RecepcionDetalle))
        End Get
        Set(value As List(Of RecepcionDetalle))
            ViewState("ListaRecepcionDetalle") = value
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
            CargarOrdenes()
            refrescar()
        End If

        lblMensaje.Text = Nothing
    End Sub

    Private Sub CargarOrdenes()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoOrdenesCompraSelect)(
                    "EXEC sp_OrdenesCompra_listAprobadas @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()
                drpOrden.Items.Clear()
                drpOrden.Items.Add(New Web.UI.WebControls.ListItem("-- Seleccione orden --", "0"))
                For Each o In lista
                    drpOrden.Items.Add(New Web.UI.WebControls.ListItem(o.Descripcion, o.IdOrden.ToString))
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
                Dim lista = db.Query(Of dtoRecepcionesList)(
                    "EXEC sp_Recepciones_list @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()
                rptRecepciones.DataSource = lista
                rptRecepciones.DataBind()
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

    Protected Sub rptRecepciones_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptRecepciones.ItemCommand
        Dim pIdRecepcion As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)

        Select Case e.CommandName
            Case "editar"
                mSelecciona(pIdRecepcion)
                divListado.Visible = False
                divFormulario.Visible = True

            Case "confirmar"
                EjecutarConfirmar(pIdRecepcion)

            Case "anular"
                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_Recepciones_anular @IdCompania, @IdRecepcion, @pUsuario",
                               New With {.IdCompania = pCompania, .IdRecepcion = pIdRecepcion,
                                         .pUsuario = Class_Seccion.Usuario})
                End Using
                lblMensaje.Text = "Recepción anulada."
                refrescar()
        End Select
    End Sub

    ' ============================================================
    ' FORMULARIO - Cargar orden seleccionada
    ' ============================================================
    Private Sub drpOrden_SelectedIndexChanged(sender As Object, e As EventArgs) Handles drpOrden.SelectedIndexChanged
        If drpOrden.SelectedValue = "0" Then
            tbIdOrden.Text = "0"
            tbIdSuplidor.Text = "0"
            lblSuplidor.Text = ""
            ListaDetalle = New List(Of RecepcionDetalle)
            ActualizarDetalle()
            CalcularTotales()
            Return
        End If

        Try
            Dim pIdOrden As Integer = CInt(drpOrden.SelectedValue)
            Using db = DbConnectionFactory.CrearConexion()
                Dim orden = db.QueryFirstOrDefault(Of dtoOrdenesCompraEdit)(
                    "EXEC sp_OrdenesCompra_edit @IdCompania, @IdOrden",
                    New With {.IdCompania = pCompania, .IdOrden = pIdOrden})

                If orden IsNot Nothing Then
                    tbIdOrden.Text = orden.IdOrden.ToString
                    tbIdSuplidor.Text = orden.IdSuplidor.ToString
                    lblSuplidor.Text = orden.Suplidor

                    Dim detOrden = db.Query(Of dtoOrdenesCompraDetList)(
                        "EXEC sp_OrdenesCompraDet_list @IdOrden",
                        New With {.IdOrden = pIdOrden}).ToList()

                    ListaDetalle = New List(Of RecepcionDetalle)
                    For Each r In detOrden
                        Dim item As New RecepcionDetalle
                        item.IdProducto = r.IdProducto
                        item.Codigo = r.Codigo
                        item.Descripcion = r.Descripcion
                        item.CantOrdenada = r.Cantidad
                        item.CantRecibida = r.Cantidad
                        item.PrecioUnit = r.PrecioUnit
                        item.PorcITBIS = r.PorcITBIS
                        item.MontoITBIS = r.MontoITBIS
                        item.Subtotal = r.Subtotal
                        ListaDetalle.Add(item)
                    Next
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al cargar orden. (" & ex.Message & ")"
        End Try

        ActualizarDetalle()
        CalcularTotales()
    End Sub

    ' ============================================================
    ' FORMULARIO - Seleccionar y cargar existente
    ' ============================================================
    Function mSelecciona(ByVal pIdRecepcion As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoRecepcionesEdit)(
                    "EXEC sp_Recepciones_edit @IdCompania, @IdRecepcion",
                    New With {.IdCompania = pCompania, .IdRecepcion = pIdRecepcion})

                If dat IsNot Nothing Then
                    tbIdRecepcion.Text = dat.IdRecepcion
                    tbNumRecepcion.Text = dat.NumRecepcion
                    tbIdOrden.Text = dat.IdOrden.ToString
                    tbIdSuplidor.Text = dat.IdSuplidor.ToString
                    tbNumOrden.Text = dat.NumOrden
                    tbSuplidorNombre.Text = dat.Suplidor
                    tbFecRecepcion.Text = If(dat.FecRecepcion <> "", CDate(dat.FecRecepcion).ToString("dd/MM/yyyy"), "")
                    tbObservacion.Text = dat.Observacion
                    lblEstado.Text = dat.Estado

                    ' Ocultar fila de orden dropdown, mostrar fila de edicion
                    divOrdenRow.Visible = False
                    divSuplidorEdit.Visible = True

                    Dim esPendiente As Boolean = dat.Estado = "PENDIENTE"

                    Select Case dat.Estado
                        Case "PENDIENTE"
                            lblEstado.ForeColor = Drawing.Color.DarkOrange
                            btnGuardar.Visible = True
                            btnConfirmar.Visible = True
                            btnAnular.Visible = True
                        Case "CONFIRMADA"
                            lblEstado.ForeColor = Drawing.Color.Green
                            btnGuardar.Visible = False
                            btnConfirmar.Visible = False
                            btnAnular.Visible = False
                        Case Else ' ANULADA
                            lblEstado.ForeColor = Drawing.Color.Red
                            btnGuardar.Visible = False
                            btnConfirmar.Visible = False
                            btnAnular.Visible = False
                    End Select

                    ' Cargar detalle desde BD al ViewState
                    Dim datd = db.Query(Of dtoRecepcionesDetList)(
                        "EXEC sp_RecepcionesDet_list @IdRecepcion",
                        New With {.IdRecepcion = pIdRecepcion}).ToList()

                    ListaDetalle = New List(Of RecepcionDetalle)
                    For Each r In datd
                        Dim item As New RecepcionDetalle
                        item.IdProducto = r.IdProducto
                        item.Codigo = r.Codigo
                        item.Descripcion = r.Descripcion
                        item.CantOrdenada = r.CantOrdenada
                        item.CantRecibida = r.CantRecibida
                        item.PrecioUnit = r.PrecioUnit
                        item.PorcITBIS = r.PorcITBIS
                        item.MontoITBIS = r.MontoITBIS
                        item.Subtotal = r.Subtotal
                        ListaDetalle.Add(item)
                    Next
                End If
            End Using

            ActualizarDetalle()
            CalcularTotales()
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
    Private Sub ActualizarDetalle()
        rptDetalle.DataSource = ListaDetalle
        rptDetalle.DataBind()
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

    ' Lee las cantidades recibidas directamente del Repeater (valores editados por el usuario)
    Private Function ObtenerDetalleDesdeRepeater() As List(Of RecepcionDetalle)
        Dim lista As New List(Of RecepcionDetalle)
        Dim base = ListaDetalle
        Dim i As Integer = 0
        For Each ri As RepeaterItem In rptDetalle.Items
            If (ri.ItemType = ListItemType.Item OrElse ri.ItemType = ListItemType.AlternatingItem) AndAlso i < base.Count Then
                Dim tb = CType(ri.FindControl("tbCantRecibida"), TextBox)
                Dim cantRec As Decimal = 0
                If tb IsNot Nothing Then Decimal.TryParse(tb.Text.Replace(",", ""), cantRec)
                If cantRec < 0 Then cantRec = 0

                Dim bi = base(i)
                Dim sub1 As Decimal = Math.Round(cantRec * bi.PrecioUnit, 2)
                Dim montoITBIS As Decimal = Math.Round(sub1 * bi.PorcITBIS / 100, 2)

                Dim det As New RecepcionDetalle
                det.IdProducto = bi.IdProducto
                det.Codigo = bi.Codigo
                det.Descripcion = bi.Descripcion
                det.CantOrdenada = bi.CantOrdenada
                det.CantRecibida = cantRec
                det.PrecioUnit = bi.PrecioUnit
                det.PorcITBIS = bi.PorcITBIS
                det.MontoITBIS = montoITBIS
                det.Subtotal = sub1 + montoITBIS
                lista.Add(det)
                i += 1
            End If
        Next
        Return lista
    End Function

    ' ============================================================
    ' GUARDAR
    ' ============================================================
    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            lblMensaje.Text = "Recepción guardada correctamente."
            pnlMensaje.Visible = True
            pnlMensaje.CssClass = "alert alert-success"
            ' Mostrar el formulario actualizado
            mSelecciona(CInt(tbIdRecepcion.Text))
            divListado.Visible = False
            divFormulario.Visible = True
        End If
    End Sub

    Function Mantenimiento() As Boolean
        ' Validar fecha
        Dim fecRec As Date
        If Not Date.TryParseExact(tbFecRecepcion.Text, "dd/MM/yyyy",
                System.Globalization.CultureInfo.InvariantCulture,
                System.Globalization.DateTimeStyles.None, fecRec) Then
            lblMensaje.Text = "Fecha de recepción inválida (use dd/MM/yyyy)."
            pnlMensaje.Visible = True
            pnlMensaje.CssClass = "alert alert-warning"
            Return False
        End If

        ' Leer cantidades actualizadas desde el Repeater
        Dim detalleActual = ObtenerDetalleDesdeRepeater()
        If detalleActual.Count = 0 Then
            lblMensaje.Text = "Debe seleccionar una orden con productos para crear la recepción."
            pnlMensaje.Visible = True
            pnlMensaje.CssClass = "alert alert-warning"
            Return False
        End If

        ' Actualizar ViewState con cantidades editadas y recalcular totales
        ListaDetalle = detalleActual
        Dim dSubTotal As Decimal = detalleActual.Sum(Function(x) x.Subtotal - x.MontoITBIS)
        Dim dITBIS As Decimal = detalleActual.Sum(Function(x) x.MontoITBIS)
        Dim dTotal As Decimal = dSubTotal + dITBIS
        tbSubTotal.Text = dSubTotal.ToString("N2")
        tbTotalITBIS.Text = dITBIS.ToString("N2")
        tbTotal.Text = dTotal.ToString("N2")

        ' Obtener IdOrden e IdSuplidor
        Dim pIdOrden As Integer = CInt(tbIdOrden.Text)
        Dim pIdSuplidor As Integer = CInt(tbIdSuplidor.Text)

        If pIdSuplidor = 0 Then
            lblMensaje.Text = "No hay suplidor asignado. Seleccione una orden válida."
            pnlMensaje.Visible = True
            pnlMensaje.CssClass = "alert alert-warning"
            Return False
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim pIdRecepcion As Integer = CInt(tbIdRecepcion.Text)
                Dim existe As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Recepciones_exist @IdCompania, @IdRecepcion",
                    New With {.IdCompania = pCompania, .IdRecepcion = pIdRecepcion})

                If existe = 0 Then
                    ' INSERT
                    pIdRecepcion = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_Recepciones_insert @pPrograma, @pUsuario, @IdCompania, @IdOrden, @IdSuplidor, @FecRecepcion, @Observacion, @SubTotal, @TotalITBIS, @Total",
                        New With {.pPrograma = pPrograma, .pUsuario = Class_Seccion.Usuario,
                                  .IdCompania = pCompania,
                                  .IdOrden = pIdOrden,
                                  .IdSuplidor = pIdSuplidor,
                                  .FecRecepcion = fecRec,
                                  .Observacion = tbObservacion.Text.Trim,
                                  .SubTotal = dSubTotal,
                                  .TotalITBIS = dITBIS,
                                  .Total = dTotal})
                    tbIdRecepcion.Text = pIdRecepcion
                Else
                    ' UPDATE
                    db.Execute(
                        "EXEC sp_Recepciones_update @pPrograma, @pUsuario, @IdCompania, @IdRecepcion, @IdSuplidor, @FecRecepcion, @Observacion, @SubTotal, @TotalITBIS, @Total",
                        New With {.pPrograma = pPrograma, .pUsuario = Class_Seccion.Usuario,
                                  .IdCompania = pCompania,
                                  .IdRecepcion = pIdRecepcion,
                                  .IdSuplidor = pIdSuplidor,
                                  .FecRecepcion = fecRec,
                                  .Observacion = tbObservacion.Text.Trim,
                                  .SubTotal = dSubTotal,
                                  .TotalITBIS = dITBIS,
                                  .Total = dTotal})
                End If

                ' Reemplazar detalle completo
                db.Execute("EXEC sp_RecepcionesDet_delete @IdRecepcion",
                           New With {.IdRecepcion = pIdRecepcion})

                For Each item In ListaDetalle
                    db.Execute(
                        "EXEC sp_RecepcionesDet_insert @IdRecepcion, @IdProducto, @CantOrdenada, @CantRecibida, @PrecioUnit, @PorcITBIS, @MontoITBIS, @Subtotal",
                        New With {.IdRecepcion = pIdRecepcion,
                                  .IdProducto = item.IdProducto,
                                  .CantOrdenada = item.CantOrdenada,
                                  .CantRecibida = item.CantRecibida,
                                  .PrecioUnit = item.PrecioUnit,
                                  .PorcITBIS = item.PorcITBIS,
                                  .MontoITBIS = item.MontoITBIS,
                                  .Subtotal = item.Subtotal})
                Next
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al guardar recepción. (" & ex.Message & ")"
            pnlMensaje.Visible = True
            pnlMensaje.CssClass = "alert alert-danger"
            Return False
        End Try
        Return True
    End Function

    ' ============================================================
    ' CONFIRMAR (desde formulario)
    ' ============================================================
    Protected Sub btnConfirmar_Click(sender As Object, e As EventArgs) Handles btnConfirmar.Click
        ' Guardar cualquier cambio de cantidades y obtener/crear IdRecepcion
        If Not Mantenimiento() Then Return
        EjecutarConfirmar(CInt(tbIdRecepcion.Text))
    End Sub

    Private Sub EjecutarConfirmar(pIdRecepcion As Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim result = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Recepciones_confirmar @IdCompania, @IdRecepcion, @pUsuario",
                    New With {.IdCompania = pCompania, .IdRecepcion = pIdRecepcion,
                              .pUsuario = Class_Seccion.Usuario})
                If result = -1 Then
                    lblMensaje.Text = "La recepción no puede confirmarse en su estado actual."
                    pnlMensaje.Visible = True
                    pnlMensaje.CssClass = "alert alert-warning"
                    Return
                End If
            End Using
            lblMensaje.Text = "Recepción confirmada. Inventario actualizado correctamente."
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = "Error al confirmar. (" & ex.Message & ")"
            pnlMensaje.Visible = True
            pnlMensaje.CssClass = "alert alert-danger"
        End Try
    End Sub

    ' ============================================================
    ' ANULAR (desde formulario)
    ' ============================================================
    Protected Sub btnAnular_Click(sender As Object, e As EventArgs) Handles btnAnular.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_Recepciones_anular @IdCompania, @IdRecepcion, @pUsuario",
                           New With {.IdCompania = pCompania, .IdRecepcion = tbIdRecepcion.Text,
                                     .pUsuario = Class_Seccion.Usuario})
            End Using
            lblMensaje.Text = "Recepción anulada."
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = "Error al anular. (" & ex.Message & ")"
            pnlMensaje.Visible = True
            pnlMensaje.CssClass = "alert alert-danger"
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
        ListaDetalle = New List(Of RecepcionDetalle)
        ActualizarDetalle()
        mLimpiarCampos()

        divListado.Visible = False
        divFormulario.Visible = True
        divOrdenRow.Visible = True
        divSuplidorEdit.Visible = False

        tbIdRecepcion.Text = "0"
        tbFecRecepcion.Text = Format(Today.Date, "dd/MM/yyyy")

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
        tbIdRecepcion.Text = "0"
        tbIdOrden.Text = "0"
        tbIdSuplidor.Text = "0"
        tbNumRecepcion.Text = ""
        tbNumOrden.Text = ""
        tbSuplidorNombre.Text = ""
        tbFecRecepcion.Text = ""
        tbObservacion.Text = ""
        tbSubTotal.Text = "0.00"
        tbTotalITBIS.Text = "0.00"
        tbTotal.Text = "0.00"
        lblSuplidor.Text = ""
        divOrdenRow.Visible = True
        divSuplidorEdit.Visible = False
        drpOrden.SelectedIndex = 0
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
        If pnlMensaje.Visible AndAlso String.IsNullOrEmpty(pnlMensaje.CssClass) Then
            pnlMensaje.CssClass = "alert alert-warning"
        End If
    End Sub

End Class
