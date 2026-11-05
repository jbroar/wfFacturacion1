Imports Dapper

Partial Public Class fc_CobroRodajes_bck
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_CobroRodajes_bck.aspx"
    Dim pTipFactura As Integer = 4
    Dim pCompania As Integer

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
                tbRecibo.Text = Class_Consultas.Secuencia(pCompania, "RECIBO", fecha, Class_Seccion.Usuario).ToString()

                Dim Pad = db.Query(Of dtoFactFichasEdit)("EXEC sp_FactFichas_list @IdCompania, @IdFicha, @TipFactura",
                                   New With {.IdCompania = pCompania, .IdFicha = pFicha.Trim(), .TipFactura = pTipFactura}).ToList()
                rpt_Facturas.DataSource = Pad
                rpt_Facturas.DataBind()
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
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

    Protected Sub btnSeleccionar_Click(ByVal sender As Object, ByVal e As EventArgs) _
                                        Handles btnSeleccionar.Click

        If Trim(tbImporte.Text) = Nothing Then
            tbImporte.Text = "0.00"
        End If

        btnRetroceder.Visible = True
        divSocioFicha.Visible = True

        divCobros.Visible = False
        divBotones.Visible = False

        Dim chkCusID As CheckBox
        Dim pConcepto As Integer = 0
        Dim pSec As Integer = 0

        Dim l As New List(Of class_Facturas_Select)
        Dim pMontoPagar As Double = 0
        Dim pImporte As Double = CDbl(tbImporte.Text)
        Dim bImporte As Double = pImporte

        For Each r As RepeaterItem In rpt_Facturas.Items

            Dim t As New class_Facturas_Select
            chkCusID = r.FindControl("CheckBox1")
            If chkCusID.Checked = True And bImporte = 0 Then

                pSec = pSec + 1
                t.Sec = pSec
                t.IdFactura = CType(r.FindControl("lblIdFactura"), Label).Text
                t.FecFactura = CType(r.FindControl("lblFecFactura"), Label).Text
                t.Chofer = CType(r.FindControl("lblChofer"), Label).Text
                t.Importe = CType(r.FindControl("lblImporte"), Label).Text
                t.Cobrado = CType(r.FindControl("lblCobrado"), Label).Text
                t.Pendiente = CType(r.FindControl("lblPendiente"), Label).Text

                pMontoPagar = pMontoPagar + t.Pendiente
                l.Add(t)

            End If

        Next

        If pMontoPagar < pImporte Or pMontoPagar = 0 Then
            MsgBox("importe de facturas seleccionadas es menor que el importe a pagar...", vbInformation, "Título")
            tbImporte.Focus()
            Return
        End If

        pMontoPagar = pMontoPagar.ToString("n")
        tbImporte.Text = pMontoPagar.ToString("n")

        If pSec = 0 Or pMontoPagar = 0 Then
            lblMensaje.Text = "No hay Facturas seleccionadas para aplicar el cobro ..."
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

    End Sub

    Private Sub mLimpiarCampos()
        tbFicha.Text = Nothing
        tbChofer.Text = Nothing
        tbSocio.Text = Nothing
        tbRecibo.Text = Nothing
        tbFecha.Text = Nothing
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

    Protected Sub btnGuardar_Click1(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Try
            If Mantenimiento() Then
                Dim htmlRecibo As Byte() = Nothing
                Dim htmlBytes As Byte() = Nothing
                Impresion_Recibo(htmlBytes)

                Dim socioNom As String = ""
                Dim importeRD As Decimal = 0


                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_Recibos_est @IdCompania, @IdRecibo, @FecRecibo, @Estado",
                           New With {.IdCompania = pCompania, .IdRecibo = tbRecibo.Text,
                                     .FecRecibo = CDate(tbFecha.Text), .Estado = "A"})
                End Using

                EnviarNotificaciones(tbFicha.Text, CInt(tbRecibo.Text), CDate(tbFecha.Text), socioNom, importeRD, htmlRecibo)

                refrescar()
            End If

        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/btnGuardar. Error : " & ex.Message & " " & tbFecha.Text
            tbRecibo.Focus()
        End Try

        Return

    End Sub

    Function Mantenimiento() As Boolean

        Dim iReg As Integer = 0
        Dim pComentario As String = "sin comentario"

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Recibos_Mant @Usuario=@usuario, @Programa=@Programa, @FechaUdt=@Fecha, @IdCompania=@IdCompania, @idRecibo=@IdRecibo, @FecRecibo=@FecRecibo, @IdFicha=@IdFicha, @TipPago=@TipPago, @Importe=@Importe, @Comentario=@Comentario, @Estado=@Estado, @IdAgencia=@IdAgencia, @IdUsuario=@IdUsuario",
                    New With {.Usuario = Class_Seccion.Usuario,
                              .Programa = pPrograma,
                              .Fecha = Today.Date,
                              .IdCompania = pCompania,
                              .IdRecibo = tbRecibo.Text,
                              .FecRecibo = CDate(tbFecha.Text),
                              .IdFicha = tbFicha.Text,
                              .Importe = tbImporte.Text,
                              .Comentario = pComentario,
                              .TipPago = pTipFactura,
                              .Estado = "A",
                              .IdAgencia = Class_Seccion.IdAgencia,
                              .IdUsuario = Class_Seccion.IdUsuario})


                If iRes <> 0 Then
                    lblMensaje.Text = "Actualizacion no realizada"
                    Return False
                End If

                For Each r As RepeaterItem In rpt_FacturaCobro.Items
                    iReg += 1
                    Dim pIdFactura As Integer = CType(r.FindControl("lblIdFactura"), Label).Text
                    Dim pFecFactura As Date = CType(r.FindControl("lblFecFactura"), Label).Text
                    Dim pImporte As Decimal = CType(r.FindControl("lblPendiente"), Label).Text

                    db.Execute(
                        "EXEC sp_RecibosDetalle_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdRecibo, @FecRecibo, @Seq, @IdFicha, @IdFactura, @FecFactura, @Cobrado, @Estado, @TipFactura",
                        New With {.Usuario = Class_Seccion.Usuario,
                                  .Programa = pPrograma,
                                  .FechaUdt = Today.Date,
                                  .IdCompania = pCompania,
                                  .IdRecibo = tbRecibo.Text,
                                  .FecRecibo = CDate(tbFecha.Text),
                                  .Seq = iReg,
                                  .IdFicha = tbFicha.Text,
                                  .IdFactura = pIdFactura,
                                  .FecFactura = pFecFactura,
                                  .Cobrado = pImporte,
                                  .Estado = "A",
                                  .TipFactura = pTipFactura
                                  })
                Next
            End Using

        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Mantenimiento. Error : " & ex.Message & " " & tbRecibo.Text
            Return False
        End Try

        Return True

    End Function

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) _
                                  Handles btnListar.Click, btnRetroceder.Click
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


                ' La impresion ESC/POS directa (Class_POSPrint.PrintRecibo) no funciona
                ' desde Azure: el servidor no tiene acceso a la impresora del usuario.
                ' En su lugar se abre el mismo ticket, ya generado como HTML, en una
                ' pestana nueva del navegador para que se imprima desde ahi.
                Dim html = Class_POSPrint.GenerarReciboHtmlDto(c, fp, fic, q, "RECIBOS RODAJE", letra:="Original")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

                html = Class_POSPrint.GenerarReciboHtmlDto(c, fp, fic, q, "RECIBOS RODAJE", letra:="Copia")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

            End Using
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Impresion_Recibo. Error: " & ex.Message
            pnlMensaje.Visible = True
        End Try
        tbRecibo.Focus()

    End Sub

    Private Sub EnviarNotificaciones(ByVal pFicha As String,
                                     ByVal pRecibo As Integer,
                                     ByVal pFecha As Date,
                                     ByVal pSocioNombre As String,
                                     ByVal pImporte As Decimal,
                                     ByVal pHtmlBytes As Byte())

        Dim msg = Class_RecibosNotifica.Notificar(pCompania, pFicha, "Recibo", pRecibo, pFecha, pSocioNombre, pImporte, pHtmlBytes)
        If msg <> "" Then
            lblMensaje.Text = "Impreso. Avisos: " & msg
            pnlMensaje.Visible = True
        End If

    End Sub

End Class
