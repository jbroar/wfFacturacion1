Imports Dapper


Partial Public Class fc_Ventas_Partes
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_Ventas_Partes.aspx"
    Dim pTipFactura As Integer = 2
    Dim pCompania As Integer

    ' True mientras el documento es nuevo: el numero mostrado es tentativo (peek)
    ' y el definitivo se genera al guardar, dentro de la transaccion.
    Private Property EsNuevo As Boolean
        Get
            Return CBool(If(ViewState("EsNuevo"), False))
        End Get
        Set(value As Boolean)
            ViewState("EsNuevo") = value
        End Set
    End Property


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
            Dim fecha As Date = If(String.IsNullOrWhiteSpace(tbFecFactura.Text), Today.Date, CDate(tbFecFactura.Text))
            Using db = DbConnectionFactory.CrearConexion()
                Dim Pad = db.Query(Of dtoFacturasRegistro)("EXEC sp_Facturas_Registro @IdCompania, @FecFactura, @TipFactura",
                                   New With {.IdCompania = pCompania, .FecFactura = fecha, .TipFactura = pTipFactura}).ToList()
                rpt_Facturas.DataSource = Pad
                rpt_Facturas.DataBind()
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

    Protected Sub rpt_Facturas_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_Facturas.ItemCommand
        Dim commandArgs() As String = e.CommandArgument.ToString().Split(New Char() {","c})
        Dim pIdFactura As Integer = CInt(commandArgs(0))
        Dim pFecFactura As Date = CDate(commandArgs(1))
        Dim pFicha As String = commandArgs(2)

        If e.CommandName = "selectf" Then
            mSeleccionaf(pIdFactura, pFecFactura)
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnListar.Enabled = True
        End If
    End Sub

    '    Function mSeleccionaf(ByVal pIdFactura As Integer, ByVal pFecFactura As Date, ByVal pFicha As String) As Boolean
    Function mSeleccionaf(ByVal pIdFactura As Integer, ByVal pFecFactura As Date) As Boolean
        Try
            btnListar.Enabled = True
            Disponibles()

            Using db = DbConnectionFactory.CrearConexion()
                '    Dim dat = db.QueryFirstOrDefault(Of dtoFacturasEdit)("EXEC sp_Facturas_edit @IdCompania, @IdFactura, @FecFactura, @IdFicha",
                '                                     New With {.IdCompania = pCompania, .IdFactura = pIdFactura, .FecFactura = pFecFactura, .IdFicha = pFicha})

                Dim dat = db.QueryFirstOrDefault(Of dtoFacturasEdit)("EXEC sp_Facturas_edit @IdCompania, @IdFactura, @FecFactura",
                                                 New With {.IdCompania = pCompania, .IdFactura = pIdFactura, .FecFactura = pFecFactura})

                If dat IsNot Nothing Then
                    EsNuevo = False
                    tbIdFactura.ReadOnly = False
                    tbIdFactura.Text = dat.IdFactura
                    tbFecFactura.Text = ClsFunciones.ParseFecha(dat.FecFactura).ToString("yyyy-MM-dd")
                    uc_FichasAll.SelectedValue = dat.IdFicha
                    tbIdFicha.Text = dat.IdFicha
                    uc_Choferes.SelectedValue = dat.IdChofer
                    tbTipFactura.Text = dat.TipFactura
                    tbFecPago.Text = If(String.IsNullOrWhiteSpace(dat.FecPago), "", ClsFunciones.ParseFecha(dat.FecPago).ToString("dd/MM/yyyy"))
                    tbCondicion.Text = dat.Condicion
                    DrpCondicion.SelectedValue = dat.Condicion
                    uc_Autoriza.SelectedValue = dat.IdSocioResponsable
                    divAutoriza.Visible = (dat.Condicion = "2")
                    tbImporte.Text = CDbl(dat.Importe).ToString("n")
                    tbMora.Text = dat.Mora
                    tbCobrado.Text = CDbl(dat.Cobrado).ToString("n")
                    tbPendiente.Text = CDbl(dat.Importe - dat.Cobrado).ToString("n")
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

                Dim datd = db.Query(Of dtoFacturasDetalleList)("EXEC sp_FacturasDetalle_list @IdCompania, @IdFactura, @FecFactura, @IdFicha",
                                    New With {.IdCompania = pCompania, .IdFactura = pIdFactura, .FecFactura = pFecFactura, .IdFicha = dat.IdFicha}).ToList()
                ListaDetalle = New List(Of FacturaDetalle)
                For Each r In datd
                    Dim item As New FacturaDetalle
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

    Protected Sub rpt_FacturasDetalle_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_FacturasDetalle.ItemCommand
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
        EsNuevo = False
        tbIdFactura.ReadOnly = False
        tbIdFactura.Text = Nothing
        tbFecFactura.Text = Nothing
        tbIdFicha.Text = Nothing
        tbTipFactura.Text = Nothing
        tbFecPago.Text = Nothing
        tbCondicion.Text = Nothing
        tbImporte.Text = Nothing
        tbMora.Text = Nothing
        tbCobrado.Text = Nothing
        tbPendiente.Text = Nothing
        tbComentario.Text = Nothing
        tbPrecio.Text = "0"
        tbMonto.Text = "0"
        tbCantidad.Text = "0"
    End Sub

    Sub Disponibles()
        tbIdFactura.Enabled = True : tbIdFactura.ForeColor = Drawing.Color.Blue
        tbFecFactura.Enabled = True : tbFecFactura.ForeColor = Drawing.Color.Blue
        tbIdFicha.Enabled = True : tbIdFicha.ForeColor = Drawing.Color.Blue
        tbTipFactura.Enabled = True : tbTipFactura.ForeColor = Drawing.Color.Blue
        tbFecPago.Enabled = True : tbFecPago.ForeColor = Drawing.Color.Blue
        tbCondicion.Enabled = True : tbCondicion.ForeColor = Drawing.Color.Blue
        tbMora.Enabled = True : tbMora.ForeColor = Drawing.Color.Blue
        tbCobrado.Enabled = True : tbCobrado.ForeColor = Drawing.Color.Blue
        tbPendiente.Enabled = True : tbPendiente.ForeColor = Drawing.Color.Blue
        tbComentario.Enabled = True : tbComentario.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbIdFactura.Enabled = False : tbIdFactura.ForeColor = Drawing.Color.Red
        tbFecFactura.Enabled = False : tbFecFactura.ForeColor = Drawing.Color.Red
        tbIdFicha.Enabled = False : tbIdFicha.ForeColor = Drawing.Color.Red
        tbTipFactura.Enabled = False : tbTipFactura.ForeColor = Drawing.Color.Red
        tbFecPago.Enabled = False : tbFecPago.ForeColor = Drawing.Color.Red
        tbCondicion.Enabled = False : tbCondicion.ForeColor = Drawing.Color.Red
        tbMora.Enabled = False : tbMora.ForeColor = Drawing.Color.Red
        tbCobrado.Enabled = False : tbCobrado.ForeColor = Drawing.Color.Red
        tbPendiente.Enabled = False : tbPendiente.ForeColor = Drawing.Color.Red
        tbComentario.Enabled = False : tbComentario.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Mantenimiento()
    End Sub

    Function Mantenimiento() As Boolean
        'Try

        Dim fecha As Date = CDate(tbFecFactura.Text)
        Using db = DbConnectionFactory.CrearConexion()
        Using tran = db.BeginTransaction()
            ' Numero definitivo: se genera aqui, en la misma transaccion, para no saltar la secuencia
            If EsNuevo Then
                tbIdFactura.Text = Class_Consultas.Secuencia(db, tran, pCompania, "COMBUSTIBLE", fecha, Class_Seccion.Usuario).ToString()
            End If

            Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Facturas_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdFactura, @FecFactura, @IdFicha, @IdChofer, @Chofer, @IdFichaOrigen, @TipFactura, @FecPago, @Condicion, @Importe, @Mora, @Cobrado, @Comentario, @Estado, @Placa, @Lavado, @IdSocioResponsable, @IdBomba, @LecturaBomba",
                    New With {.Usuario = Class_Seccion.Usuario,
                              .Programa = pPrograma,
                              .FechaUdt = DateTime.Now,
                              .IdCompania = pCompania,
                              .IdFactura = tbIdFactura.Text,
                              .FecFactura = fecha,
                              .IdFicha = uc_FichasAll.SelectedValue,
                              .IdChofer = uc_Choferes.SelectedValue,
                              .Chofer = uc_Choferes.SelectedText,
                              .IdFichaOrigen = uc_FichasAll.SelectedValue,
                              .TipFactura = tbTipFactura.Text,
                              .FecPago = CDate(tbFecPago.Text),
                              .Condicion = tbCondicion.Text,
                              .Importe = CDbl(tbImporte.Text.Replace(",", "")),
                              .Mora = CDbl(If(tbMora.Text = Nothing, "0", tbMora.Text)),
                              .Cobrado = CDbl(If(tbCobrado.Text = Nothing, "0", tbCobrado.Text.Replace(",", "").Replace("$", ""))),
                              .Comentario = tbComentario.Text,
                              .Estado = "A",
                              .Placa = "",
                              .Lavado = "N",
                              .IdSocioResponsable = If(uc_Autoriza.SelectedValue = 0, 0, CInt(uc_Autoriza.SelectedValue)),
                              .IdBomba = 0,
                              .LecturaBomba = 0}, tran)

            If iRes = 0 Then

                For Each item In ListaDetalle
                    db.Execute(
                        "EXEC sp_FacturasDetalle_insert @Usuario, @Programa, @FechaUdt, @IdCompania, @IdFactura, @FecFactura, @IdFicha, @IdParte, @Cantidad, @Precio, @Importe, @Estado",
                        New With {.Usuario = Class_Seccion.Usuario,
                                  .Programa = pPrograma,
                                  .FechaUdt = DateTime.Now,
                                  .IdCompania = pCompania,
                                  .IdFactura = tbIdFactura.Text,
                                  .FecFactura = fecha,
                                  .IdFicha = uc_FichasAll.SelectedValue,
                                  .IdParte = item.IdParte,
                                  .Cantidad = item.Cantidad,
                                  .Precio = item.Precio,
                                  .Importe = item.Importe,
                                  .Estado = "A"}, tran)

                Next
            End If
            If iRes <> 0 Then
                tran.Rollback()
                lblMensaje.Text = "Actualizacion no realizada"
                Return False
            End If

            If DrpCondicion.SelectedValue = "1" Then
                Dim pRecibo As Integer = Class_Consultas.Secuencia(db, tran, pCompania, "RECIBO", fecha, Class_Seccion.Usuario)

                Dim pRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Recibos_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdRecibo, @FecRecibo, @IdFicha, @TipPago, @Importe, @Comentario, @Estado, @IdAgencia, @IdUsuario",
                    New With {.Usuario = Class_Seccion.Usuario,
                              .Programa = pPrograma,
                              .FechaUdt = DateTime.Now,
                              .IdCompania = pCompania,
                              .IdRecibo = pRecibo,
                              .FecRecibo = fecha,
                              .IdFicha = uc_FichasAll.SelectedValue,
                              .TipPago = pTipFactura,
                              .Importe = CDbl(tbImporte.Text),
                              .Comentario = "Cobro mediane compra al contado",
                              .Estado = "A",
                              .IdAgencia = Class_Seccion.IdAgencia,
                              .IdUsuario = Class_Seccion.IdUsuario}, tran)

                If pRes <> 0 Then
                    tran.Rollback()
                    lblMensaje.Text = "Actualizacion de recibo no realizada"
                    Return False
                End If

                If pRes = 0 Then

                    db.Execute(
                            "EXEC sp_RecibosDetalle_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdRecibo, @FecRecibo, @Seq, @IdFicha, @IdFactura, @FecFactura, @Cobrado, @Estado, @TipFactura",
                            New With {.Usuario = Class_Seccion.IdUsuario,
                                      .Programa = pPrograma,
                                      .FechaUdt = DateTime.Now,
                                      .IdCompania = pCompania,
                                      .IdRecibo = pRecibo,
                                      .FecRecibo = fecha,
                                      .Seq = 1,
                                      .IdFicha = uc_FichasAll.SelectedValue,
                                      .IdFactura = CInt(tbIdFactura.Text),
                                      .FecFactura = fecha,
                                      .Cobrado = CDbl(tbImporte.Text),
                                      .Estado = "A",
                                      .TipFactura = pTipFactura}, tran)

                End If
            End If

            tran.Commit()
        End Using
        End Using

        Dim htmlBytes As Byte() = Nothing
        Impresion_Factura(htmlBytes)

        If htmlBytes IsNot Nothing Then
            Dim msg = Class_RecibosNotifica.Notificar(pCompania, tbIdFicha.Text, "Factura", CInt(tbIdFactura.Text), CDate(tbFecFactura.Text), "", CDec(tbImporte.Text.Replace(",", "")), htmlBytes)
            If msg <> "" Then
                lblMensaje.Text = "Impreso. Avisos: " & msg
                pnlMensaje.Visible = True
            End If
        End If

        refrescar()
        crearRegistro()
        tbIdFactura.Focus()
        'Catch ex As Exception
        '    lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
        '    Return False
        'End Try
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
        ListaDetalle = New List(Of FacturaDetalle)
        CargarDetalle()
        divListado.Visible = False
        divFormulario.Visible = True

        tbFecFactura.Text = Format(Today.Date, "yyyy-MM-dd")
        Dim fecha As Date = CDate(tbFecFactura.Text)
        ' Solo muestra el proximo numero; el definitivo se asigna al guardar
        tbIdFactura.Text = Class_Consultas.SecuenciaPeek(pCompania, "COMBUSTIBLE", fecha).ToString()
        tbIdFactura.ReadOnly = True
        EsNuevo = True

        tbTipFactura.Text = 2
        tbFecPago.Text = "2999-12-31"
        tbCondicion.Text = 1
        tbMora.Text = 0
        tbCobrado.Text = 0

        DrpCondicion.SelectedValue = tbCondicion.Text
        divAutoriza.Visible = False
        uc_Autoriza.SelectedValue = 0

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
            Dim item As New FacturaDetalle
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
            tbExistencia.Text = "0"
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
                        tbExistencia.Text = parte.CantExistente
                    End If
                End Using
            Catch ex As Exception
                lblMensaje.Text = ex.Message
            End Try
        End If
        tbCantidad.Focus()
    End Sub

    Private Sub Impresion_Factura(ByRef pHtmlBytes As Byte())
        Try

            Dim pComp As Integer = pCompania
            Dim pFactura As Integer = CInt(tbIdFactura.Text)
            Dim pFecha As Date = CDate(tbFecFactura.Text)
            Dim pFicha As String = uc_FichasAll.SelectedValue

            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of dtoFacturasDetalleList)("EXEC sp_FacturasDetalle_list @IdCompania, @IdFactura, @FecFactura, @IdFicha",
                                 New With {.IdCompania = pCompania, .IdFactura = pFactura, .FecFactura = pFecha, .IdFicha = pFicha}).ToList()

                'Dim fp = db.QueryFirstOrDefault(Of dtoFacturasEdit)("EXEC sp_Facturas_edit @IdCompania, @IdFactura, @FecFactura, @IdFicha",
                '                 New With {.IdCompania = pCompania, .IdFactura = pFactura, .FecFactura = pFecha, .IdFicha = pFicha})

                Dim fp = db.QueryFirstOrDefault(Of dtoFacturasEdit)("EXEC sp_Facturas_edit @IdCompania, @IdFactura, @FecFactura",
                                 New With {.IdCompania = pCompania, .IdFactura = pFactura, .FecFactura = pFecha})

                If fp IsNot Nothing AndAlso String.IsNullOrEmpty(fp.Chofer) Then
                    fp.Chofer = uc_Choferes.SelectedText
                End If
                Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                 New With {.IdCompania = pComp, .IdFicha = uc_FichasAll.SelectedValue})
                Dim comp = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_edit @IdCompania",
                                                 New With {.IdCompania = pComp})

                ' La impresion ESC/POS directa (Class_POSPrint.PrintFactura) no funciona
                ' desde Azure: el servidor no tiene acceso a la impresora del usuario.
                ' En su lugar se abre el mismo ticket, ya generado como HTML, en una
                ' pestana nueva del navegador para que se imprima desde ahi.
                Dim html = Class_POSPrint.GenerarFacturaHtml(fp, fic, q, "FACTURA PARTES", letra:="Original", compania:=comp)
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

                html = Class_POSPrint.GenerarFacturaHtml(fp, fic, q, "FACTURA PARTES", letra:="Copia", compania:=comp)
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

            End Using

        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Impresion_Factura. Error: " & ex.Message & " " & tbIdFactura.Text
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

    Private Property ListaDetalle As List(Of FacturaDetalle)
        Get
            If ViewState("ListaDetalle") Is Nothing Then
                ViewState("ListaDetalle") = New List(Of FacturaDetalle)
            End If
            Return CType(ViewState("ListaDetalle"), List(Of FacturaDetalle))
        End Get
        Set(value As List(Of FacturaDetalle))
            ViewState("ListaDetalle") = value
        End Set
    End Property

    Private Sub CargarDetalle()
        rpt_FacturasDetalle.DataSource = ListaDetalle
        rpt_FacturasDetalle.DataBind()
        CalcularTotal()
    End Sub

    Private Sub CalcularTotal()
        Dim total As Decimal = 0
        If ListaDetalle.Count > 0 Then
            total = ListaDetalle.Sum(Function(x) x.Importe)
        End If
        tbImporte.Text = total.ToString("N2")
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Protected Function DescChofer(ByVal pIdChofer As Object, ByVal pChofer As Object, ByVal pApodo As Object) As String
        If pIdChofer Is Nothing OrElse pIdChofer.ToString() = "0" Then
            Return If(pChofer Is Nothing, "", pChofer.ToString())
        Else
            Return If(pApodo Is Nothing, "", pApodo.ToString())
        End If
    End Function

    Protected Function DescCondicion(ByVal pCondicion As Object) As String
        If pCondicion Is Nothing Then Return ""
        Select Case pCondicion.ToString()
            Case "1"
                Return "Contado"
            Case "2"
                Return "Credito"
            Case Else
                Return ""
        End Select
    End Function

    Private Sub DrpCondicion_SelectedIndexChanged(sender As Object, e As EventArgs) Handles DrpCondicion.SelectedIndexChanged
        tbCondicion.Text = DrpCondicion.SelectedValue
        If DrpCondicion.SelectedValue = "2" Then
            divAutoriza.Visible = True
        Else
            divAutoriza.Visible = False
        End If
    End Sub

End Class
