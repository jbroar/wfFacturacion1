Imports Dapper

Partial Public Class en_Recepcion
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "en_Recepcion.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            Envios_Transito()
        End If
        lblMensaje.Text = Nothing
    End Sub

    ' Lista los traslados en transito cuya agencia destino es la que consulta.
    Private Sub Envios_Transito()
        divListado.Visible = True
        divFormulario.Visible = False
        divBotones.Visible = False

        Using db = DbConnectionFactory.CrearConexion()
            Dim q = db.Query(Of DtoEnvRecepcionList)("EXEC sp_envRecepcion_Envios_List @IdCompania, @IdAgencia",
                New With {.IdCompania = pCompania, .IdAgencia = Class_Seccion.IdAgencia}).ToList()
            rpt_Transito.DataSource = q
            rpt_Transito.DataBind()
        End Using
    End Sub

    Private Sub refrescar()
        Try
            Envios_Transito()
            pnlMensaje.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de Envios no puede ser presentada. (" & ex.Message & ")"
            pnlMensaje.Visible = True
        End Try
    End Sub

    Protected Sub rpt_Transito_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rpt_Transito.ItemCommand
        If e.CommandName <> "Ver" Then Return

        Try
            Dim pIdEnvio As Integer = CInt(e.CommandArgument)

            Using db = DbConnectionFactory.CrearConexion()
                Dim cab = db.Query(Of DtoEnvRecepcionList)("EXEC sp_envRecepcion_Envios_List @IdCompania, @IdAgencia",
                    New With {.IdCompania = pCompania, .IdAgencia = Class_Seccion.IdAgencia}).
                    FirstOrDefault(Function(x) x.IdEnvio = pIdEnvio)

                If cab Is Nothing Then
                    lblMensaje.Text = "El envio ya no esta en transito hacia esta agencia..."
                    pnlMensaje.Visible = True
                    Envios_Transito()
                    Return
                End If

                Dim det = db.Query(Of DtoEnvRecepcionDetalle)("EXEC sp_envRecepcion_Detalle_List @IdEnvio, @IdAgencia",
                    New With {.IdEnvio = pIdEnvio, .IdAgencia = Class_Seccion.IdAgencia}).ToList()

                hfIdEnvio.Value = pIdEnvio.ToString()
                tbNumEnvio.Text = cab.NumEnvio.ToString()
                tbFecha.Text = If(cab.Fecha.HasValue, cab.Fecha.Value.ToString("dd/MM/yyyy"), "")
                tbOrigen.Text = cab.DescAgenciaOrigen
                tbImporte.Text = det.Sum(Function(x) x.Importe.GetValueOrDefault()).ToString("n2")

                rpt_Detalle.DataSource = det
                rpt_Detalle.DataBind()
            End Using

            divListado.Visible = False
            divFormulario.Visible = True
            divBotones.Visible = True
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Ver. Error : " & ex.Message
            pnlMensaje.Visible = True
        End Try
    End Sub

    ' Marca como Recibido (EstadoEnvio = 3) las facturas del traslado que
    ' llegan a esta agencia; quedan disponibles para la entrega.
    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Try
            Dim pIdEnvio As Integer
            If Not Integer.TryParse(hfIdEnvio.Value, pIdEnvio) OrElse pIdEnvio = 0 Then
                lblMensaje.Text = "Debe seleccionar un envio..."
                pnlMensaje.Visible = True
                Return
            End If

            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Integer)("EXEC sp_envRecepcion_Recibir @IdEnvio, @IdAgencia",
                    New With {.IdEnvio = pIdEnvio, .IdAgencia = Class_Seccion.IdAgencia})
            End Using

            refrescar()
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/btnGuardar. Error : " & ex.Message
            pnlMensaje.Visible = True
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) _
                                  Handles btnListar.Click, btnRetroceder.Click
        refrescar()
    End Sub

End Class
