Imports Dapper

Partial Public Class fc_CobroRodajes
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_CobroRodajes.aspx"
    Const TIP_RODAJE As Integer = 4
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
        divImprimir.Visible = False

        Using db = DbConnectionFactory.CrearConexion()
            Dim Pad = db.Query(Of dtoFacturasListPend)("EXEC sp_Facturas_Rodaje_Pend @IdCompania",
                               New With {.IdCompania = pCompania}).OrderBy(Function(f) f.IdFicha).ToList()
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
                Dim dFichas = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                     New With {.IdCompania = pCompania, .IdFicha = pFicha.Trim()})

                divFichas.Visible = False
                divSocioFicha.Visible = True
                divFormulario.Visible = True
                divDeudas.Visible = True
                btnGuardar.Visible = False
                btnSeleccionar.Visible = True
                tbImporte.Text = "0.00"

                If dFichas IsNot Nothing Then
                    tbFicha.Text = dFichas.IdFicha
                    tbSocio.Text = dFichas.nombre
                End If

                Dim Modulo As String = "RECIBO"
                Dim fecha As Date = CDate(tbFecha.Text)
                tbRecibo.Text = Class_Consultas.SecuenciaPeek(pCompania, "RECIBO", fecha).ToString()
                tbRecibo.ReadOnly = True
                EsNuevo = True

                Dim Pad = db.Query(Of dtoFactFichasEdit)("EXEC sp_FacturasFichasRodaje_list @IdCompania, @IdFicha",
                                   New With {.IdCompania = pCompania, .IdFicha = pFicha.Trim()}).ToList()
                Dim tipos = TiposFactura(db)
                For Each f In Pad
                    f.DescTipFactura = DescTipo(tipos, f.TipFactura)
                Next
                rpt_Facturas.DataSource = Pad
                rpt_Facturas.DataBind()
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    ' Tipos de factura (MCodigos 2 / Codigos): 4 = Rodaje, 8 = Lavado
    Private Function TiposFactura(db As IDbConnection) As Dictionary(Of Integer, String)
        Return db.Query("SELECT IdCodigo, DescCodigo FROM Codigos WHERE IdMCodigo = 2 AND IdCodigo IN (4, 8)").
            ToDictionary(Function(r) CInt(r.IdCodigo), Function(r) CStr(r.DescCodigo).Trim())
    End Function

    Private Function DescTipo(tipos As Dictionary(Of Integer, String), tip As Integer) As String
        Dim d As String = Nothing
        Return If(tipos.TryGetValue(tip, d), d, tip.ToString())
    End Function

    Private Class class_Facturas_Select
        Public Property Sec As Integer
        Public Property IdFactura As Integer
        Public Property TipFactura As Integer
        Public Property DescTipFactura As String
        Public Property FecFactura As Date
        Public Property Chofer As String
        Public Property Importe As Decimal
        Public Property Cobrado As Decimal
        Public Property Pendiente As Decimal
    End Class

    Protected Sub btnSeleccionar_Click(ByVal sender As Object, ByVal e As EventArgs) Handles btnSeleccionar.Click
        If Trim(tbImporte.Text) = Nothing Then tbImporte.Text = "0.00"

        Dim chkCusID As CheckBox
        Dim pSec As Integer = 0
        Dim l As New List(Of class_Facturas_Select)
        Dim pMontoPagar As Double = 0
        Dim bImporte As Double = CDbl(tbImporte.Text)

        For Each r As RepeaterItem In rpt_Facturas.Items
            Dim t As New class_Facturas_Select
            chkCusID = r.FindControl("CheckBox1")
            If chkCusID.Checked = True And bImporte = 0 Then
                pSec += 1
                t.Sec = pSec
                t.IdFactura = CInt(CType(r.FindControl("lblIdFactura"), Label).Text)
                t.TipFactura = CInt(CType(r.FindControl("hfTipFactura"), HiddenField).Value)
                t.DescTipFactura = CType(r.FindControl("lblTipFactura"), Label).Text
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
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Try
            If Mantenimiento() Then
                Dim htmlRecibo As Byte() = Nothing
                Dim htmlBytes As Byte() = Nothing
                Impresion_Recibo(htmlBytes)

                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_Recibos_est @IdCompania, @IdRecibo, @FecRecibo, @Estado",
                               New With {.IdCompania = pCompania, .IdRecibo = CInt(tbRecibo.Text),
                                         .FecRecibo = CDate(tbFecha.Text), .Estado = "A"})
                End Using

                refrescar()
            End If
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/btnImprimir. Error: " & ex.Message & " " & tbFecha.Text
            pnlMensaje.Visible = True
        End Try
    End Sub

    Function Mantenimiento() As Boolean
        Dim iReg As Integer = 0
        Dim pComentario As String = "sin comentario"
        Dim Recibo As Integer = CInt(tbRecibo.Text)
        Dim Fecha As Date = CDate(tbFecha.Text)
        Dim Importe As Double = CDbl(tbImporte.Text)
        ' Si el cobro mezcla Rodaje y Lavado, el recibo queda como Rodaje; el tipo real va en cada detalle
        Dim tiposCobro = TiposEnCobro()
        Dim tipPago As Integer = If(tiposCobro.Count = 1, tiposCobro(0), TIP_RODAJE)

        Try
            Using db = DbConnectionFactory.CrearConexion()
            Using tran = db.BeginTransaction()
                If EsNuevo Then
                    tbRecibo.Text = Class_Consultas.Secuencia(db, tran, pCompania, "RECIBO", Fecha, Class_Seccion.Usuario).ToString()
                    Recibo = CInt(tbRecibo.Text)
                End If
                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Recibos_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdRecibo, @FecRecibo, @IdFicha, @TipPago, @Importe, @Comentario, @Estado, @IdAgencia, @IdUsuario",
                    New With {.usuario = Class_Seccion.Usuario,
                              .Programa = pPrograma,
                              .FechaUdt = DateTime.Now,
                              .IdCompania = pCompania,
                              .IdRecibo = Recibo,
                              .FecRecibo = Fecha,
                              .IdFicha = tbFicha.Text,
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

                For Each r As RepeaterItem In rpt_FacturaCobro.Items
                    iReg += 1
                    Dim pIdFactura As Integer = CInt(CType(r.FindControl("lblIdFactura"), Label).Text)
                    Dim pTipFactura As Integer = CInt(CType(r.FindControl("hfTipFactura"), HiddenField).Value)
                    Dim pFecFactura As Date = CDate(CType(r.FindControl("lblFecFactura"), Label).Text)
                    Dim pImporte As Decimal = CDec(CType(r.FindControl("lblPendiente"), Label).Text.Replace("$", "").Replace(",", ""))

                    db.Execute(
                        "EXEC sp_RecibosDetalle_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdRecibo, @FecRecibo, @Seq, @IdFicha, @IdFactura, @FecFactura, @Cobrado, @Estado, @TipFactura",
                        New With {.Usuario = Class_Seccion.Usuario,
                                  .Programa = pPrograma,
                                  .FechaUdt = DateTime.Now,
                                  .IdCompania = pCompania,
                                  .IdRecibo = Recibo,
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

    ' Tipos de factura distintos incluidos en el cobro
    Private Function TiposEnCobro() As List(Of Integer)
        Return rpt_FacturaCobro.Items.Cast(Of RepeaterItem)().
            Select(Function(r) CInt(CType(r.FindControl("hfTipFactura"), HiddenField).Value)).Distinct().ToList()
    End Function

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click, btnRetroceder.Click
        refrescar()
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

                'Dim c = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_Edit @IdCompania",
                '                               New With {.IdCompania = pComp})
                'Dim fp = db.QueryFirstOrDefault(Of dtoRecibosEdit)("EXEC sp_Recibos_edit @IdCompania, @IdRecibo, @FecRecibo",
                '                                New With {.IdCompania = pComp, .IdRecibo = pRecibo, .FecRecibo = pFecha})
                'Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                '                                 New With {.IdCompania = pComp, .IdFicha = tbFicha.Text})
                'Dim q = db.Query(Of dtoRecibosDetalleEdit)("EXEC sp_RecibosDetalle_list @IdCompania, @IdRecibo, @FecRecibo",
                '                 New With {.IdCompania = pComp, .IdRecibo = pRecibo, .FecRecibo = pFecha}).ToList()

                ' La impresion ESC/POS directa (Class_POSPrint.PrintRecibo) no funciona desde Azure: el servidor no tiene acceso a la impresora del usuario.
                ' En su lugar se abre el mismo ticket, ya generado como HTML, en una pestana nueva del navegador para que se imprima desde ahi.
                Dim tipos = TiposFactura(db)
                Dim titulo As String = "RECIBOS COBRO " & String.Join("/", TiposEnCobro().Select(Function(t) DescTipo(tipos, t)))
                Dim html = Class_POSPrint.GenerarReciboHtmlDto(c, fp, fic, q, titulo, letra:="Original")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

                html = Class_POSPrint.GenerarReciboHtmlDto(c, fp, fic, q, titulo, letra:="Copia")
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
