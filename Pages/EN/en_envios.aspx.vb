Imports Dapper

Partial Public Class en_envios
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "en_envios.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            Envios_Pendientes()
        End If
        tbFecha.Text = Today.Date.ToString("dd/MM/yyyy")
        lblMensaje.Text = Nothing
    End Sub

    Private Sub Envios_Pendientes()
        divListado.Visible = True
        divFormulario.Visible = False
        divBotones.Visible = False

        Using db = DbConnectionFactory.CrearConexion()
            Dim q = db.Query(Of DtoEnvioFacPendiente)("EXEC sp_envEnvios_Facturas_Pendientes @IdCompania, @IdAgencia",
                New With {.IdCompania = pCompania, .IdAgencia = Class_Seccion.IdAgencia}).ToList()
            rpt_Pendientes.DataSource = q
            rpt_Pendientes.DataBind()

            Dim p = db.Query(Of DtoEnvioFacPendiente)("EXEC sp_envEnvios_Facturas_Procesados @IdCompania, @IdAgencia",
                New With {.IdCompania = pCompania, .IdAgencia = Class_Seccion.IdAgencia}).ToList()
            rpt_Procesados.DataSource = p
            rpt_Procesados.DataBind()
        End Using
    End Sub

    Private Sub refrescar()
        Try
            Envios_Pendientes()
            mLimpiarCampos()
            pnlMensaje.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de Envios no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Private Class class_Envios_Select
        Public Property Sec As Integer
        Public Property IdFactura As Integer
        Public Property NumFactura As Integer
        Public Property QuienRecibe As String
        Public Property Importe As Decimal
        Public Property Pagado As Boolean
    End Class

    Protected Sub btnSeleccionar_Click(ByVal sender As Object, ByVal e As EventArgs) _
                                        Handles btnSeleccionar.Click

        Dim chkSel As CheckBox
        Dim pSec As Integer = 0
        Dim l As New List(Of class_Envios_Select)
        Dim pMontoImporte As Decimal = 0

        For Each r As RepeaterItem In rpt_Pendientes.Items
            chkSel = r.FindControl("CheckBox1")
            If chkSel IsNot Nothing AndAlso chkSel.Checked Then

                pSec = pSec + 1
                Dim t As New class_Envios_Select
                t.Sec = pSec
                t.IdFactura = CType(r.FindControl("lblIdFactura"), Label).Text
                t.NumFactura = CType(r.FindControl("lblNumFactura"), Label).Text
                t.QuienRecibe = CType(r.FindControl("lblQuienRecibe"), Label).Text
                t.Importe = CType(r.FindControl("lblImporte"), Label).Text
                t.Pagado = CBool(CType(r.FindControl("lblPagado"), Label).Text)

                pMontoImporte += t.Importe
                l.Add(t)
            End If
        Next

        If l.Count = 0 Then
            lblMensaje.Text = "No hay Envios seleccionados..."
            pnlMensaje.Visible = True
            Return
        End If

        tbImporte.Text = pMontoImporte.ToString("n2")
        tbPagoChofer.Text = "0.00"

        divListado.Visible = False
        divFormulario.Visible = True
        divBotones.Visible = True

        rpt_EnviosSel.DataSource = l
        rpt_EnviosSel.DataBind()

    End Sub

    Private Sub mLimpiarCampos()
        tbFecha.Text = Format(Today.Date, "dd/MM/yyyy")
        Dim fecha As Date = tbFecha.Text
        ' Solo muestra el proximo numero; el definitivo se asigna al guardar (dentro de la transaccion)
        tbNumEnvio.Text = Class_Consultas.SecuenciaPeek(pCompania, "ENVIO", fecha).ToString()

        tbImporte.Text = Nothing
        tbPagoChofer.Text = Nothing
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Try
            Dim pIdEnvio As Integer = 0
            If Mantenimiento(pIdEnvio) Then
                Impresion_EnvioLote(pIdEnvio)
                refrescar()
            End If
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/btnGuardar. Error : " & ex.Message
            pnlMensaje.Visible = True
        End Try
    End Sub

    Function Mantenimiento(ByRef pIdEnvio As Integer) As Boolean

        If uc_FichasAll.SelectedValue = "0" Or String.IsNullOrWhiteSpace(uc_FichasAll.SelectedValue) Then
            lblMensaje.Text = "Debe seleccionar la Ficha que hara el traslado..."
            pnlMensaje.Visible = True
            Return False
        End If

        If uc_Choferes.SelectedValue = 0 Then
            lblMensaje.Text = "Debe seleccionar el Chofer que hara el traslado..."
            pnlMensaje.Visible = True
            Return False
        End If

        Dim pPagoChofer As Decimal = 0
        If Not Decimal.TryParse(tbPagoChofer.Text, pPagoChofer) Then
            pPagoChofer = 0
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
            Using tran = db.BeginTransaction()
                ' Numero definitivo: se genera aqui, en la misma transaccion, para no saltar la secuencia
                tbNumEnvio.Text = Class_Consultas.Secuencia(db, tran, pCompania, "ENVIO", Today.Date, Class_Seccion.Usuario).ToString()

                pIdEnvio = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_envEnvios_Mant @IdEnvio, @NumEnvio, @Fecha, @IdCompania, @IdFicha, @IdChofer, @Importe, @PagoChofer, @IdAgencia, @Estado",
                    New With {.IdEnvio = 0,
                              .NumEnvio = tbNumEnvio.Text,
                              .Fecha = Today.Date,
                              .IdCompania = pCompania,
                              .IdFicha = uc_FichasAll.SelectedValue,
                              .IdChofer = uc_Choferes.SelectedValue,
                              .Importe = CDec(tbImporte.Text),
                              .PagoChofer = pPagoChofer,
                              .IdAgencia = Class_Seccion.IdAgencia,
                              .Estado = "A"}, tran)

                For Each r As RepeaterItem In rpt_EnviosSel.Items
                    Dim pIdFactura As Integer = CType(r.FindControl("lblIdFactura"), Label).Text
                    db.Execute("EXEC sp_envEnviosDetalle_Mant @IdEnvio, @IdFactura, @Estado",
                               New With {.IdEnvio = pIdEnvio, .IdFactura = pIdFactura, .Estado = "A"}, tran)
                Next

                tran.Commit()
            End Using
            End Using

        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Mantenimiento. Error : " & ex.Message
            pnlMensaje.Visible = True
            Return False
        End Try

        Return True

    End Function

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) _
                                  Handles btnListar.Click, btnRetroceder.Click
        refrescar()
    End Sub

    Private Sub Impresion_EnvioLote(ByVal pIdEnvio As Integer)

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim c = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_Edit @IdCompania",
                                                                     New With {.IdCompania = pCompania})
                Dim cab = db.QueryFirstOrDefault(Of DtoEnvEnviosEdit)("EXEC sp_envEnvios_edit @IdCompania, @IdEnvio",
                                                                       New With {.IdCompania = pCompania, .IdEnvio = pIdEnvio})
                Dim det = db.Query(Of DtoEnvEnviosDetalleEdit)("EXEC sp_envEnviosDetalle_list @IdEnvio",
                                                                New With {.IdEnvio = pIdEnvio}).ToList()

                ' La impresion ESC/POS directa no funciona desde Azure (el servidor no
                ' tiene acceso a la impresora del usuario); se abre el ticket ya generado
                ' como HTML en una pestana nueva del navegador para que se imprima desde ahi.
                Dim html = Class_POSPrint.GenerarEnvioLoteHtml(cab, det, "LISTA DE ENVIOS", letra:="Original", compania:=c)
                Class_POSPrint.AbrirParaImprimir(Me, html)

                html = Class_POSPrint.GenerarEnvioLoteHtml(cab, det, "LISTA DE ENVIOS", letra:="Copia", compania:=c)
                Class_POSPrint.AbrirParaImprimir(Me, html)

            End Using
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Impresion_EnvioLote. Error: " & ex.Message
            pnlMensaje.Visible = True
        End Try

    End Sub

End Class
