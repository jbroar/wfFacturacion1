Imports Dapper

Partial Public Class fc_CobroCombustibles
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "CobroCombustibles.aspx"
    Dim pTipFactura As Integer = 1
    Dim pCompania As Integer

    ' True mientras el recibo es nuevo: el numero mostrado es tentativo (peek)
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

        If Not Page.IsPostBack Then
            Deuda_Fichas()
        End If
        tbFecha.Text = Today.Date.ToString("dd/MM/yyyy")
        lblMensaje.Text = Nothing
    End Sub

    Private Sub Deuda_Fichas()
        divFichas.Visible = True
        divSocioFicha.Visible = False
        divFormulario.Visible = False
        divDeudas.Visible = False
        divCobros.Visible = False
        divBotones.Visible = False

        Using db = DbConnectionFactory.CrearConexion()
            Dim Pad = db.Query(Of dtoFacturasListPend)("EXEC sp_Facturas_List_Pend @IdCompania, @TipFactura",
                New With {.IdCompania = pCompania, .TipFactura = pTipFactura}).OrderBy(Function(f) f.IdFicha).ToList()
            rpt_Deudas.DataSource = Pad
            rpt_Deudas.DataBind()
        End Using
    End Sub

    Private Sub refrescar()
        Try
            Deuda_Fichas()
            mLimpiarCampos()
            pnlMensaje.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de Facturas no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub rpt_Deudas_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_Deudas.ItemCommand
        If e.CommandName = "select" Then
            Dim pFicha As String = e.CommandArgument.ToString()
            mSelecciona(pFicha)
        End If
    End Sub

    Function mSelecciona(ByVal pFicha As String) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dFichas = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)(
                    "EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                    New With {.IdCompania = pCompania, .IdFicha = pFicha.Trim()})

                divFichas.Visible = False
                divSocioFicha.Visible = True
                divFormulario.Visible = True
                divDeudas.Visible = True

                If dFichas IsNot Nothing Then
                    tbFicha.Text = dFichas.IdFicha
                    tbSocio.Text = dFichas.nombre
                End If

                Dim Modulo As String = "RECIBO"
                Dim fecha As Date = CDate(tbFecha.Text)
                tbRecibo.Text = Class_Consultas.SecuenciaPeek(pCompania, "RECIBO", fecha).ToString()
                tbRecibo.ReadOnly = True
                EsNuevo = True

                Dim Pad = db.Query(Of dtoFactFichasEdit)("EXEC sp_FactFichas_list @IdCompania, @IdFicha, @TipFactura",
                                   New With {.IdCompania = pCompania, .IdFicha = pFicha.Trim(), .TipFactura = pTipFactura}).ToList()
                rpt_Facturas.DataSource = Pad
                rpt_Facturas.DataBind()
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Private Class class_Facturas_Select
        Public Property Sec As Integer
        Public Property IdFactura As Integer
        Public Property FecFactura As Date
        Public Property Chofer As String
        Public Property Importe As Decimal
        Public Property Cobrado As Decimal
        Public Property Pendiente As Decimal
    End Class

    Protected Sub btnSeleccionar_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnSeleccionar.Click
        ' Si el usuario no escribio un importe, se suma el Pendiente de las
        ' facturas marcadas y ese total se coloca en tbImporte.
        Dim importeVacio As Boolean = String.IsNullOrWhiteSpace(tbImporte.Text)
        If importeVacio Then tbImporte.Text = "0.00"

        Dim chkCusID As CheckBox
        Dim pSec As Integer = 0
        Dim l As New List(Of class_Facturas_Select)
        Dim pMontoPagar As Double = 0

        For Each r As RepeaterItem In rpt_Facturas.Items
            Dim t As New class_Facturas_Select
            chkCusID = r.FindControl("CheckBox1")
            If chkCusID.Checked = True And importeVacio Then
                pSec += 1
                t.Sec = pSec
                t.IdFactura = CInt(CType(r.FindControl("lblIdFactura"), Label).Text)
                t.FecFactura = CDate(CType(r.FindControl("lblFecFactura"), Label).Text)
                t.Chofer = CType(r.FindControl("lblChofer"), Label).Text
                t.Importe = CDec(CType(r.FindControl("lblImporte"), Label).Text.Replace("$", "").Replace(",", ""))
                t.Cobrado = CDec(CType(r.FindControl("lblCobrado"), Label).Text.Replace("$", "").Replace(",", ""))
                t.Pendiente = CDec(CType(r.FindControl("lblPendiente"), Label).Text.Replace("$", "").Replace(",", ""))
                pMontoPagar += t.Pendiente
                l.Add(t)
            End If
        Next

        tbImporte.Text = pMontoPagar.ToString("n")

        If pSec = 0 Or pMontoPagar = 0 Then
            lblMensaje.Text = "No hay Facturas seleccionadas para aplicar el cobro ..."
            pnlMensaje.Visible = True
            tbImporte.Focus()
            Return
        End If

        divDeudas.Visible = False
        divCobros.Visible = True
        divBotones.Visible = True
        tbImporte.Text = pMontoPagar.ToString("n")

        If l.Count >= 1 Then
            rpt_FacturaCobro.DataSource = l
            rpt_FacturaCobro.DataBind()
        End If

        btnGuardar.Visible = True
        btnSeleccionar.Visible = False
    End Sub

    Private Sub mLimpiarCampos()
        tbFicha.Text = Nothing
        tbChofer.Text = Nothing
        tbSocio.Text = Nothing
        tbRecibo.Text = Nothing
        tbFecha.Text = Nothing
        tbImporte.Text = Nothing

        btnGuardar.Visible = False
        btnSeleccionar.Visible = True
    End Sub

    Sub Disponibles()
        tbFicha.Enabled = True
        tbChofer.Enabled = True
        tbSocio.Enabled = True
        tbRecibo.Enabled = True
        tbFecha.Enabled = True

        tbFicha.ForeColor = Drawing.Color.Blue
        tbChofer.ForeColor = Drawing.Color.Blue
        tbSocio.ForeColor = Drawing.Color.Blue
        tbRecibo.ForeColor = Drawing.Color.Blue
        tbFecha.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbFicha.Enabled = False
        tbChofer.Enabled = False
        tbSocio.Enabled = False
        tbRecibo.Enabled = False
        tbFecha.Enabled = False

        tbFicha.ForeColor = Drawing.Color.Red
        tbChofer.ForeColor = Drawing.Color.Red
        tbSocio.ForeColor = Drawing.Color.Red
        tbRecibo.ForeColor = Drawing.Color.Red
        tbFecha.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Try
            If Mantenimiento() Then
                Dim htmlRecibo As Byte() = Nothing
                Dim htmlBytes As Byte() = Nothing
                Impresion_Recibo(htmlBytes)

                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_Recibos_est @IdCompania, @IdRecibo, @FecRecibo, @Estado",
                               New With {.IdCompania = pCompania, .IdRecibo = tbRecibo.Text,
                                         .FecRecibo = CDate(tbFecha.Text), .Estado = "A"})
                End Using

                Dim msg = Class_RecibosNotifica.Notificar(pCompania, tbFicha.Text, "Recibo", CInt(tbRecibo.Text), CDate(tbFecha.Text), tbSocio.Text, CDec(tbImporte.Text), htmlRecibo)

                ' refrescar() oculta pnlMensaje, asi que el aviso se arma
                ' despues para que no se pierda antes de mostrarse.
                refrescar()

                If msg <> "" Then
                    lblMensaje.Text = "Impreso. Avisos: " & msg
                    pnlMensaje.Visible = True
                End If
            End If
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/btnImprimir. Error: " & ex.Message & " " & tbFecha.Text
            pnlMensaje.Visible = True
        End Try
    End Sub

    Function Mantenimiento() As Boolean
        Dim iReg As Integer = 0
        Dim pComentario As String = "sin comentario"

        Dim Recibo As Integer
        Dim Fecha As Date
        Dim Importe As Double
        If Not Integer.TryParse(tbRecibo.Text, Recibo) OrElse
           Not Date.TryParse(tbFecha.Text, Fecha) OrElse
           Not Double.TryParse(tbImporte.Text, Importe) OrElse
           rpt_FacturaCobro.Items.Count = 0 Then
            lblMensaje.Text = "No hay facturas seleccionadas. Marque las facturas y presione SELECCIONAR antes de Imprimir."
            pnlMensaje.Visible = True
            Return False
        End If

        Dim tipPago As Integer = pTipFactura

        Try
            Using db = DbConnectionFactory.CrearConexion()
            Using tran = db.BeginTransaction()
                If EsNuevo Then
                    tbRecibo.Text = Class_Consultas.Secuencia(db, tran, pCompania, "RECIBO", Fecha, Class_Seccion.Usuario).ToString()
                    Recibo = CInt(tbRecibo.Text)
                End If
                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Recibos_Mant @Usuario=@usuario, @Programa=@Programa, @FechaUdt=@FechaUdt, @IdCompania=@IdCompania, @idRecibo=@IdRecibo, @FecRecibo=@FecRecibo, @IdFicha=@IdFicha, @TipPago=@TipPago, @Importe=@Importe, @Comentario=@Comentario, @Estado=@Estado, @IdAgencia=@IdAgencia, @IdUsuario=@IdUsuario",
                    New With {.Usuario = Class_Seccion.Usuario,
                              .Programa = pPrograma,
                              .FechaUdt = DateTime.Now,
                              .IdCompania = pCompania,
                              .IdRecibo = Recibo,
                              .FecRecibo = Fecha,
                              .IdFicha = tbFicha.Text,
                              .Importe = Importe,
                              .Comentario = pComentario,
                              .TipPago = pTipFactura,
                              .Estado = "A",
                              .IdAgencia = Class_Seccion.IdAgencia,
                              .IdUsuario = Class_Seccion.IdUsuario}, tran)

                If iRes <> 0 Then
                    lblMensaje.Text = "Actualizacion no realizada"
                    tran.Rollback()
                    Return False
                End If

                For Each r As RepeaterItem In rpt_FacturaCobro.Items
                    iReg += 1
                    Dim pIdFactura As Integer = CInt(CType(r.FindControl("lblIdFactura"), Label).Text)
                    Dim pFecFactura As Date = CDate(CType(r.FindControl("lblFecFactura"), Label).Text)
                    Dim pImporte As Decimal = CDec(CType(r.FindControl("lblPendiente"), Label).Text.Replace("$", "").Replace(",", ""))
                    db.Execute(
                        "EXEC sp_RecibosDetalle_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdRecibo, @FecRecibo, @Seq, @IdFicha, @IdFactura, @FecFactura, @Cobrado, @Estado, @TipFactura",
                        New With {.Usuario = Class_Seccion.Usuario,
                                  .Programa = pPrograma,
                                  .FechaUdt = DateTime.Now,
                                  .IdCompania = pCompania,
                                  .IdRecibo = tbRecibo.Text,
                                  .FecRecibo = Fecha,
                                  .Seq = iReg,
                                  .IdFicha = tbFicha.Text,
                                  .IdFactura = pIdFactura,
                                  .FecFactura = pFecFactura,
                                  .Cobrado = pImporte,
                                  .Estado = "A",
                                  .TipFactura = pTipFactura
                                  }, tran)
                Next
                tran.Commit()
            End Using
            End Using
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Mantenimiento. Error: " & ex.Message & " " & tbRecibo.Text
            pnlMensaje.Visible = True
            Return False
        End Try
        Return True
    End Function

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnRetroceder_Click(sender As Object, e As EventArgs) Handles btnRetroceder.Click
        divDeudas.Visible = True
        divCobros.Visible = False
        btnSeleccionar.Visible = True
        btnGuardar.Visible = False
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_Facturacion.aspx")
    End Sub

    Private Sub Impresion_Recibo(ByRef pHtmlBytes As Byte())

        Try
            Dim pComp As Integer = pCompania
            Dim pRecibo As Integer = CInt(tbRecibo.Text)
            Dim pFecha As Date = CDate(tbFecha.Text)

            Using db = DbConnectionFactory.CrearConexion()
                Dim c = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_Edit @IdCompania",
                                                                    New With {.IdCompania = pComp})
                Dim fp = db.QueryFirstOrDefault(Of dtoRecibosEdit)("EXEC sp_Recibos_edit @IdCompania, @IdRecibo, @FecRecibo",
                                                                   New With {.IdCompania = pComp, .IdRecibo = pRecibo, .FecRecibo = pFecha})
                Dim q = db.Query(Of dtoRecibosDetalleEdit)("EXEC sp_RecibosDetalle_list @IdCompania, @IdRecibo, @FecRecibo",
                                                           New With {.IdCompania = pComp, .IdRecibo = pRecibo, .FecRecibo = pFecha}).ToList()
                Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                                        New With {.IdCompania = pComp, .IdFicha = fp.IdFicha})


                ' La impresion ESC/POS directa (Class_POSPrint.PrintRecibo) no funciona desde Azure: el servidor no tiene acceso a
                ' la impresora del usuario. En su lugar se abre el mismo ticket, ya generado como HTML, en una pestana nueva del
                ' navegador para que se imprima desde ahi.
                Dim html = Class_POSPrint.GenerarReciboHtmlDto(c, fp, fic, q, "RECIBOS COMBUSTIBLES", letra:="Original")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

                html = Class_POSPrint.GenerarReciboHtmlDto(c, fp, fic, q, "RECIBOS COMBUSTIBLES", letra:="Copia")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

            End Using
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Impresion_Recibo. Error: " & ex.Message
            pnlMensaje.Visible = True
        End Try
        tbRecibo.Focus()

    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
