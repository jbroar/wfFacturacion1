Imports Dapper
Imports System.Linq

Partial Class en_EnviosRec
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "en_EnviosRec.aspx"
    Dim pCompania As Integer

    ' Se recuerda entre postbacks si el envio seleccionado esta pendiente de pago.
    Private Property PagoPendiente As Boolean
        Get
            Return CBool(If(ViewState("PagoPendiente"), False))
        End Get
        Set(value As Boolean)
            ViewState("PagoPendiente") = value
        End Set
    End Property

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            refrescar()
        End If

        lblMensaje.Text = Nothing

    End Sub

    Private Sub refrescar()

        Try
            Using db = DbConnectionFactory.CrearConexion()
                ' Solo envios activos Recibidos (3) en destino (en_Recepcion.aspx); al entregarse pasan a 4.
                Dim pList = db.Query(Of DtoEnvioFacList)("EXEC sp_env_Facturas_List @IdCompania, @IdFactura",
                                     New With {.IdCompania = pCompania, .IdFactura = 0}).
                                     Where(Function(x) x.Estado = "A" AndAlso x.EstadoEnvio = 3).ToList()
                rptct_EnviosFac.DataSource = pList
                rptct_EnviosFac.DataBind()
            End Using

            mLimpiarCampos()

            divListado.Visible = True
            divFormulario.Visible = False
            pnlMensaje.Visible = False

            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnEditar.Visible = False
            btnGuardar.Visible = False
            btnActivar.Visible = False
            btnInactivar.Visible = False
            btnPagar.Visible = False

        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try

    End Sub

    Function mSelecciona(ByVal pIdEnvioFac As Integer) As Boolean

        Dim okey As Boolean = True
        Try
            btnEditar.Visible = True
            btnListar.Enabled = True
            NoDisponibles()

            Dim dat As DtoEnvioFacList
            Using db = DbConnectionFactory.CrearConexion()
                dat = db.Query(Of DtoEnvioFacList)("EXEC sp_env_Facturas_List @IdCompania, @IdFactura",
                                New With {.IdCompania = pCompania, .IdFactura = pIdEnvioFac}).FirstOrDefault()
            End Using

            If dat Is Nothing Then
                lblMensaje.Text = "El envío no fue encontrado."
                Return False
            End If

            ' Se esta creando el recibo de ENTREGA para este envio (todavia no tiene IdRecibo propio).
            tbIdEnvioRec.Text = "0"
            tbIdEnvioFac.Text = dat.IdFactura
            ' tbNumRecibo conserva la secuencia asignada en mLimpiarCampos (refrescar).
            tbIdParada.Text = dat.IdAgenciaDestino
            tbHora.Text = Format(Now, "HH:mm")

            ' Se precargan como sugerencia los datos del receptor anticipado al momento del envio;
            ' quien despacha la entrega puede corregirlos si la persona que retira es otra.
            tbRecibe.Text = dat.QuienRecibe
            tbCedula.Text = ClsFunciones.EditarCedula(dat.CedulaRecibe)
            tbTelRecibe.Text = dat.TelRecibe
            tbDespacha.Text = Nothing
            ' Si el envio no fue pagado al despacharlo, se cobra a la entrega.
            If dat.Pagado Then
                tbCobrado.Text = "0.00"
                lblPagoEntrega.Text = "ENVIO YA PAGADO - no hay cobro"
                lblPagoEntrega.ForeColor = Drawing.Color.Green
            Else
                tbCobrado.Text = If(dat.Importe, 0D).ToString("F2")
                lblPagoEntrega.Text = "PAGO A LA ENTREGA - cobrar RD$ " & If(dat.Importe, 0D).ToString("N2")
                lblPagoEntrega.ForeColor = Drawing.Color.Red
            End If
            tbComentario.Text = Nothing
            tbEstado.Text = "A"
            PagoPendiente = Not dat.Pagado

            lblEstado.Font.Size = 10
            lblEstado.Text = "(NUEVO RECIBO)"
            lblEstado.ForeColor = Drawing.Color.Blue

            btnActivar.Visible = False
            btnInactivar.Visible = False

        Catch ex As Exception
            lblMensaje.Text = ex.Message
            okey = False
        End Try

        Return okey

    End Function

    Protected Sub rptct_EnviosfacRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptct_EnviosFac.ItemCommand

        Dim pIdEnvioFac As Integer = CInt(ClsFunciones.ValidarCadena(e.CommandArgument))

        If e.CommandName = "select" Then

            mSelecciona(pIdEnvioFac)
            NoDisponibles()

            divListado.Visible = False
            divFormulario.Visible = True

            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnEditar.Visible = False
            btnGuardar.Visible = True
            Disponibles()
            AjustarBotonesPago()

        End If

    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_env_Recibos_Est @IdRecibo, @Estado",
                       New With {.IdRecibo = CInt(tbIdEnvioRec.Text), .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_env_Recibos_Est @IdRecibo, @Estado",
                       New With {.IdRecibo = CInt(tbIdEnvioRec.Text), .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()

        Dim Modulo As String = "ENVIOREC"
        tbFecRecibo.Text = Format(Today.Date, "yyyy-MM-dd")
        Dim fecha As Date = CDate(tbFecRecibo.Text)
        ' Solo muestra el proximo numero; el definitivo se asigna al guardar (dentro de la transaccion)
        tbNumRecibo.Text = Class_Consultas.SecuenciaPeek(pCompania, Modulo, fecha).ToString()

        tbIdEnvioRec.Text = Nothing
        tbFecRecibo.ReadOnly = True
        tbIdEnvioFac.Text = Nothing

        tbIdParada.Text = Nothing
        tbHora.Text = Nothing
        tbRecibe.Text = Nothing
        tbCedula.Text = Nothing
        tbTelRecibe.Text = Nothing
        tbDespacha.Text = Nothing
        tbCobrado.Text = Nothing
        tbComentario.Text = Nothing
        tbEstado.Text = Nothing

    End Sub

    Sub Disponibles()

        tbNumRecibo.Enabled = True
        tbIdParada.Enabled = True
        tbHora.Enabled = True
        tbRecibe.Enabled = True
        tbCedula.Enabled = True
        tbTelRecibe.Enabled = True
        tbDespacha.Enabled = True
        tbCobrado.Enabled = True
        tbComentario.Enabled = True

    End Sub

    Sub NoDisponibles()

        tbNumRecibo.Enabled = False
        tbIdParada.Enabled = False
        tbHora.Enabled = False
        tbRecibe.Enabled = False
        tbCedula.Enabled = False
        tbTelRecibe.Enabled = False
        tbDespacha.Enabled = False
        tbCobrado.Enabled = False
        tbComentario.Enabled = False

    End Sub

    ' Con pago pendiente solo se muestra APLICAR PAGO; la entrega sin pago no se permite.
    Private Sub AjustarBotonesPago()
        btnGuardar.Visible = Not PagoPendiente
        btnPagar.Visible = PagoPendiente
    End Sub

    ' Lee el estado de pago real del envio en la BD (no se confia en lo que llega del formulario).
    Private Function EnvioPendienteDePago() As Boolean
        Using db = DbConnectionFactory.CrearConexion()
            Dim envio = db.QueryFirstOrDefault(Of DtoEnvioFacList)("EXEC sp_env_Facturas_List @IdCompania, @IdFactura",
                             New With {.IdCompania = pCompania, .IdFactura = CInt(tbIdEnvioFac.Text)})
            If envio Is Nothing Then Return True
            If Not envio.Pagado Then
                tbCobrado.Text = If(envio.Importe, 0D).ToString("F2")
            End If
            Return Not envio.Pagado
        End Using
    End Function

    ' Aplica el pago del envio pendiente y, al pagarse, genera el recibo de entrega
    ' (sp_env_Recibos_Mant marca Pagado = 1 y EstadoEnvio = 4 cuando @Cobrado > 0).
    Protected Sub btnPagar_Click(sender As Object, e As EventArgs) Handles btnPagar.Click
        Try
            If Not EnvioPendienteDePago() Then
                lblMensaje.Text = "El envio ya esta pagado; use la opcion de entrega."
                Return
            End If
            If CDec(If(tbCobrado.Text = "", "0", tbCobrado.Text)) <= 0 Then
                lblMensaje.Text = "El monto a cobrar debe ser mayor que cero."
                Return
            End If

            If Mantenimiento(tbNumRecibo.Text) Then
                Impresion_Entrega()
                refrescar()
            End If
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/btnPagar. Error: " & ex.Message
        End Try
    End Sub

    Protected Sub btnGuardar_Click1(sender As Object, e As EventArgs) Handles btnGuardar.Click

        If EnvioPendienteDePago() Then
            PagoPendiente = True
            AjustarBotonesPago()
            lblMensaje.Text = "El envio esta pendiente de pago; aplique el pago antes de generar el recibo de entrega."
            Return
        End If

        Dim pIdRecibo As Integer = 0
        If Mantenimiento(pIdRecibo) Then
            Impresion_Entrega()
            refrescar()
        End If

        tbIdEnvioRec.Focus()

    End Sub

    Private Sub Impresion_Entrega()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim envio = db.QueryFirstOrDefault(Of DtoEnvioFacList)("EXEC sp_env_Facturas_List @IdCompania, @IdFactura",
                                 New With {.IdCompania = pCompania, .IdFactura = CInt(tbIdEnvioFac.Text)})
                Dim comp = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_edit @IdCompania",
                                 New With {.IdCompania = pCompania})
                If envio Is Nothing Then Return

                Dim pNum As Integer = CInt(If(tbNumRecibo.Text = "", "0", tbNumRecibo.Text))
                Dim pFec As Date = CDate(tbFecRecibo.Text)
                Dim pCobrado As Decimal = CDec(If(tbCobrado.Text = "", "0", tbCobrado.Text))

                Dim html = Class_POSPrint.GenerarEntregaHtml(envio, pNum, pFec, tbHora.Text, tbRecibe.Text, tbCedula.Text,
                                                             tbDespacha.Text, pCobrado, "RECIBO DE ENTREGA", letra:="Original", compania:=comp)
                Class_POSPrint.AbrirParaImprimir(Me, html)

                html = Class_POSPrint.GenerarEntregaHtml(envio, pNum, pFec, tbHora.Text, tbRecibe.Text, tbCedula.Text,
                                                         tbDespacha.Text, pCobrado, "RECIBO DE ENTREGA", letra:="Copia", compania:=comp)
                Class_POSPrint.AbrirParaImprimir(Me, html)
            End Using
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Impresion_Entrega. Error: " & ex.Message
        End Try
    End Sub

    Function Mantenimiento(ByRef pIdRecibo As Integer) As Boolean

        If String.IsNullOrWhiteSpace(tbRecibe.Text) Then
            lblMensaje.Text = "Quien recibe es obligatorio."
            Return False
        End If
        If String.IsNullOrWhiteSpace(tbDespacha.Text) Then
            lblMensaje.Text = "Quien despacha es obligatorio."
            Return False
        End If

        Try
            Dim pIdEnvioFac As Integer = CInt(tbIdEnvioFac.Text)
            Using db = DbConnectionFactory.CrearConexion()
                Using tran = db.BeginTransaction()
                ' Numero definitivo: se genera aqui, en la misma transaccion, para no saltar la secuencia
                If CInt(If(tbIdEnvioRec.Text = "", "0", tbIdEnvioRec.Text)) = 0 Then
                    tbNumRecibo.Text = Class_Consultas.Secuencia(db, tran, pCompania, "ENVIOREC", CDate(tbFecRecibo.Text), Class_Seccion.Usuario).ToString()
                End If

                pIdRecibo = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_env_Recibos_Mant @IdRecibo, @NumRecibo, @FecRecibo, @IdEnvioFac, @IdAgencia, @Hora, @Recibe, @Cedula, @TelRecibe, @Despacha, @Cobrado, @Comentario, @Estado, @IdUsuario",
                    New With {.IdRecibo = CInt(If(tbIdEnvioRec.Text = "", "0", tbIdEnvioRec.Text)),
                              .NumRecibo = CInt(If(tbNumRecibo.Text = "", "0", tbNumRecibo.Text)),
                              .FecRecibo = CDate(tbFecRecibo.Text),
                              .IdEnvioFac = pIdEnvioFac,
                              .IdAgencia = CInt(If(tbIdParada.Text = "", "0", tbIdParada.Text)),
                              .Hora = tbHora.Text,
                              .Recibe = tbRecibe.Text,
                              .Cedula = ClsFunciones.LimpiarDocumento(tbCedula.Text),
                              .TelRecibe = tbTelRecibe.Text,
                              .Despacha = tbDespacha.Text,
                              .Cobrado = CDec(If(tbCobrado.Text = "", "0", tbCobrado.Text)),
                              .Comentario = tbComentario.Text,
                              .Estado = "A",
                              .IdUsuario = Class_Seccion.IdUsuario}, tran)
                tran.Commit()
                End Using

                Dim pEnvio = db.Query(Of DtoEnvioFacList)("EXEC sp_env_Facturas_List @IdCompania, @IdFactura",
                                      New With {.IdCompania = pCompania, .IdFactura = pIdEnvioFac}).FirstOrDefault()

                Dim pMensajeReceptor As String =
                    "Tu envío #" & pEnvio.NumFactura & " fue entregado a " & tbRecibe.Text & "." & vbCrLf &
                    "Gracias por confiar en nosotros."
                If Not String.IsNullOrWhiteSpace(tbTelRecibe.Text) Then
                    Class_RecibosNotifica.EnviarWhatsApp(tbTelRecibe.Text, pMensajeReceptor, Nothing, Nothing)
                End If

                If pEnvio IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(pEnvio.TelEnvia) Then
                    Dim pMensajeRemitente As String =
                        "Tu envío #" & pEnvio.NumFactura & " fue entregado a " & tbRecibe.Text &
                        " el " & Format(CDate(tbFecRecibo.Text), "dd/MM/yyyy") & " " & tbHora.Text & "."
                    Class_RecibosNotifica.EnviarWhatsApp(pEnvio.TelEnvia, pMensajeRemitente, Nothing, Nothing)
                End If
            End Using

            Return True

        Catch ex As Exception
            lblMensaje.Text = "Error al registrar la entrega. (" & ex.Message & ")"
            Return False
        End Try

    End Function

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click

        refrescar()

    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click

        refrescar()

    End Sub

    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click

        pnlMensaje.Visible = False

        btnCrear.Enabled = True
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True

        Disponibles()
        AjustarBotonesPago()

    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender

        pnlMensaje.Visible = lblMensaje.Text <> Nothing

    End Sub

End Class
