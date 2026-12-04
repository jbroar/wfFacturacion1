Imports Dapper

Partial Public Class fc_AbonoFactura
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_AbonoFactura.aspx"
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
        divBotones.Visible = True

        Using db = DbConnectionFactory.CrearConexion()
            Dim Pad = db.Query(Of dtoFacturasListPend)("EXEC sp_Facturas_List_Pend @IdCompania, @TipFactura",
                               New With {.IdCompania = pCompania, .TipFactura = pTipFactura}).ToList()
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
            btnGuardar.Visible = False
            btnSeleccionar.Visible = True
            mSelecciona(pFicha)
        End If
    End Sub

    Function mSelecciona(ByVal pFicha As String) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dFichas = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                     New With {.IdCompania = pCompania, .IdFicha = pFicha.Trim()})

                divFichas.Visible = False
                divSocioFicha.Visible = True
                divFormulario.Visible = True
                divDeudas.Visible = True

                If dFichas IsNot Nothing Then
                    tbFicha.Text = dFichas.IdFicha
                    tbSocio.Text = dFichas.nombre
                End If

                tbRecibo.Text = Class_Consultas.SecuenciaPeek(pCompania, "RECIBO", CDate(tbFecha.Text)).ToString()
                tbRecibo.ReadOnly = True
                EsNuevo = True

                Dim Pad = db.Query(Of dtoFactFichasList)("EXEC sp_FactFichas_list @IdCompania, @IdFicha, @TipFactura",
                                   New With {.IdCompania = pCompania, .IdFicha = pFicha.Trim(), .TipFactura = pTipFactura}).ToList()
                rptFacturas.DataSource = Pad
                rptFacturas.DataBind()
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
        Public Property APagar As Decimal
    End Class

    Protected Sub btnSeleccionar_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnSeleccionar.Click
        If Trim(tbImporte.Text) = Nothing Then tbImporte.Text = "0.00"

        Dim chkCusID As CheckBox
        Dim pImporteSelect As Double = 0
        Dim pImporte As Double = CDbl(tbImporte.Text)

        For Each r As RepeaterItem In rptFacturas.Items
            chkCusID = r.FindControl("CheckBox1")
            If chkCusID.Checked Then
                pImporteSelect = pImporteSelect + CDbl(CType(r.FindControl("lblPendiente"), Label).Text.Replace("$", "").Replace(",", ""))
            End If
        Next

        If pImporteSelect < pImporte Or pImporteSelect = 0 Then
            lblMensaje.Text = "Importe de facturas seleccionadas es menor que el importe a pagar..."
            pnlMensaje.Visible = True
            tbImporte.Focus()
            Return
        End If

        Dim l As New List(Of class_Facturas_Select)
        Dim pSec As Integer = 0
        Dim pMontoPagar As Double = 0

        For Each r As RepeaterItem In rptFacturas.Items
            Dim t As New class_Facturas_Select
            chkCusID = r.FindControl("CheckBox1")
            If chkCusID.Checked Then
                If pImporte > 0 Then
                    t.Pendiente = CDbl(CType(r.FindControl("lblPendiente"), Label).Text.Replace("$", "").Replace(",", ""))
                    Dim pPagar As Double
                    If t.Pendiente < pImporte Then
                        pImporte = pImporte - t.Pendiente
                        pPagar = t.Pendiente
                    Else
                        pPagar = pImporte
                        pImporte = 0
                    End If
                    pSec += 1
                    t.Sec = pSec
                    t.IdFactura = CInt(CType(r.FindControl("lblIdFactura"), Label).Text)
                    t.FecFactura = CDate(CType(r.FindControl("lblFecFactura"), Label).Text)
                    t.Chofer = CType(r.FindControl("lblChofer"), Label).Text
                    t.Importe = CDbl(CType(r.FindControl("lblImporte"), Label).Text.Replace("$", "").Replace(",", ""))
                    t.Cobrado = CDbl(CType(r.FindControl("lblCobrado"), Label).Text.Replace("$", "").Replace(",", ""))
                    t.APagar = pPagar
                    pMontoPagar += pPagar
                    l.Add(t)
                End If
            End If
        Next

        tbImporte.Text = pMontoPagar.ToString("n")
        divDeudas.Visible = False
        divCobros.Visible = True
        divBotones.Visible = True

        If l.Count >= 1 Then
            rptFacturaCobro.DataSource = l
            rptFacturaCobro.DataBind()
        End If

        btnGuardar.Visible = True
        btnSeleccionar.Visible = False
    End Sub

    Private Sub mLimpiarCampos()
        tbFicha.Text = Nothing
        tbChofer.Text = Nothing
        tbSocio.Text = Nothing
        tbRecibo.Text = Nothing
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
                If msg <> "" Then
                    lblMensaje.Text = "Impreso. Avisos: " & msg
                    pnlMensaje.Visible = True
                End If

                refrescar()
            End If
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            pnlMensaje.Visible = True
        End Try
    End Sub

    Function Mantenimiento() As Boolean
        Dim iReg As Integer = 0
        Dim pComentario As String = "sin comentario"
        Dim Fecha As Date = CDate(tbFecha.Text)
        Dim idRecibo As Integer = CInt(tbRecibo.Text)
        Dim idFicha As String = tbFicha.Text
        Dim tipPago As Integer = pTipFactura
        Dim Importe As Integer = CDbl(tbImporte.Text)
        Try
            Using db = DbConnectionFactory.CrearConexion()
            Using tran = db.BeginTransaction()
                If EsNuevo Then
                    tbRecibo.Text = Class_Consultas.Secuencia(db, tran, pCompania, "RECIBO", Fecha, Class_Seccion.Usuario).ToString()
                End If
                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Recibos_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdRecibo, @FecRecibo, @IdFicha, @TipPago, @Importe, @Comentario, @Estado, @IdAgencia, @IdUsuario",
                    New With {.Usuario = Class_Seccion.Usuario,
                              .Programa = pPrograma,
                              .FechaUdt = Today.Date,
                              .IdCompania = pCompania,
                              .IdRecibo = idRecibo,
                              .FecRecibo = Fecha,
                              .IdFicha = idFicha,
                              .TipPago = tipPago,
                              .Importe = Importe,
                              .Comentario = pComentario,
                              .Estado = "A",
                              .IdAgencia = Class_Seccion.IdAgencia,
                              .IdUsuario = Class_Seccion.IdUsuario}, tran)

                If iRes <> 0 Then
                    lblMensaje.Text = "Actualizacion no realizada"
                    tran.Rollback()
                    Return False
                End If

                For Each r As RepeaterItem In rptFacturaCobro.Items
                    iReg += 1
                    Dim pIdFactura As Integer = CInt(CType(r.FindControl("lblIdFactura"), Label).Text)
                    Dim pFecFactura As Date = CDate(CType(r.FindControl("lblFecFactura"), Label).Text)
                    Dim pImporte As Decimal = CDec(CType(r.FindControl("lblAPagar"), Label).Text.Replace("$", "").Replace(",", ""))

                    db.Execute(
                        "EXEC sp_RecibosDetalle_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdRecibo, @FecRecibo, @Seq, @IdFicha, @IdFactura, @FecFactura, @Cobrado, @Estado, @TipFactura",
                        New With {.Usuario = Class_Seccion.Usuario,
                                  .Programa = pPrograma,
                                  .FechaUdt = Today.Date,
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

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click, btnRetroceder.Click
        refrescar()
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_Facturacion.aspx")
    End Sub

    Private Sub Impresion_Recibo(ByRef pHtmlBytes As Byte())

        Dim pComp As Integer = pCompania
        Dim recibo As Integer = CInt(tbRecibo.Text)
        Dim fecha As Date = CDate(tbFecha.Text)

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim c = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_Edit @IdCompania",
                                               New With {.IdCompania = pComp})
                Dim fp = db.QueryFirstOrDefault(Of dtoRecibosEdit)("EXEC sp_Recibos_edit @IdCompania, @IdRecibo, @FecRecibo",
                                                New With {.IdCompania = pComp, .IdRecibo = recibo, .FecRecibo = fecha})
                Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                 New With {.IdCompania = pComp, .IdFicha = fp.IdFicha})
                Dim q = db.Query(Of dtoRecibosDetalleEdit)("EXEC sp_RecibosDetalle_list @IdCompania, @IdRecibo, @FecRecibo",
                                 New With {.IdCompania = pComp, .IdRecibo = recibo, .FecRecibo = fecha}).ToList()

                ' La impresion ESC/POS directa (Class_POSPrint.PrintRecibo) no funciona
                ' desde Azure: el servidor no tiene acceso a la impresora del usuario.
                ' En su lugar se abre el mismo ticket, ya generado como HTML, en una
                ' pestana nueva del navegador para que se imprima desde ahi.
                Dim html = Class_POSPrint.GenerarReciboHtmlDto(c, fp, fic, q, "RECIBOS ABONO COMBUSTIBLE", letra:="Original")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

                html = Class_POSPrint.GenerarReciboHtmlDto(c, fp, fic, q, "RECIBOS ABONO COMBUSTIBLE", letra:="Copia")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

            End Using
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Impresion_Recibo. Error: " & ex.Message
            pnlMensaje.Visible = True
        End Try
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
