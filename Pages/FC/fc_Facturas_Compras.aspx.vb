Imports Dapper

Partial Public Class fc_Facturas_Compras
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_Compras_Compras.aspx"
    Dim pTipCompra As Integer = 2
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        pnlAbrirModalChofer.Visible = False

        If Not Page.IsPostBack Then
            CargarPartes()
            refrescar()
        End If
        lblMensaje.Text = Nothing
    End Sub

    Private Sub CargarPartes()
        Using db = DbConnectionFactory.CrearConexion()
            Dim partes = db.Query(Of dtoParteSelect)("SELECT IdParte, Descripcion FROM Partes WHERE IdParte >= '2000' AND IdParte <= '9990' AND Estado = 'A' ORDER BY Descripcion",
                                  Nothing).ToList()
            drp_Partes.Items.Clear()
            drp_Partes.Items.Add(New System.Web.UI.WebControls.ListItem("PARTES", ""))
            For Each p In partes
                drp_Partes.Items.Add(New System.Web.UI.WebControls.ListItem(CStr(p.Descripcion), CStr(p.IdParte)))
            Next
        End Using
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim Pad = db.Query(Of dtoComprasList)("EXEC sp_Compras_list @IdCompania",
                                   New With {.IdCompania = pCompania}).ToList()
                rptComprasCab.DataSource = Pad
                rptComprasCab.DataBind()
            End Using

            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            pnlMensaje.Visible = False
            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnAdd.Visible = False
            btnGuardar.Visible = False
            btnActivar.Visible = False
            btnInactivar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registos no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub rptComprasCab_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptComprasCab.ItemCommand
        Dim commandArgs() As String = e.CommandArgument.ToString().Split(New Char() {","c})
        Dim pIdCompra As Integer = CInt(commandArgs(0))
        Dim pFecCompra As Date = CDate(commandArgs(1))
        Dim pFicha As String = commandArgs(2)

        If e.CommandName = "selectf" Then
            mSeleccionaf(pIdCompra, pFecCompra, pFicha)
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnListar.Enabled = True
        End If

        If e.CommandName = "activar" Then
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_Compras_est @IdCompania, @IdCompra, @FecCompra, @Estado",
                           New With {.IdCompania = pCompania, .IdCompra = pIdCompra,
                                     .FecCompra = pFecCompra, .Estado = "A"})
            End Using
            refrescar()
        End If

        If e.CommandName = "inactivar" Then
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_Compras_est @IdCompania, @IdCompra, @FecCompra, @Estado",
                           New With {.IdCompania = pCompania, .IdCompra = pIdCompra,
                                     .FecCompra = pFecCompra, .Estado = "I"})
            End Using
            refrescar()
        End If
    End Sub

    Function mSeleccionaf(ByVal pIdCompra As Integer, ByVal pFecCompra As Date, ByVal pFicha As String) As Boolean
        Try
            btnListar.Enabled = True
            Disponibles()

            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoComprasEdit)("EXEC sp_Compras_edit @IdCompania, @IdCompra, @FecCompra",
                                                 New With {.IdCompania = pCompania, .IdCompra = pIdCompra, .FecCompra = pFecCompra})

                If dat IsNot Nothing Then
                    tbIdCompra.Text = dat.IdCompra
                    tbFecCompra.Text = ClsFunciones.ParseFecha(dat.FecCompra).ToString("yyyy-MM-dd")
                    uc_FichasAll.SelectedValue = dat.IdFicha
                    tbIdFicha.Text = dat.IdFicha
                    uc_Choferes.SelectedValue = dat.IdChofer
                    tbTipCompra.Text = dat.TipCompra
                    tbFecPago.Text = If(String.IsNullOrWhiteSpace(dat.FecPago), "", ClsFunciones.ParseFecha(dat.FecPago).ToString("dd/MM/yyyy"))
                    tbCondicion.Text = dat.Condicion
                    tbImporte.Text = CDbl(dat.Importe).ToString("n")
                    tbComentario.Text = dat.Comentario
                    lblEstado.Font.Size = 10
                    lblEstado.Text = dat.DescEstado

                    If dat.Cobrado > 0 Or dat.Estado = "I" Then
                        btnGuardar.Visible = False
                        btnAdd.Visible = False
                        NoDisponibles()
                    Else
                        btnGuardar.Visible = True
                        btnAdd.Visible = True
                    End If

                    If dat.Estado = "I" Then
                        lblEstado.ForeColor = Drawing.Color.Red
                        btnActivar.Visible = True
                        btnInactivar.Visible = False
                        NoDisponibles()
                    ElseIf dat.Estado = "A" Then
                        lblEstado.ForeColor = Drawing.Color.Blue
                        btnActivar.Visible = False
                        btnInactivar.Visible = True
                    Else
                        btnListar.Enabled = True
                        btnActivar.Visible = False
                        btnInactivar.Visible = False
                        btnCrear.Visible = False
                        btnGuardar.Visible = False
                    End If
                End If

                Dim datd = db.Query(Of dtoComprasDetList)("EXEC sp_ComprasDet_list @IdCompra",
                                    New With {.IdCompra = pIdCompra}).ToList()
                ListaDetalle = New List(Of CompraDetalle)
                For Each r In datd
                    Dim item As New CompraDetalle
                    item.IdParte = CInt(r.IdParte)
                    item.Descripcion = CStr(r.Descripcion)
                    item.Cantidad = CDec(r.Cantidad)
                    item.Precio = CDec(r.Precio)
                    item.Importe = CDec(r.Importe)
                    ListaDetalle.Add(item)
                Next
                CargarDetalle()
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptComprasDet_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptComprasDet.ItemCommand
        Dim pParte As Integer = CInt(e.CommandArgument)

        If e.CommandName = "select" Then
            Dim item = ListaDetalle.FirstOrDefault(Function(x) x.IdParte = pParte)
            If item IsNot Nothing Then
                drp_Partes.SelectedValue = item.IdParte.ToString()
                tbCantidad.Text = item.Cantidad.ToString()
                tbPrecio.Text = item.Precio.ToString()
                tbMonto.Text = item.Importe.ToString()
            End If
        End If

        If e.CommandName = "delete" Then
            Dim item = ListaDetalle.FirstOrDefault(Function(x) x.IdParte = pParte)
            If item IsNot Nothing Then
                ListaDetalle.Remove(item)
            End If
            CargarDetalle()
        End If
    End Sub

    Private Sub mLimpiarCampos()
        tbIdCompra.Text = Nothing
        tbFecCompra.Text = Nothing
        tbIdFicha.Text = Nothing
        tbTipCompra.Text = Nothing
        tbFecPago.Text = Nothing
        tbCondicion.Text = Nothing
        tbImporte.Text = Nothing
        tbComentario.Text = Nothing
        tbPrecio.Text = "0"
        tbMonto.Text = "0"
        tbCantidad.Text = "0"
    End Sub

    Sub Disponibles()
        tbIdCompra.Enabled = True : tbIdCompra.ForeColor = Drawing.Color.Blue
        tbFecCompra.Enabled = True : tbFecCompra.ForeColor = Drawing.Color.Blue
        tbIdFicha.Enabled = True : tbIdFicha.ForeColor = Drawing.Color.Blue
        tbTipCompra.Enabled = True : tbTipCompra.ForeColor = Drawing.Color.Blue
        tbFecPago.Enabled = True : tbFecPago.ForeColor = Drawing.Color.Blue
        tbCondicion.Enabled = True : tbCondicion.ForeColor = Drawing.Color.Blue
        tbComentario.Enabled = True : tbComentario.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbIdCompra.Enabled = False : tbIdCompra.ForeColor = Drawing.Color.Red
        tbFecCompra.Enabled = False : tbFecCompra.ForeColor = Drawing.Color.Red
        tbIdFicha.Enabled = False : tbIdFicha.ForeColor = Drawing.Color.Red
        tbTipCompra.Enabled = False : tbTipCompra.ForeColor = Drawing.Color.Red
        tbFecPago.Enabled = False : tbFecPago.ForeColor = Drawing.Color.Red
        tbCondicion.Enabled = False : tbCondicion.ForeColor = Drawing.Color.Red
        tbComentario.Enabled = False : tbComentario.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Mantenimiento()
    End Sub

    Function Mantenimiento() As Boolean
        Try
            Dim fecCompra As Date = CDate(tbFecCompra.Text)
            Dim fecPago As Date = CDate(tbFecPago.Text)
            'Using db = DbConnectionFactory.CrearConexion()
            '    Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
            '        "EXEC sp_Compras_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdCompra, @FecCompra, @IdFactura, @FecFactura, @Suplidor, @IdParte, @Cantidad, @PrecioCompra, @Estado",
            '        New With {.Usuario = Class_Seccion.Usuario,
            '                  .Programa = pPrograma,
            '                  .FechaUdt = Today.Date,
            '                  .IdCompania = pCompania,
            '                  .IdCompra = tbIdCompra.Text,
            '                  .FecCompra = fecCompra,
            '                  .IdFactura = tbIdFactura.text,
            '                  .FecFactura = tbFecFactura.text,
            '                  .Suplidor = tbSuplidor.Text,
            '                  .IdParte = uc_Partes.SelectedValue,
            '                  .Cantidad = tbCantidad.Text,
            '                  .PrecioCompra = tbPrecioCompra,
            '                  .Estado = "A"})

            '    If iRes <> 0 Then
            '        lblMensaje.Text = "Actualizacion no realizada"
            '        Return False
            '    End If

            '    For Each item In ListaDetalle
            '        db.Execute(
            '            "EXEC sp_ComprasDetalle_insert @Usuario, @Programa, @FechaUdt, @IdCompania, @IdCompra, @FecCompra, @IdFicha, @IdParte, @Cantidad, @Precio, @Importe, @Estado",
            '            New With {.Usuario = Class_Seccion.Usuario,
            '                      .Programa = pPrograma,
            '                      .FechaUdt = Today.Date,
            '                      .IdCompania = pCompania, .IdCompra = tbIdCompra.Text,
            '                      .FecCompra = fecCompra, .IdFicha = uc_FichasAll.SelectedValue,
            '                      .IdParte = item.IdParte, .Cantidad = item.Cantidad,
            '                      .Precio = item.Precio, .Importe = item.Importe, .Estado = "A"})
            '    Next
            'End Using

            Dim htmlBytes As Byte() = Nothing
            Impresion_Compra(pCompania, CInt(tbIdCompra.Text), CDate(tbFecCompra.Text), htmlBytes)

            If htmlBytes IsNot Nothing Then
                Dim msg = Class_RecibosNotifica.Notificar(pCompania, tbIdFicha.Text, "Compra", CInt(tbIdCompra.Text), CDate(tbFecCompra.Text), "", CDec(tbImporte.Text.Replace(",", "")), htmlBytes)
                If msg <> "" Then
                    lblMensaje.Text = "Impreso. Avisos: " & msg
                    pnlMensaje.Visible = True
                End If
            End If

            refrescar()
            crearRegistro()
            tbIdCompra.Focus()
        Catch ex As Exception
            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        crearRegistro()
    End Sub

    Protected Sub btnGuardarChoferNuevo_Click(sender As Object, e As EventArgs) Handles btnGuardarChoferNuevo.Click
        If String.IsNullOrWhiteSpace(tbNuevoChoferNombre.Text) Then
            lblMensaje.Text = "Debe indicar el nombre del chofer"
            pnlAbrirModalChofer.Visible = True
            Return
        End If

        If String.IsNullOrWhiteSpace(tbNuevoChoferApodo.Text) Then
            lblMensaje.Text = "Debe indicar el apodo del chofer"
            pnlAbrirModalChofer.Visible = True
            Return
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                ' El codigo lo asigna la base de datos; el procedimiento lo devuelve
                Dim pNuevoId As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Choferes_Mant @IdChofer, @Apodo, @IdCompania, @Cedula, @Nombre, @IdSangre, @FecNacimiento, @IdCategoria, @Licencia_FE, @Licencia_FV, @Licencia_PE, @Licencia_RE, @Salud, @Direccion, @Telefono, @Celular, @Correo, @Estado",
                    New With {.IdChofer = 0,
                              .Apodo = tbNuevoChoferApodo.Text.Trim(),
                              .IdCompania = pCompania,
                              .Cedula = ClsFunciones.LimpiarDocumento(tbNuevoChoferCedula.Text),
                              .Nombre = tbNuevoChoferNombre.Text.Trim(),
                              .IdSangre = 1,
                              .FecNacimiento = CType(DBNull.Value, Object),
                              .IdCategoria = 6,
                              .Licencia_FE = CDate(ClsFunciones.fFecNula),
                              .Licencia_FV = CDate(ClsFunciones.fFecNula),
                              .Licencia_PE = CDate(ClsFunciones.fFecNula),
                              .Licencia_RE = "",
                              .Salud = "",
                              .Direccion = "",
                              .Telefono = "",
                              .Celular = "",
                              .Correo = "",
                              .Estado = "A"})

                uc_Choferes.CargarLista()
                uc_Choferes.SelectedValue = pNuevoId
            End Using

            tbNuevoChoferApodo.Text = Nothing
            tbNuevoChoferNombre.Text = Nothing
            tbNuevoChoferCedula.Text = Nothing
            lblMensaje.Text = "Chofer agregado correctamente"
        Catch ex As Exception
            lblMensaje.Text = "Error al agregar chofer. (" & ex.Message & ")"
            pnlAbrirModalChofer.Visible = True
        End Try
    End Sub

    Sub crearRegistro()
        Disponibles()
        ListaDetalle = New List(Of CompraDetalle)
        CargarDetalle()
        divListado.Visible = False
        divFormulario.Visible = True

        tbFecCompra.Text = Format(Today.Date, "yyyy-MM-dd")
        Dim Modulo As String = "COMPRA"
        Dim fecha As Date = CDate(tbFecCompra.Text)
        tbIdCompra.Text = Class_Consultas.Secuencia(pCompania, Modulo, fecha, Class_Seccion.Usuario).ToString()

        tbTipCompra.Text = 2
        tbFecPago.Text = "2999-12-31"
        tbCondicion.Text = 1

        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True

        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnGuardar.Visible = True
        btnAdd.Visible = True
    End Sub

    Private Sub btnAdd_Click(sender As Object, e As EventArgs) Handles btnAdd.Click
        Try
            Dim item As New CompraDetalle
            item.IdParte = CInt(drp_Partes.SelectedValue)
            item.Descripcion = drp_Partes.SelectedItem.Text
            item.Cantidad = CDec(tbCantidad.Text)
            item.Precio = CDec(tbPrecio.Text)
            item.Importe = item.Cantidad * item.Precio

            Dim existe = ListaDetalle.FirstOrDefault(Function(x) x.IdParte = item.IdParte)
            If existe Is Nothing Then
                ListaDetalle.Add(item)
            Else
                existe.Cantidad += item.Cantidad
                existe.Importe = existe.Cantidad * existe.Precio
            End If

            CargarDetalle()
            tbCantidad.Text = "0"
            tbPrecio.Text = "0"
            tbMonto.Text = "0"
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub tbCantidad_TextChanged(sender As Object, e As EventArgs) Handles tbCantidad.TextChanged
        Dim cantidad As Decimal = CDec(If(tbCantidad.Text = Nothing, "0", tbCantidad.Text))
        Dim precio As Decimal = CDec(If(tbPrecio.Text = Nothing, "0", tbPrecio.Text))
        tbMonto.Text = (cantidad * precio).ToString("N2")
    End Sub

    Private Sub drp_Partes_SelectedIndexChanged(sender As Object, e As EventArgs) Handles drp_Partes.SelectedIndexChanged
        If drp_Partes.SelectedValue <> "" Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim parte = db.QueryFirstOrDefault(Of dtoPartesEdit)("EXEC sp_Partes_edit @IdCompania, @IdParte",
                                                       New With {.IdCompania = pCompania, .IdParte = drp_Partes.SelectedValue})
                    If parte IsNot Nothing Then
                        tbPrecio.Text = parte.PrecioVenta
                    End If
                End Using
            Catch ex As Exception
                lblMensaje.Text = ex.Message
            End Try
        End If
        tbCantidad.Focus()
    End Sub

    Private Sub Impresion_Compra(ByVal pComp As Integer, ByVal pCompra As Integer, ByVal pFecha As Date, ByRef pHtmlBytes As Byte())
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of dtoComprasDetList)("EXEC sp_ComprasDetalle_list @IdCompania, @IdCompra, @FecCompra",
                                 New With {.IdCompania = pComp, .IdCompra = pCompra, .FecCompra = pFecha}).ToList()
                Dim fp = db.QueryFirstOrDefault(Of dtoComprasEdit)("EXEC sp_Compras_edit @IdCompania, @IdCompra, @FecCompra",
                                                New With {.IdCompania = pComp, .IdCompra = pCompra, .FecCompra = pFecha})
                Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                 New With {.IdCompania = pComp, .IdFicha = tbIdFicha.Text})

                ' La impresion ESC/POS directa (Class_POSPrint.PrintCompra) no funciona
                ' desde Azure: el servidor no tiene acceso a la impresora del usuario.
                ' En su lugar se abre el mismo ticket, ya generado como HTML, en una
                ' pestana nueva del navegador para que se imprima desde ahi.
                Dim html = Class_POSPrint.GenerarCompraHtml(fp, fic, q, "COMPRA PARTES")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

            End Using
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Impresion_Compra. Error: " & ex.Message & " " & tbIdCompra.Text
        End Try
    End Sub

    <Serializable()>
    Public Class CompraDetalle
        Public Property IdParte As Integer
        Public Property Descripcion As String
        Public Property Cantidad As Decimal
        Public Property Precio As Decimal
        Public Property Importe As Decimal
    End Class

    Private Property ListaDetalle As List(Of CompraDetalle)
        Get
            If ViewState("ListaDetalle") Is Nothing Then
                ViewState("ListaDetalle") = New List(Of CompraDetalle)
            End If
            Return CType(ViewState("ListaDetalle"), List(Of CompraDetalle))
        End Get
        Set(value As List(Of CompraDetalle))
            ViewState("ListaDetalle") = value
        End Set
    End Property

    Private Sub CargarDetalle()
        rptComprasDet.DataSource = ListaDetalle
        rptComprasDet.DataBind()
        CalcularTotal()
    End Sub

    Private Sub CalcularTotal()
        Dim total As Decimal = 0
        If ListaDetalle.Count > 0 Then
            total = ListaDetalle.Sum(Function(x) x.Importe)
        End If
        tbImporte.Text = total.ToString("N2")
    End Sub

    Private Sub Impresion_Factura(ByVal pComp As Integer, ByVal pFactura As Integer, ByVal pFecha As Date, ByRef pHtmlBytes As Byte())
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of dtoFacturasDetalleList)("EXEC sp_FacturasDetalle_list @IdCompania, @IdFactura, @FecFactura, @IdFicha",
                                 New With {.IdCompania = pComp, .IdFactura = pFactura, .FecFactura = pFecha, .IdFicha = tbIdFicha.Text}).ToList()
                'Dim fp = db.QueryFirstOrDefault(Of dtoFacturasEdit)("EXEC sp_Facturas_edit @IdCompania, @IdFactura, @FecFactura",
                '                                New With {.IdCompania = pComp, .IdFactura = pFactura, .FecFactura = pFecha})
                Dim fp = db.QueryFirstOrDefault(Of dtoFacturasEdit)("EXEC sp_Facturas_edit @IdCompania, @IdFactura, @FecFactura, @IdFicha",
                                                New With {.IdCompania = pComp, .IdFactura = pFactura, .FecFactura = pFecha, .IdFicha = tbIdFicha.Text})
                Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                 New With {.IdCompania = pComp, .IdFicha = tbIdFicha.Text})

                ' La impresion ESC/POS directa (Class_POSPrint.PrintFactura) no funciona
                ' desde Azure: el servidor no tiene acceso a la impresora del usuario.
                ' En su lugar se abre el mismo ticket, ya generado como HTML, en una
                ' pestana nueva del navegador para que se imprima desde ahi.
                Dim html = Class_POSPrint.GenerarFacturaHtml(fp, fic, q, "FACTURA PARTES", letra:="Original")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

                html = Class_POSPrint.GenerarFacturaHtml(fp, fic, q, "FACTURA PARTES", letra:="Copia")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)
            End Using
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Impresion_Factura. Error: " & ex.Message & " " & tbIdCompra.Text
        End Try
    End Sub

    <Serializable()>
    Public Class FacturaDetalle
        Public Property IdParte As Integer
        Public Property Descripcion As String
        Public Property Cantidad As Decimal
        Public Property Precio As Decimal
        Public Property Importe As Decimal
    End Class

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
