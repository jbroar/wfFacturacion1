Imports Dapper
Imports System.Data
Imports System.Globalization

Partial Public Class servFacturas
    Inherits System.Web.UI.Page

    Const Modulo As String = "SERVICIO"   ' mismo modulo de secuencia que usa Rampa POS

    Dim pCompania As Integer
    Dim mostrarModalDia As Boolean = False
    Dim mostrarModalVehiculo As Boolean = False

    ' Factura que se esta consultando (0 = venta nueva). Se guarda en ViewState.
    Private Property IdFacturaConsulta As Integer
        Get
            Return If(ViewState("IdFacturaConsulta") Is Nothing, 0, CInt(ViewState("IdFacturaConsulta")))
        End Get
        Set(value As Integer)
            ViewState("IdFacturaConsulta") = value
        End Set
    End Property

    Private ReadOnly Property EnConsulta As Boolean
        Get
            Return IdFacturaConsulta > 0
        End Get
    End Property

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        lblMensaje.Text = Nothing

        If Not Page.IsPostBack Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_ServClientes_Asodumiha_asegurar @IdCompania", New With {.IdCompania = pCompania})
                End Using
                CargarClientes()
                CargarTiposComprobante()
                NuevaVenta()
            Catch ex As Exception
                lblMensaje.Text = "No se pudo cargar la pantalla de facturas. (" & ex.Message & ")"
            End Try
        End If
    End Sub

    ' ------------------------------------------------------------ carga de listas

    Private Sub CargarClientes()
        ddlCliente.Items.Clear()
        ddlCliente.Items.Add(New ListItem("Seleccione cliente", "0"))
        Using db = DbConnectionFactory.CrearConexion()
            For Each c In db.Query(Of dtoLvCliente)("EXEC sp_ServClientes_list @IdCompania, @IdCliente",
                                                    New With {.IdCompania = pCompania, .IdCliente = 0}) _
                            .Where(Function(x) x.Estado.Trim() = "A").OrderBy(Function(x) x.NombreComp)
                ddlCliente.Items.Add(New ListItem(c.NombreComp, c.IdCliente.ToString()))
            Next
        End Using
    End Sub

    Private Sub CargarTiposComprobante()
        ddlTipoComprobante.Items.Clear()
        ddlTipoComprobante.Items.Add(New ListItem("Seleccione tipo", "0"))
        Using db = DbConnectionFactory.CrearConexion()
            For Each t In db.Query(Of dtoLvTipoComprobante)(
                    "SELECT IdTipoComprobante, Codigo, Descripcion FROM dbo.ServComprobanteTipos WHERE Estado = 'A' ORDER BY Codigo")
                ddlTipoComprobante.Items.Add(New ListItem(t.Codigo & " - " & t.Descripcion, t.IdTipoComprobante.ToString()))
            Next
        End Using
    End Sub

    Private Sub CargarVehiculos(ByVal pIdCliente As Integer, ByVal pSoloActivos As Boolean)
        ddlVehiculo.Items.Clear()
        ddlVehiculo.Items.Add(New ListItem("Seleccione vehiculo", "0"))
        ViewState("Vehiculos") = Nothing

        If pIdCliente <= 0 Then Return

        Using db = DbConnectionFactory.CrearConexion()
            Dim lista = db.Query(Of dtoLvVehiculo)("EXEC sp_ServVehiculosClientes_list @IdCompania, @IdCliente",
                                                   New With {.IdCompania = pCompania, .IdCliente = pIdCliente}).ToList()
            If pSoloActivos Then lista = lista.Where(Function(v) v.Estado.Trim() = "A").ToList()
            For Each v In lista
                ddlVehiculo.Items.Add(New ListItem(v.CodVehiculo & " - " & v.Placa, v.IdVehiculo.ToString()))
            Next
        End Using
    End Sub

    Private Sub CargarServiciosCliente()
        Dim idCliente As Integer = CInt(ddlCliente.SelectedValue)
        If idCliente <= 0 Then
            rptServicios.DataSource = Nothing
            rptServicios.DataBind()
            lblSinServicios.Visible = True
            lblTotal.Text = "0.00"
            Return
        End If

        Using db = DbConnectionFactory.CrearConexion()
            rptServicios.DataSource = db.Query(Of dtoLvPrecio)("EXEC sp_ServClientesServicio_list @IdCliente",
                                                               New With {.IdCliente = idCliente}).ToList()
            rptServicios.DataBind()
        End Using
        lblSinServicios.Visible = False
        CalcularTotal()
    End Sub

    Private Sub MostrarVehiculo()
        lblPlaca.Text = "-"
        lblMarca.Text = "-"
        lblModelo.Text = "-"

        Dim idVeh As Integer = CInt(ddlVehiculo.SelectedValue)
        If idVeh <= 0 Then Return

        Using db = DbConnectionFactory.CrearConexion()
            Dim v = db.QueryFirstOrDefault(Of dtoLvVehiculo)("EXEC sp_ServVehiculos_edit @IdVehiculo", New With {.IdVehiculo = idVeh})
            If v IsNot Nothing Then
                lblPlaca.Text = v.Placa
                lblMarca.Text = If(String.IsNullOrWhiteSpace(v.Marca), "-", v.Marca)
                lblModelo.Text = If(String.IsNullOrWhiteSpace(v.Modelo), "-", v.Modelo)
            End If
        End Using
    End Sub

    Private Function FechaFactura() As Date
        Dim f As Date
        If Date.TryParse(tbFecha.Text, f) Then Return f.Date
        Return Today
    End Function

    Private Sub RefrescarNumeroTentativo()
        Using db = DbConnectionFactory.CrearConexion()
            tbNumFactura.Text = db.ExecuteScalar(Of Integer)("EXEC sp_FacturaSecuenciaMensual_peek @IdCompania, @Modulo, @FechaFactura",
                New With {.IdCompania = pCompania, .Modulo = Modulo, .FechaFactura = FechaFactura()}).ToString()
        End Using
    End Sub

    ' ------------------------------------------------------------ modo creacion / consulta

    Private Sub HabilitarEdicion(ByVal pHabilitar As Boolean)
        tbFecha.Enabled = pHabilitar
        ddlCliente.Enabled = pHabilitar
        ddlVehiculo.Enabled = pHabilitar
        btnNuevoVehiculo.Enabled = pHabilitar
        tbChofer.Enabled = pHabilitar
        ddlCondicion.Enabled = pHabilitar
        chkNcf.Enabled = pHabilitar
        ddlTipoComprobante.Enabled = pHabilitar
        ddlFiscalTipo.Enabled = pHabilitar
        tbFiscalDocumento.Enabled = pHabilitar
        tbFiscalNombre.Enabled = pHabilitar
        tbComentario.Enabled = pHabilitar
        btnGuardar.Visible = pHabilitar
        btnImprimir.Visible = Not pHabilitar
        btnAnular.Visible = False
    End Sub

    Private Sub NuevaVenta()
        IdFacturaConsulta = 0
        HabilitarEdicion(True)

        tbFecha.Text = Today.ToString("yyyy-MM-dd")
        ddlCliente.SelectedValue = "0"
        CargarVehiculos(0, True)
        MostrarVehiculo()
        tbChofer.Text = Nothing
        ddlCondicion.SelectedValue = "1"
        chkNcf.Checked = False
        divNcf.Visible = False
        ddlTipoComprobante.SelectedValue = "0"
        ddlFiscalTipo.SelectedValue = "RNC"
        tbFiscalDocumento.Text = Nothing
        tbFiscalNombre.Text = Nothing
        lblNcf.Text = Nothing
        tbComentario.Text = "sin comentario"
        lblModo.Text = "MODO CREACION - Nueva venta de lavado"
        lblModo.CssClass = "label label-success"
        CargarServiciosCliente()
        RefrescarNumeroTentativo()
    End Sub

    Private Sub CargarConsulta(ByVal pIdFactura As Integer)
        Using db = DbConnectionFactory.CrearConexion()
            Dim f = db.QueryFirstOrDefault(Of dtoLvFacturaRpt)("EXEC sp_ServFacturas_rpt @pCompania, @IdFActura",
                                                               New With {.pCompania = pCompania, .IdFActura = pIdFactura})
            If f Is Nothing Then
                lblMensaje.Text = "No se encontro la factura seleccionada."
                Return
            End If

            Dim detalle = db.Query(Of dtoLvFacturaDetalle)("EXEC sp_ServFacturasDetalle_list2 @IdFactura",
                                                           New With {.IdFactura = pIdFactura}).ToList()

            IdFacturaConsulta = pIdFactura
            tbFecha.Text = f.FecFactura.ToString("yyyy-MM-dd")
            tbNumFactura.Text = f.NumFactura.ToString()

            ' El cliente puede estar inactivo y no aparecer en la lista.
            If ddlCliente.Items.FindByValue(f.IdCliente.ToString()) Is Nothing Then
                ddlCliente.Items.Add(New ListItem(f.NombreComp, f.IdCliente.ToString()))
            End If
            ddlCliente.SelectedValue = f.IdCliente.ToString()
            CargarVehiculos(f.IdCliente, False)
            If ddlVehiculo.Items.FindByValue(f.IdVehiculo.ToString()) IsNot Nothing Then ddlVehiculo.SelectedValue = f.IdVehiculo.ToString()
            MostrarVehiculo()

            tbChofer.Text = f.Chofer
            ddlCondicion.SelectedValue = If(f.Condicion IsNot Nothing AndAlso f.Condicion.Trim().ToUpper().StartsWith("CRED"), "2", "1")
            tbComentario.Text = f.Comentario

            chkNcf.Checked = Not String.IsNullOrWhiteSpace(f.NCF)
            divNcf.Visible = chkNcf.Checked
            If f.IdTipoComprobante.HasValue AndAlso ddlTipoComprobante.Items.FindByValue(f.IdTipoComprobante.Value.ToString()) IsNot Nothing Then
                ddlTipoComprobante.SelectedValue = f.IdTipoComprobante.Value.ToString()
            End If
            If Not String.IsNullOrWhiteSpace(f.FiscalDocumentoTipo) AndAlso ddlFiscalTipo.Items.FindByValue(f.FiscalDocumentoTipo.Trim()) IsNot Nothing Then
                ddlFiscalTipo.SelectedValue = f.FiscalDocumentoTipo.Trim()
            End If
            tbFiscalDocumento.Text = ClsFunciones.EditarCedula(f.FiscalDocumento)
            tbFiscalNombre.Text = f.FiscalNombre
            lblNcf.Text = If(String.IsNullOrWhiteSpace(f.NCF), "", "NCF: " & f.NCF)

            ' En consulta solo se muestran los servicios facturados, con el precio al que se vendieron.
            rptServicios.DataSource = detalle.Select(Function(d) New dtoLvPrecio With {.IdServicio = d.IdServivio, .Descripcion = d.Descripcion, .Precio = d.Importe}).ToList()
            rptServicios.DataBind()
            lblSinServicios.Visible = False
            lblTotal.Text = f.Importe.ToString("N2")

            HabilitarEdicion(False)
            btnAnular.Visible = (f.Estado.Trim() = "A" AndAlso f.Cobrado = 0)
            lblModo.Text = "MODO CONSULTA - Factura " & f.NumFactura & " (" & f.DescEstado & ")" &
                           If(f.Cobrado > 0, " - cobrado " & f.Cobrado.ToString("N2"), "")
            lblModo.CssClass = "label label-warning"
        End Using
    End Sub

    ' ------------------------------------------------------------ eventos de la pantalla

    Protected Sub tbFecha_TextChanged(sender As Object, e As EventArgs) Handles tbFecha.TextChanged
        If Not EnConsulta Then RefrescarNumeroTentativo()
    End Sub

    Protected Sub ddlCliente_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlCliente.SelectedIndexChanged
        CargarVehiculos(CInt(ddlCliente.SelectedValue), True)
        MostrarVehiculo()
        CargarServiciosCliente()
        PrellenarFiscal()
    End Sub

    Protected Sub ddlVehiculo_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlVehiculo.SelectedIndexChanged
        MostrarVehiculo()
    End Sub

    ' ------------------------------------------------------------ nuevo vehiculo (modal)

    Private Sub LimpiarModalVehiculo()
        hfIdVehiculo.Value = "0"
        tbVehCodigo.Text = Nothing
        tbVehPlaca.Text = Nothing
        tbVehMarca.Text = Nothing
        tbVehModelo.Text = Nothing
        tbVehAno.Text = Nothing
        lblErrorVehiculo.Text = Nothing
    End Sub

    Protected Sub btnNuevoVehiculo_Click(sender As Object, e As EventArgs) Handles btnNuevoVehiculo.Click
        If EnConsulta Then Return

        If CInt(ddlCliente.SelectedValue) <= 0 Then
            lblMensaje.Text = "Debe seleccionar un cliente para registrarle un vehiculo."
            Return
        End If

        LimpiarModalVehiculo()
        mostrarModalVehiculo = True
    End Sub

    Protected Sub btnGuardarVehiculo_Click(sender As Object, e As EventArgs) Handles btnGuardarVehiculo.Click
        Try
            Dim idCliente As Integer = CInt(ddlCliente.SelectedValue)
            If idCliente <= 0 Then
                lblErrorVehiculo.Text = "Debe seleccionar un cliente."
                mostrarModalVehiculo = True
                Return
            End If

            Dim idNuevo As Integer
            Using db = DbConnectionFactory.CrearConexion()
                ' El SP devuelve IdVehiculo y CodVehiculo; el codigo se genera si viene vacio.
                idNuevo = db.ExecuteScalar(Of Integer)("EXEC sp_ServVehiculos_Lavado_mant @IdCompania, @IdVehiculo, @IdCliente, @CodVehiculo, @Placa, @Marca, @Modelo, @Ano, @Estado",
                           New With {.IdCompania = pCompania,
                                     .IdVehiculo = 0,
                                     .IdCliente = idCliente,
                                     .CodVehiculo = tbVehCodigo.Text.Trim(),
                                     .Placa = tbVehPlaca.Text.Trim(),
                                     .Marca = tbVehMarca.Text.Trim(),
                                     .Modelo = tbVehModelo.Text.Trim(),
                                     .Ano = tbVehAno.Text.Trim(),
                                     .Estado = "A"})
            End Using

            ' Se recarga la lista y se deja seleccionado el vehiculo recien creado.
            CargarVehiculos(idCliente, True)
            If ddlVehiculo.Items.FindByValue(idNuevo.ToString()) IsNot Nothing Then ddlVehiculo.SelectedValue = idNuevo.ToString()
            MostrarVehiculo()
            LimpiarModalVehiculo()
            lblMensaje.Text = "Vehiculo registrado y seleccionado."
        Catch ex As Exception
            ' El modal se mantiene abierto para corregir el dato.
            lblErrorVehiculo.Text = ex.Message
            mostrarModalVehiculo = True
        End Try
    End Sub

    Protected Sub chkNcf_CheckedChanged(sender As Object, e As EventArgs) Handles chkNcf.CheckedChanged
        divNcf.Visible = chkNcf.Checked
        If chkNcf.Checked Then
            If ddlTipoComprobante.Items.Count <= 1 Then
                lblMensaje.Text = "No hay tipos de comprobante configurados (ServComprobanteTipos)."
            End If
            PrellenarFiscal()
        End If
    End Sub

    ' Sugiere los datos fiscales con los del cliente seleccionado si el usuario aun no escribio nada.
    Private Sub PrellenarFiscal()
        If Not chkNcf.Checked OrElse CInt(ddlCliente.SelectedValue) <= 0 Then Return
        If tbFiscalDocumento.Text.Trim() <> "" OrElse tbFiscalNombre.Text.Trim() <> "" Then Return

        Using db = DbConnectionFactory.CrearConexion()
            Dim c = db.QueryFirstOrDefault(Of dtoLvCliente)("EXEC sp_ServClientes_edit @IdCompania, @IdCliente",
                                                            New With {.IdCompania = pCompania, .IdCliente = CInt(ddlCliente.SelectedValue)})
            If c IsNot Nothing Then
                tbFiscalDocumento.Text = ClsFunciones.EditarCedula(c.Documento)
                tbFiscalNombre.Text = c.NombreComp
            End If
        End Using
    End Sub

    Protected Sub chkServicio_CheckedChanged(sender As Object, e As EventArgs)
        CalcularTotal()
    End Sub

    Protected Sub rptServicios_ItemDataBound(sender As Object, e As RepeaterItemEventArgs) Handles rptServicios.ItemDataBound
        If e.Item.ItemType <> ListItemType.Item AndAlso e.Item.ItemType <> ListItemType.AlternatingItem Then Return

        Dim p As dtoLvPrecio = CType(e.Item.DataItem, dtoLvPrecio)
        Dim chk As CheckBox = CType(e.Item.FindControl("chkServicio"), CheckBox)

        If EnConsulta Then
            chk.Checked = True
            chk.Enabled = False
        ElseIf p.Precio <= 0 Then
            ' Sin precio asignado para este cliente: no se puede vender hasta asignarlo en Precios por Cliente.
            chk.Enabled = False
            CType(e.Item.FindControl("lblSinPrecio"), Label).Visible = True
        End If
    End Sub

    Private Sub CalcularTotal()
        Dim total As Decimal = 0
        For Each item As RepeaterItem In rptServicios.Items
            If CType(item.FindControl("chkServicio"), CheckBox).Checked Then
                total += Decimal.Parse(CType(item.FindControl("hfPrecio"), HiddenField).Value, CultureInfo.InvariantCulture)
            End If
        Next
        lblTotal.Text = total.ToString("N2")
    End Sub

    Protected Sub btnNueva_Click(sender As Object, e As EventArgs) Handles btnNueva.Click
        NuevaVenta()
    End Sub

    ' ------------------------------------------------------------ lavados del dia (ventana adicional)

    Protected Sub btnDia_Click(sender As Object, e As EventArgs) Handles btnDia.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoLvFacturaDia)("EXEC sp_ServFacturas_Fecha_list @pCompania, @Fecha",
                                                         New With {.pCompania = pCompania, .Fecha = FechaFactura()}).ToList()
                rptFacturasDia.DataSource = lista
                rptFacturasDia.DataBind()
                lblSinFacturas.Visible = (lista.Count = 0)
            End Using
            mostrarModalDia = True
        Catch ex As Exception
            lblMensaje.Text = "No se pudo cargar el listado del dia. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub rptFacturasDia_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptFacturasDia.ItemCommand
        If e.CommandName = "ver" Then
            Try
                CargarConsulta(CInt(e.CommandArgument))
            Catch ex As Exception
                lblMensaje.Text = "No se pudo cargar la factura. (" & ex.Message & ")"
            End Try
        End If
    End Sub

    ' ------------------------------------------------------------ guardar / imprimir / anular

    Private Function ValidarVenta(ByRef pDetalle As DataTable) As Boolean
        pDetalle = New DataTable()
        pDetalle.Columns.Add("IdServicio", GetType(Integer))
        pDetalle.Columns.Add("Precio", GetType(Decimal))

        If CInt(ddlCliente.SelectedValue) <= 0 Then
            lblMensaje.Text = "Debe seleccionar un cliente."
            Return False
        End If
        If CInt(ddlVehiculo.SelectedValue) <= 0 Then
            lblMensaje.Text = "Debe seleccionar un vehiculo."
            Return False
        End If
        If tbChofer.Text.Trim() = "" Then
            lblMensaje.Text = "Debe indicar el chofer."
            Return False
        End If

        For Each item As RepeaterItem In rptServicios.Items
            If CType(item.FindControl("chkServicio"), CheckBox).Checked Then
                pDetalle.Rows.Add(CInt(CType(item.FindControl("hfIdServicio"), HiddenField).Value),
                                  Decimal.Parse(CType(item.FindControl("hfPrecio"), HiddenField).Value, CultureInfo.InvariantCulture))
            End If
        Next
        If pDetalle.Rows.Count = 0 Then
            lblMensaje.Text = "Debe seleccionar al menos un servicio."
            Return False
        End If

        If chkNcf.Checked Then
            If CInt(ddlTipoComprobante.SelectedValue) <= 0 Then
                lblMensaje.Text = "Debe seleccionar un tipo de comprobante."
                Return False
            End If
            If tbFiscalDocumento.Text.Trim() = "" OrElse tbFiscalNombre.Text.Trim() = "" Then
                lblMensaje.Text = "Debe indicar el documento y la razon social del cliente fiscal."
                Return False
            End If
        End If
        Return True
    End Function

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If EnConsulta Then Return

        Dim detalle As DataTable = Nothing
        If Not ValidarVenta(detalle) Then Return

        Try
            Dim creada As dtoLvFacturaCreada
            Using db = DbConnectionFactory.CrearConexion()
                Dim p As New DynamicParameters()
                p.Add("@IdCompania", pCompania)
                p.Add("@FecFactura", FechaFactura(), DbType.Date)
                p.Add("@IdCliente", CInt(ddlCliente.SelectedValue))
                p.Add("@IdVehiculo", CInt(ddlVehiculo.SelectedValue))
                p.Add("@Chofer", tbChofer.Text.Trim(), DbType.String)
                p.Add("@Condicion", CInt(ddlCondicion.SelectedValue))
                p.Add("@Comentario", If(tbComentario.Text.Trim() = "", "sin comentario", tbComentario.Text.Trim()), DbType.String)
                p.Add("@SolicitaNcf", chkNcf.Checked)
                p.Add("@IdTipoComprobante", If(chkNcf.Checked, CType(CInt(ddlTipoComprobante.SelectedValue), Integer?), Nothing), DbType.Int32)
                p.Add("@FiscalDocumento", If(chkNcf.Checked, ClsFunciones.LimpiarDocumento(tbFiscalDocumento.Text), Nothing), DbType.String)
                p.Add("@FiscalDocumentoTipo", If(chkNcf.Checked, ddlFiscalTipo.SelectedValue, Nothing), DbType.String)
                p.Add("@FiscalNombre", If(chkNcf.Checked, tbFiscalNombre.Text.Trim(), Nothing), DbType.String)
                p.Add("@Usuario", Class_Seccion.Usuario, DbType.String)
                p.Add("@Detalles", detalle.AsTableValuedParameter("dbo.ServFacturaPosDetalleType"))

                creada = db.QuerySingle(Of dtoLvFacturaCreada)("dbo.sp_ServFacturas_Lavado_Crear", p, commandType:=CommandType.StoredProcedure)
            End Using

            ' Solo las ventas al contado generan comprobante al confirmar (el pago se hace luego en Caja, servRecibos).
            If CInt(ddlCondicion.SelectedValue) = 1 Then ImprimirFactura(creada.IdFactura)
            NuevaVenta()
            lblMensaje.Text = "Factura " & creada.NumFactura & " creada." & If(String.IsNullOrWhiteSpace(creada.NCF), "", " NCF " & creada.NCF)
        Catch ex As Exception
            lblMensaje.Text = "No se pudo guardar la factura. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub ImprimirFactura(ByVal pIdFactura As Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim f = db.QueryFirstOrDefault(Of dtoLvFacturaRpt)("EXEC sp_ServFacturas_rpt @pCompania, @IdFActura",
                                                                   New With {.pCompania = pCompania, .IdFActura = pIdFactura})
                If f Is Nothing Then Return
                Dim det = db.Query(Of dtoLvFacturaDetalle)("EXEC sp_ServFacturasDetalle_list2 @IdFactura", New With {.IdFactura = pIdFactura}).ToList()
                Dim credito As Boolean = f.Condicion IsNot Nothing AndAlso f.Condicion.Trim().ToUpper().StartsWith("CRED")
                If credito Then
                    ' Credito: un solo conduce (solo por reimpresion; al guardar no se imprime).
                    Class_POSPrint.AbrirParaImprimir(Me, Class_LavadoPrint.GenerarFacturaHtml(f, det))
                Else
                    ' Contado: original y copia, como en fc_Facturas_Compras.
                    Class_POSPrint.AbrirParaImprimir(Me, Class_LavadoPrint.GenerarFacturaHtml(f, det, "Original"))
                    Class_POSPrint.AbrirParaImprimir(Me, Class_LavadoPrint.GenerarFacturaHtml(f, det, "Copia"))
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = "No se pudo preparar la impresion. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnImprimir_Click(sender As Object, e As EventArgs) Handles btnImprimir.Click
        If EnConsulta Then ImprimirFactura(IdFacturaConsulta)
    End Sub

    Protected Sub btnAnular_Click(sender As Object, e As EventArgs) Handles btnAnular.Click
        If Not EnConsulta Then Return

        Try
            Using db = DbConnectionFactory.CrearConexion()
                ' Se revalida en el servidor: no se anula una factura que ya tiene cobros aplicados.
                Dim cobrado As Decimal = db.ExecuteScalar(Of Decimal)("SELECT ISNULL(Cobrado, 0) FROM dbo.ServFacturas WHERE IdFactura = @Id",
                                                                      New With {.Id = IdFacturaConsulta})
                If cobrado > 0 Then
                    lblMensaje.Text = "La factura tiene cobros aplicados y no puede anularse."
                    Return
                End If
                db.Execute("EXEC sp_ServFacturas_est @IdCliente, @IdFactura, @Estado",
                           New With {.IdCliente = CInt(ddlCliente.SelectedValue), .IdFactura = IdFacturaConsulta, .Estado = "X"})
            End Using
            Dim num As String = tbNumFactura.Text
            NuevaVenta()
            lblMensaje.Text = "Factura " & num & " anulada."
        Catch ex As Exception
            lblMensaje.Text = "No se pudo anular la factura. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing

        If mostrarModalDia Then
            ' jQuery se carga al final de la master, por eso se espera a DOMContentLoaded.
            ClientScript.RegisterStartupScript(Me.GetType(), "abrirModalDia",
                "document.addEventListener('DOMContentLoaded', function () { $('#modalDia').modal('show'); });", True)
        End If

        If mostrarModalVehiculo Then
            ClientScript.RegisterStartupScript(Me.GetType(), "abrirModalVehiculo",
                "document.addEventListener('DOMContentLoaded', function () { $('#modalVehiculo').modal('show'); });", True)
        End If
    End Sub

End Class
