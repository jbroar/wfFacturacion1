Imports Dapper

Partial Public Class fc_Facturas_Combustibles
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "Facturas_Combustibles.aspx"
    Dim pTipFactura As Integer = 1
    Dim pParte As String = "1001"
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
            refrescar()
        End If
        lblMensaje.Text = Nothing
    End Sub

    Private Sub refrescar()
        Try
            If tbFecFactura.Text = Nothing Or tbFecFactura.Text = " " Then
                tbFecFactura.Text = Today.ToString("yyyy-MM-dd")
            End If

            Dim fecha As Date = CDate(tbFecFactura.Text) '.ToString("dd/MM/yyyy")

            Using db = DbConnectionFactory.CrearConexion()
                Dim Pad = db.Query(Of dtoFacturasRegistro)("EXEC sp_Facturas_registro @IdCompania, @FecFactura, @TipFactura",
                                   New With {.IdCompania = pCompania, .FecFactura = fecha, .TipFactura = pTipFactura}).ToList()
                rpt_facturas.DataSource = Pad
                rpt_facturas.DataBind()
            End Using

            mLimpiarCampos()
            pnlMensaje.Visible = False
            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnActivar.Visible = False
            btnInactivar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registos no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub tbFecFactura_TextChanged(sender As Object, e As EventArgs) Handles tbFecFactura.TextChanged
        refrescar()
    End Sub

    Protected Sub rpt_facturas_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_facturas.ItemCommand
        Dim a As Integer = 1
        If e.CommandName = "select" Then
            Dim commandArgs() As String = e.CommandArgument.ToString().Split(New Char() {","c})
            Dim pIdFactura As Integer = CInt(commandArgs(0))
            Dim pFecFactura As Date = CDate(commandArgs(1))
            Dim pFicha As String = commandArgs(2)
            mSelecciona(pIdFactura, pFecFactura, pFicha)
            btnCrear.Enabled = True
            btnListar.Enabled = True
        End If
    End Sub

    Function mSelecciona(ByVal pIdFactura As Integer, ByVal pFecFactura As Date, ByVal pFicha As String) As Boolean
        Try

            Using db = DbConnectionFactory.CrearConexion()
                'Dim dat = db.QueryFirstOrDefault(Of dtoFacturasEdit)("EXEC sp_Facturas_edit @IdCompania, @IdFactura, @FecFactura, @IdFicha",
                '                                 New With {.IdCompania = pCompania,
                '                                           .IdFactura = pIdFactura,
                '                                           .FecFactura = pFecFactura,
                '                                           .IdFicha = pFicha})
                Dim dat = db.QueryFirstOrDefault(Of dtoFacturasEdit)("EXEC sp_Facturas_edit @IdCompania, @IdFactura, @FecFactura",
                                                 New With {.IdCompania = pCompania,
                                                           .IdFactura = pIdFactura,
                                                           .FecFactura = pFecFactura})
                Dim datd = db.QueryFirstOrDefault(Of dtoFacturasDetalleEdit)("EXEC sp_FacturasDetalle_edit @IdCompania, @IdFactura, @FecFactura, @IdFicha, @IdParte",
                                                  New With {.IdCompania = pCompania,
                                                            .IdFactura = pIdFactura,
                                                            .FecFactura = pFecFactura,
                                                            .IdFicha = pFicha,
                                                            .IdParte = pParte})

                If dat IsNot Nothing Then
                    EsNuevo = False
                    tbidFactura.ReadOnly = False
                    tbidFactura.Text = dat.IdFactura
                    tbFecFactura.Text = (pFecFactura).ToString("yyyy-MM-dd")
                    uc_FichasAll.SelectedValue = dat.IdFicha
                    uc_Choferes.SelectedValue = dat.IdChofer
                    tbImporte.Text = dat.Importe
                    uc_Autoriza.SelectedValue = dat.IdSocioResponsable
                    tbComentario.Text = dat.Comentario
                    lblEstado.Text = dat.DescEstado
                    DrpCondicion.SelectedValue = dat.Condicion
                End If

                If datd IsNot Nothing Then
                    tbCantidad.Text = datd.Cantidad
                    tbPrecio.Text = datd.Precio
                End If

                If dat IsNot Nothing Then
                    If (CDate(tbFecFactura.Text) < Today.AddDays(-1)) Or (dat.Importe = dat.Cobrado) Then
                        lblEstado.ForeColor = Drawing.Color.Red
                        btnActivar.Visible = False
                        btnInactivar.Visible = False
                        NoDisponibles()
                    ElseIf dat.Estado = "I" Then
                        lblEstado.ForeColor = Drawing.Color.Red
                        btnActivar.Visible = True
                        btnInactivar.Visible = False
                        NoDisponibles()
                    ElseIf dat.Estado = "A" Then
                        lblEstado.ForeColor = Drawing.Color.Blue
                        btnActivar.Visible = False
                        btnInactivar.Visible = True
                        Disponibles()
                    Else
                        btnActivar.Visible = False
                        btnInactivar.Visible = False
                    End If
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Facturas_est @IdCompania, @IdFactura, @FecFactura, @IdFicha, @Estado",
                       New With {.IdCompania = pCompania, .IdFactura = tbidFactura.Text,
                                 .FecFactura = CDate(tbFecFactura.Text), .IdFicha = uc_FichasAll.SelectedValue, .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Facturas_est @IdCompania, @IdFactura, @FecFactura, @IdFicha, @Estado",
                       New With {.IdCompania = pCompania, .IdFactura = tbidFactura.Text,
                                 .FecFactura = CDate(tbFecFactura.Text), .IdFicha = uc_FichasAll.SelectedValue, .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()
        EsNuevo = False
        tbidFactura.ReadOnly = False
        tbidFactura.Text = Nothing
        tbCantidad.Text = Nothing
        tbPrecio.Text = Nothing
        tbImporte.Text = Nothing
        tbComentario.Text = Nothing

        uc_FichasAll.SelectedValue = "0"
        uc_Choferes.SelectedValue = 0
        uc_Autoriza.SelectedValue = "0"

    End Sub

    Sub Disponibles()
        tbidFactura.Enabled = True : tbidFactura.ForeColor = Drawing.Color.Blue
        tbFecFactura.Enabled = True : tbFecFactura.ForeColor = Drawing.Color.Blue
        tbImporte.Enabled = True : tbImporte.ForeColor = Drawing.Color.Blue
        tbCantidad.Enabled = True : tbCantidad.ForeColor = Drawing.Color.Blue
        tbPrecio.Enabled = True : tbPrecio.ForeColor = Drawing.Color.Blue
        tbComentario.Enabled = True : tbComentario.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbidFactura.Enabled = False : tbidFactura.ForeColor = Drawing.Color.Red
        tbImporte.ForeColor = Drawing.Color.Red
        tbCantidad.Enabled = False : tbCantidad.ForeColor = Drawing.Color.Red
        tbPrecio.Enabled = False : tbPrecio.ForeColor = Drawing.Color.Red
        tbComentario.Enabled = False : tbComentario.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Not EsNuevo Then
            Dim nroTmp As Integer
            If Not Integer.TryParse(tbidFactura.Text, nroTmp) OrElse nroTmp <= 0 Then
                lblMensaje.Text = "numero de factura debe ser mayor que 0"
                tbidFactura.Focus()
                Return
            End If
        End If
        If tbFecFactura.Text = "" Or tbFecFactura.Text = Nothing Then
            lblMensaje.Text = "Fecha incorrecta"
            tbFecFactura.Focus()
            Return
        End If

        Dim monto As Double
        If Not Double.TryParse(tbImporte.Text, monto) Then
            lblMensaje.Text = "Monto inválido"
            tbImporte.Focus()
            Return
        End If

        If uc_FichasAll.SelectedValue = "0" Then
            lblMensaje.Text = "Ficha Incorrecto"
            uc_FichasAll.Focus()
            Return
        End If
        If uc_Choferes.SelectedValue = 0 Then
            lblMensaje.Text = "Nombre o apodo del chofer incorrecto"
            uc_Choferes.Focus()
            Return
        End If
        If uc_Autoriza.SelectedValue = 0 And DrpCondicion.SelectedValue = "2" Then
            lblMensaje.Text = "Nombre del autorizador obligatorio"
            uc_Choferes.Focus()
            Return
        End If
        If DrpCondicion.SelectedValue = "0" Or DrpCondicion.SelectedValue = "" Then
            lblMensaje.Text = "Debe seleccionar la condicion"
            DrpCondicion.Focus()
            Return
        End If

        Mantenimiento()
    End Sub
    Function Mantenimiento() As Boolean
        Try

            Dim fecha As Date = CDate(tbFecFactura.Text)

            Using db = DbConnectionFactory.CrearConexion()
            Using tran = db.BeginTransaction()
                ' Numero definitivo: se genera aqui, en la misma transaccion, para no saltar la secuencia
                If EsNuevo Then
                    tbidFactura.Text = Class_Consultas.Secuencia(db, tran, pCompania, "COMBUSTIBLE", fecha, Class_Seccion.Usuario).ToString()
                End If

                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_Facturas_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdFactura, @FecFactura, @IdFicha, @IdChofer, @Chofer, @IdFichaOrigen, @TipFactura, @FecPago, @Condicion, @Importe, @mora, @cobrado, @Comentario, @Estado, @placa, @lavado, @IdSocioResponsable, @IdBomba, @LecturaBomba",
                        New With {.usuario = Class_Seccion.Usuario,
                                  .Programa = pPrograma,
                                  .FechaUdt = DateTime.Now,
                                  .IdCompania = pCompania,
                                  .IdFactura = tbidFactura.Text,
                                  .FecFactura = CDate(tbFecFactura.Text),
                                  .IdFicha = uc_FichasAll.SelectedValue,
                                  .IdChofer = uc_Choferes.SelectedValue,
                                  .Chofer = uc_Choferes.SelectedText,
                                  .IdFichaOrigen = uc_FichasAll.SelectedValue,
                                  .TipFactura = pTipFactura,
                                  .FecPago = ClsFunciones.fFecNula,
                                  .Condicion = CInt(DrpCondicion.SelectedValue),
                                  .Importe = CDbl(tbImporte.Text),
                                  .mora = 0,
                                  .cobrado = 0,
                                  .Comentario = tbComentario.Text,
                                  .Estado = "A",
                                  .placa = "",
                                  .lavado = "S",
                                  .IdSocioResponsable = If(uc_Autoriza.SelectedValue = 0, 0, CInt(uc_Autoriza.SelectedValue)),
                                  .IdBomba = 1,
                                  .LecturaBomba = If(tbLecturaBomba.Text = Nothing OrElse tbLecturaBomba.Text.Trim() = "", CType(DBNull.Value, Object), CDbl(tbLecturaBomba.Text))
                                 }, tran
                            )
                '                              .IdSocioResponsable = If(uc_Autoriza.SelectedValue = 0, CType(DBNull.Value, Object), CInt(uc_Autoriza.SelectedValue)),

                If iRes = 0 Then
                    iRes = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_FacturasDetalle_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdFactura, @FecFactura, @IdFicha, @IdParte, @Cantidad, @Precio, @Importe, @Estado",
                        New With {.usuario = Class_Seccion.Usuario,
                                  .Programa = pPrograma,
                                  .FechaUdt = DateTime.Now,
                                  .IdCompania = pCompania,
                                  .IdFactura = CInt(tbidFactura.Text),
                                  .FecFactura = CDate(tbFecFactura.Text),
                                  .IdFicha = uc_FichasAll.SelectedValue,
                                  .IdParte = pParte,
                                  .Cantidad = CInt(tbCantidad.Text),
                                  .Precio = CDbl(tbPrecio.Text),
                                  .Importe = CDbl(tbImporte.Text),
                                  .Estado = "A"
                                 }, tran
                        )
                End If

                If iRes <> 0 Then
                    tran.Rollback()
                    lblMensaje.Text = "Actualizacion factura no realizada"
                    Return False
                End If
                If DrpCondicion.SelectedValue = "1" Then
                    'Using db = DbConnectionFactory.CrearConexion()
                    'Dim pRec As Integer = db.ExecuteScalar(Of Integer)(
                    '                      "EXEC sp_FacturaSecuenciaMensual_next @IdCompania, @Modulo, @FechaRecibo, @Usuario",
                    '                      New With {.IdCompania = pCompania, .Modulo = Modulo, .FechaRecibo = fecha1, .Usuario = User})
                    'pRecibo = pRec
                    'End Using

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
                                New With {.Usuario = Class_Seccion.Usuario,
                                          .Programa = pPrograma,
                                          .FechaUdt = DateTime.Now,
                                          .IdCompania = pCompania,
                                          .IdRecibo = pRecibo,
                                          .FecRecibo = fecha,
                                          .Seq = 1,
                                          .IdFicha = uc_FichasAll.SelectedValue,
                                          .IdFactura = CInt(tbidFactura.Text),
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
                Dim msg = Class_RecibosNotifica.Notificar(pCompania, uc_FichasAll.SelectedValue, "Factura", CInt(tbidFactura.Text), CDate(tbFecFactura.Text), "", CDec(tbImporte.Text), htmlBytes)
                If msg <> "" Then
                    lblMensaje.Text = "Impreso. Avisos: " & msg
                    pnlMensaje.Visible = True
                End If
            End If

            mLimpiarCampos()

            refrescar()
            crearRegistro()
            tbidFactura.Focus()

        Catch ex As Exception
            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
            Return False
        End Try
        Return True

    End Function

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Private Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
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
        Dim Modulo As String = "COMBUSTIBLE"
        Dim fecha As Date = CDate(tbFecFactura.Text)

        ' Solo muestra el proximo numero; el definitivo se asigna al guardar
        tbidFactura.Text = Class_Consultas.SecuenciaPeek(pCompania, Modulo, fecha).ToString()
        tbidFactura.ReadOnly = True
        EsNuevo = True

        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True
        btnCrear.Enabled = True
        btnListar.Enabled = True
        btnGuardar.Visible = True
    End Sub

    Private Sub tbCantidad_TextChanged(sender As Object, e As EventArgs) Handles tbCantidad.TextChanged, tbPrecio.TextChanged
        If tbCantidad.Text = Nothing Then tbCantidad.Text = 0
        If tbPrecio.Text = Nothing Then tbPrecio.Text = 0
        tbImporte.Text = (CDbl(tbCantidad.Text) * CDbl(tbPrecio.Text)).ToString("n")
    End Sub

    Private Sub Impresion_Factura(ByRef pHtmlBytes As Byte())
        Try
            Dim pFactura As Integer = CInt(tbidFactura.Text)
            Dim pFecha As Date = CDate(tbFecFactura.Text)
            Dim pFicha As String = uc_FichasAll.SelectedValue

            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of dtoFacturasDetalleList)("EXEC sp_FacturasDetalle_list @IdCompania, @IdFactura, @FecFactura, @IdFicha",
                                 New With {.IdCompania = pCompania, .IdFactura = pFactura, .FecFactura = pFecha, .IdFicha = pFicha}).ToList()

                ''Dim fp = db.QueryFirstOrDefault(Of dtoFacturasEdit)("EXEC sp_Facturas_edit @IdCompania, @IdFactura, @FecFactura, @IdFicha",
                ''                 New With {.IdCompania = pCompania, .IdFactura = pFactura, .FecFactura = pFecha, .IdFicha = pFicha})

                Dim fp = db.QueryFirstOrDefault(Of dtoFacturasEdit)("EXEC sp_Facturas_edit @IdCompania, @IdFactura, @FecFactura",
                                 New With {.IdCompania = pCompania, .IdFactura = pFactura, .FecFactura = pFecha})

                If fp IsNot Nothing AndAlso String.IsNullOrEmpty(fp.Chofer) Then
                    fp.Chofer = uc_Choferes.SelectedText
                End If
                Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                 New With {.IdCompania = pCompania, .IdFicha = uc_FichasAll.SelectedValue})
                Dim comp = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_edit @IdCompania",
                                                 New With {.IdCompania = pCompania})

                ' La impresion ESC/POS directa (Class_POSPrint.PrintFactura) no funciona desde Azure: el servidor no tiene acceso a la impresora del usuario.
                ' En su lugar se abre el mismo ticket, ya generado como HTML, en una pestana nueva del navegador para que se imprima desde ahi.
                Dim html = Class_POSPrint.GenerarFacturaHtml(fp, fic, q, "FACTURA COMBUSTIBLES", letra:="Original", compania:=comp)
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

                Dim html_Copia = Class_POSPrint.GenerarFacturaHtml(fp, fic, q, "FACTURA COMBUSTIBLES", letra:="Copia", compania:=comp)
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html_Copia)
                Class_POSPrint.AbrirParaImprimir(Me, html_Copia)

            End Using

        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Impresion_Factura. Error: " & ex.Message & " " & tbidFactura.Text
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

    Private Sub DrpCondicion_TextChanged(sender As Object, e As EventArgs) Handles DrpCondicion.TextChanged

        If DrpCondicion.SelectedValue = "2" Then
            divAutoriza.Visible = True
        Else
            divAutoriza.Visible = False
        End If

    End Sub

    Private Sub DrpCondicion_SelectedIndexChanged(sender As Object, e As EventArgs) Handles DrpCondicion.SelectedIndexChanged
        If DrpCondicion.SelectedValue = "2" Then
            divAutoriza.Visible = True
        Else
            divAutoriza.Visible = False
        End If
    End Sub
End Class
