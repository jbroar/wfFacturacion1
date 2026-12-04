Imports Dapper
Imports System.Linq

Partial Class en_EnviosFac
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "en_EnviosFac.aspx"
    Dim pCompania As Integer
    Dim TipFactura As Integer = 6

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then

            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then

        End If

        If Not Page.IsPostBack Then
            refrescar()
        End If

        lblMensaje.Text = Nothing

    End Sub

    Private Sub refrescar()

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim pList = db.Query(Of DtoEnvioFacList)("EXEC sp_env_Facturas_List @IdCompania, @IdFactura",
                                     New With {.IdCompania = pCompania, .IdFactura = 0}).ToList()
                rptct_EnviosFac.DataSource = pList.Where(Function(x) x.EstadoEnvio = 1).ToList()
                rptct_EnviosFac.DataBind()
                rptct_Envios.DataSource = pList.Where(Function(x) x.EstadoEnvio <> 1).ToList()
                rptct_Envios.DataBind()
            End Using

            mLimpiarCampos()
            tbFecFactura.Text = Format(Today.Date, "yyyy-MM-dd")
            tbTipFactura.Text = TipFactura

            divListado.Visible = True
            divFormulario.Visible = False
            pnlMensaje.Visible = False

            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnEditar.Visible = False
            btnGuardar.Visible = False
            btnActivar.Visible = False
            btnInactivar.Visible = False

        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try

    End Sub

    Function mSelecciona(ByVal pIdFactura As Integer) As Boolean

        Dim okey As Boolean = True
        Try
            btnEditar.Visible = True
            btnListar.Enabled = True
            NoDisponibles()

            Dim dat As DtoEnvioFacList
            Using db = DbConnectionFactory.CrearConexion()
                dat = db.Query(Of DtoEnvioFacList)("EXEC sp_env_Facturas_List @IdCompania, @IdFactura",
                                New With {.IdCompania = pCompania, .IdFactura = pIdFactura}).FirstOrDefault()
            End Using

            If dat Is Nothing Then
                lblMensaje.Text = "El envío no fue encontrado."
                Return False
            End If

            tbIdEnvioFac.Text = dat.IdFactura
            tbNumFactura.Text = dat.NumFactura
            tbFecFactura.Text = Format(dat.FecFactura, "yyyy-MM-dd")

            tbImporte.Text = dat.Importe
            tbIdAgencia.Text = dat.IdAgencia
            tbIdAgenciaDestino.Text = dat.IdAgenciaDestino
            tbQuienEnvia.Text = dat.QuienEnvia
            tbTelEnvia.Text = dat.TelEnvia
            tbCedula.Text = ClsFunciones.EditarCedula(dat.Cedula)
            chkPagado.Checked = dat.Pagado
            tbQuienRecibe.Text = dat.QuienRecibe
            tbCedulaRecibe.Text = ClsFunciones.EditarCedula(dat.CedulaRecibe)
            tbTelRecibe.Text = dat.TelRecibe
            lblEstado.Font.Size = 10
            lblEstado.Text = dat.DescEstado

            tbTipFactura.Text = dat.TipFactura
            tbComentario.Text = dat.Comentario
            tbEstado.Text = dat.Estado

            uc_Agencias.SelectedValue = If(dat.IdAgencia, 0)
            uc_AgenciaDestino.SelectedValue = If(dat.IdAgenciaDestino, 0)
            uc_EstadoEnvio.SelectedValue = dat.EstadoEnvio
            uc_EstadoEnvio.Enabled = False
            ViewState("EnvioBloqueado") = (dat.EstadoEnvio <> 1)

            If dat.Estado = "I" Then
                lblEstado.ForeColor = Drawing.Color.Red
                btnActivar.Visible = True
                btnInactivar.Visible = False

            ElseIf dat.Estado = "A" Then
                lblEstado.ForeColor = Drawing.Color.Blue
                btnActivar.Visible = False
                btnInactivar.Visible = True
            Else
                btnListar.Enabled = True
                btnActivar.Visible = False
                btnInactivar.Visible = False
                btnCrear.Visible = False
                btnEditar.Visible = False
                btnGuardar.Visible = False
            End If

        Catch ex As Exception
            lblMensaje.Text = ex.Message
            okey = False
        End Try

        Return okey

    End Function

    Protected Sub rptct_EnviosFacRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptct_EnviosFac.ItemCommand, rptct_Envios.ItemCommand

        Dim pIdFactura As Integer = CInt(ClsFunciones.ValidarCadena(e.CommandArgument))

        If e.CommandName = "select" Then

            mSelecciona(pIdFactura)
            NoDisponibles()

            divListado.Visible = False
            divFormulario.Visible = True

            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnEditar.Visible = True
            btnGuardar.Visible = False

        End If

    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_env_Facturas_Est @IdCompania, @IdFactura, @Estado",
                       New With {.IdCompania = pCompania, .IdFactura = CInt(tbIdEnvioFac.Text), .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_env_Facturas_Est @IdCompania, @IdFactura, @Estado",
                       New With {.IdCompania = pCompania, .IdFactura = CInt(tbIdEnvioFac.Text), .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()

        Dim Modulo As String = "ENVIOFAC"
        tbFecFactura.Text = Format(Today.Date, "yyyy-MM-dd")
        Dim fecha As Date = tbFecFactura.Text

        ' Solo muestra el proximo numero; el definitivo se asigna al guardar (dentro de la transaccion)
        tbNumFactura.Text = Class_Consultas.SecuenciaPeek(pCompania, Modulo, fecha).ToString()

        tbIdEnvioFac.Text = Nothing
        tbFecFactura.ReadOnly = False
        tbTipFactura.Text = Nothing
        tbImporte.Text = Nothing
        tbIdAgencia.Text = Nothing
        tbIdAgenciaDestino.Text = Nothing
        tbQuienEnvia.Text = Nothing
        tbTelEnvia.Text = Nothing
        tbCedula.Text = Nothing
        chkPagado.Checked = False
        tbQuienRecibe.Text = Nothing
        tbCedulaRecibe.Text = Nothing
        tbTelRecibe.Text = Nothing
        tbComentario.Text = Nothing
        tbEstado.Text = Nothing

    End Sub

    Sub Disponibles()

        tbNumFactura.Enabled = True
        tbImporte.Enabled = True
        tbQuienEnvia.Enabled = True
        tbTelEnvia.Enabled = True
        tbCedula.Enabled = True
        chkPagado.Enabled = True
        tbQuienRecibe.Enabled = True
        tbCedulaRecibe.Enabled = True
        tbTelRecibe.Enabled = True
        tbComentario.Enabled = True
        uc_EstadoEnvio.Enabled = True

    End Sub

    Sub NoDisponibles()

        tbNumFactura.Enabled = False
        tbImporte.Enabled = False
        tbQuienEnvia.Enabled = False
        tbTelEnvia.Enabled = False
        tbCedula.Enabled = False
        chkPagado.Enabled = False
        tbQuienRecibe.Enabled = False
        tbCedulaRecibe.Enabled = False
        tbTelRecibe.Enabled = False
        tbComentario.Enabled = False
        uc_EstadoEnvio.Enabled = False

    End Sub

    Protected Sub btnGuardar_Click1(sender As Object, e As EventArgs) Handles btnGuardar.Click

        Dim pEsNuevo As Boolean = (tbIdEnvioFac.Text = "0" OrElse tbIdEnvioFac.Text = "")

        If CBool(If(ViewState("EnvioBloqueado"), False)) Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_env_Facturas_EstadoEnvio_Upd @IdCompania, @IdFactura, @EstadoEnvio",
                               New With {.IdCompania = pCompania, .IdFactura = CInt(tbIdEnvioFac.Text), .EstadoEnvio = uc_EstadoEnvio.SelectedValue})
                End Using
                refrescar()
            Catch ex As Exception
                lblMensaje.Text = "Error al actualizar el estado del envío. (" & ex.Message & ")"
            End Try
            Return
        End If

        If Mantenimiento(pEsNuevo) Then
            refrescar()
        End If

        tbIdEnvioFac.Focus()

    End Sub

    Function Mantenimiento(ByVal pEsNuevo As Boolean) As Boolean

        If String.IsNullOrWhiteSpace(tbQuienEnvia.Text) Then
            lblMensaje.Text = "Quien envía es obligatorio."
            Return False
        End If
        If String.IsNullOrWhiteSpace(tbTelEnvia.Text) Then
            lblMensaje.Text = "El teléfono de quien envía es obligatorio para poder notificarle por WhatsApp."
            Return False
        End If

        Try
            Dim pIdFactura As Integer
            Using db = DbConnectionFactory.CrearConexion()
            Using tran = db.BeginTransaction()
                ' Numero definitivo: se genera aqui, en la misma transaccion, para no saltar la secuencia
                If pEsNuevo Then
                    tbNumFactura.Text = Class_Consultas.Secuencia(db, tran, pCompania, "ENVIOFAC", CDate(tbFecFactura.Text), Class_Seccion.Usuario).ToString()
                End If

                pIdFactura = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_env_Facturas_Mant @IdFactura, @NumFactura, @FecFactura, @IdCompania, @TipFactura, @Importe, @IdAgencia, @IdAgenciaDestino, @QuienEnvia, @Cedula, @TelEnvia, @QuienRecibe, @TelRecibe, @CedulaRecibe, @Pagado, @Comentario, @Estado, @EstadoEnvio, @IdUsuario",
                    New With {.IdFactura = CInt(If(tbIdEnvioFac.Text = "", "0", tbIdEnvioFac.Text)),
                              .NumFactura = CInt(If(tbNumFactura.Text = "", "0", tbNumFactura.Text)),
                              .FecFactura = CDate(tbFecFactura.Text),
                              .IdCompania = pCompania,
                              .TipFactura = TipFactura,
                              .Importe = CDec(If(tbImporte.Text = "", "0", tbImporte.Text)),
                              .IdAgencia = uc_Agencias.SelectedValue,
                              .IdAgenciaDestino = uc_AgenciaDestino.SelectedValue,
                              .QuienEnvia = tbQuienEnvia.Text,
                              .Cedula = ClsFunciones.LimpiarDocumento(tbCedula.Text),
                              .TelEnvia = tbTelEnvia.Text,
                              .QuienRecibe = tbQuienRecibe.Text,
                              .TelRecibe = tbTelRecibe.Text,
                              .CedulaRecibe = ClsFunciones.LimpiarDocumento(tbCedulaRecibe.Text),
                              .Pagado = chkPagado.Checked,
                              .Comentario = tbComentario.Text,
                              .Estado = "A",
                              .EstadoEnvio = uc_EstadoEnvio.SelectedValue,
                              .IdUsuario = Class_Seccion.IdUsuario}, tran)
                tran.Commit()
            End Using
            End Using

            If pEsNuevo Then
                Dim pMensaje As String =
                    "Tu envío #" & tbNumFactura.Text & " fue registrado." & vbCrLf &
                    "Será entregado a " & tbQuienRecibe.Text & " en " & uc_AgenciaDestino.SelectedText & "." & vbCrLf &
                    "Te avisaremos cuando sea entregado."
                Class_RecibosNotifica.EnviarWhatsApp(tbTelEnvia.Text, pMensaje, Nothing, Nothing)
            End If

            Impresion_Envio(pIdFactura)

            Return True

        Catch ex As Exception
            lblMensaje.Text = "Error al guardar el envío. (" & ex.Message & ")"
            Return False
        End Try

    End Function

    Private Sub Impresion_Envio(ByVal pIdFactura As Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim envio = db.QueryFirstOrDefault(Of DtoEnvioFacList)("EXEC sp_env_Facturas_List @IdCompania, @IdFactura",
                                 New With {.IdCompania = pCompania, .IdFactura = pIdFactura})

                Dim comp = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_edit @IdCompania",
                                 New With {.IdCompania = pCompania})

                If envio IsNot Nothing Then
                    Dim html = Class_POSPrint.GenerarEnvioHtml(envio, "RECIBO DE ENVIO", letra:="Original", compania:=comp, usuario:=Class_Seccion.Usuario)
                    Class_POSPrint.AbrirParaImprimir(Me, html)

                    Dim html_Copia = Class_POSPrint.GenerarEnvioHtml(envio, "RECIBO DE ENVIO", letra:="Copia", compania:=comp, usuario:=Class_Seccion.Usuario)
                    Class_POSPrint.AbrirParaImprimir(Me, html_Copia)
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Impresion_Envio. Error: " & ex.Message
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click

        refrescar()

    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click

        crearRegistro()

    End Sub

    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click

        pnlMensaje.Visible = False

        btnCrear.Enabled = True
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True

        Disponibles()

        ' Un envio fuera de Espera no permite modificar sus datos: solo el estado del envio.
        If CBool(If(ViewState("EnvioBloqueado"), False)) Then
            NoDisponibles()
            uc_EstadoEnvio.Enabled = True
        End If

    End Sub

    Sub crearRegistro()

        mLimpiarCampos()
        Disponibles()
        divListado.Visible = False
        divFormulario.Visible = True

        tbIdEnvioFac.Text = "0"
        ViewState("EnvioBloqueado") = False
        uc_EstadoEnvio.SelectedValue = 1
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True

        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        btnActivar.Visible = False
        btnInactivar.Visible = False

    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender

        pnlMensaje.Visible = lblMensaje.Text <> Nothing

    End Sub

End Class
