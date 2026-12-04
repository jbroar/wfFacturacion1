Imports Dapper

Partial Public Class fc_Medidas
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_Medidas.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        lblMensaje.Text = Nothing

        If Not Page.IsPostBack Then
            refrescar()
        End If
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim Pad = db.Query(Of dtoMedidasList)("EXEC sp_Medidas_list_edit @IdCompania, @IdMedida",
                                   New With {.IdCompania = pCompania, .IdMedida = 0}).ToList()
                rpt_Medidas.DataSource = Pad
                rpt_Medidas.DataBind()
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

        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Function mSelecciona(ByVal pIdMedida As Integer) As Boolean
        Try
            btnEditar.Visible = True
            btnListar.Enabled = True

            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoMedidasListEdit)("EXEC sp_Medidas_list_edit @IdCompania, @IdMedida",
                                                 New With {.IdCompania = pCompania, .IdMedida = pIdMedida})
                If dat IsNot Nothing Then
                    tbIdMedida.Text = dat.IdMedida
                    tbNoTanque.Text = dat.NoTanque
                    tbMedidaTanque.Text = dat.MedidaTanque
                    uc_TipCombustibles.SelectedValue = dat.TipCombustible
                    tbFecMedida.Text = ClsFunciones.ParseFecha(dat.FecMedida).ToString("yyyy-MM-dd")
                    tbBombaIni.Text = dat.BombaIni
                    tbBombaFin.Text = dat.BombaFin
                    tbTanqueIni.Text = dat.TanqueIni
                    tbTanqueFin.Text = dat.TanqueFin
                    tbPrecio.Text = dat.Precio
                    lblEstado.Text = dat.DescEstado

                    If dat.Estado <> "A" Then
                        lblEstado.ForeColor = Drawing.Color.Red
                        btnActivar.Visible = True
                        btnInactivar.Visible = False
                        NoDisponibles()
                    Else
                        lblEstado.ForeColor = Drawing.Color.Blue
                        btnActivar.Visible = False
                        btnInactivar.Visible = True
                        btnEditar.Visible = False
                        btnGuardar.Visible = True
                        Disponibles()
                    End If

                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptMedidasRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_Medidas.ItemCommand
        If e.CommandName = "select" Then
            Dim pIdMedida As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
            mSelecciona(pIdMedida)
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
            db.Execute("EXEC sp_Medidas_est @IdCompania, @IdMedida, @Estado",
                       New With {.IdCompania = pCompania, .IdMedida = tbIdMedida.Text, .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Medidas_est @IdCompania, @IdMedida, @Estado",
                       New With {.IdCompania = pCompania, .IdMedida = tbIdMedida.Text, .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()
        tbIdMedida.Text = Nothing
        tbNoTanque.Text = Nothing
        tbMedidaTanque.Text = Nothing
        tbFecMedida.Text = Nothing
        tbBombaIni.Text = Nothing
        tbBombaFin.Text = Nothing
        tbTanqueIni.Text = Nothing
        tbTanqueFin.Text = Nothing
        tbPrecio.Text = Nothing
    End Sub

    Sub Disponibles()
        tbIdMedida.Enabled = True : tbIdMedida.ForeColor = Drawing.Color.Blue
        tbNoTanque.Enabled = True : tbNoTanque.ForeColor = Drawing.Color.Blue
        tbMedidaTanque.Enabled = True : tbMedidaTanque.ForeColor = Drawing.Color.Blue
        tbFecMedida.Enabled = True : tbFecMedida.ForeColor = Drawing.Color.Blue
        tbBombaIni.Enabled = True : tbBombaIni.ForeColor = Drawing.Color.Blue
        tbBombaFin.Enabled = True : tbBombaFin.ForeColor = Drawing.Color.Blue
        tbTanqueIni.Enabled = True : tbTanqueIni.ForeColor = Drawing.Color.Blue
        tbTanqueFin.Enabled = True : tbTanqueFin.ForeColor = Drawing.Color.Blue
        tbPrecio.Enabled = True : tbPrecio.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbIdMedida.Enabled = False : tbIdMedida.ForeColor = Drawing.Color.Red
        tbNoTanque.Enabled = False : tbNoTanque.ForeColor = Drawing.Color.Red
        tbMedidaTanque.Enabled = False : tbMedidaTanque.ForeColor = Drawing.Color.Red
        tbFecMedida.Enabled = False : tbFecMedida.ForeColor = Drawing.Color.Red
        tbBombaIni.Enabled = False : tbBombaIni.ForeColor = Drawing.Color.Red
        tbBombaFin.Enabled = False : tbBombaFin.ForeColor = Drawing.Color.Red
        tbTanqueIni.Enabled = False : tbTanqueIni.ForeColor = Drawing.Color.Red
        tbTanqueFin.Enabled = False : tbTanqueFin.ForeColor = Drawing.Color.Red
        tbPrecio.Enabled = False : tbPrecio.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Mantenimiento()
    End Sub

    Function Mantenimiento() As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Medidas_Mant @IdCompania, @IdMedida, @NoTanque, @MedidaTanque, @TipCombustible, @FecMedida, @BombaIni, @BombaFin, @TanqueIni, @TanqueFin, @Precio, @Estado",
                    New With {.IdCompania = pCompania, .IdMedida = tbIdMedida.Text,
                              .NoTanque = tbNoTanque.Text, .MedidaTanque = tbMedidaTanque.Text,
                              .TipCombustible = uc_TipCombustibles.SelectedValue,
                              .FecMedida = CDate(tbFecMedida.Text), .BombaIni = tbBombaIni.Text,
                              .BombaFin = tbBombaFin.Text, .TanqueIni = tbTanqueIni.Text,
                              .TanqueFin = tbTanqueFin.Text, .Precio = tbPrecio.Text, .Estado = "A"})
                If iRes <> 0 Then
                    lblMensaje.Text = "Actualizacion no realizada"
                    Return False
                End If
            End Using
            refrescar()
            crearRegistro()
            tbIdMedida.Focus()
        Catch ex As Exception
            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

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
    End Sub

    Sub crearRegistro()
        Disponibles()
        divListado.Visible = False
        divFormulario.Visible = True

        Using db = DbConnectionFactory.CrearConexion()
            Dim pRec As Integer = db.ExecuteScalar(Of Integer)(
                "DECLARE @r INT; EXEC @r = spMax_ID @IdCompania, @Tabla, @Fecha; SELECT ISNULL(@r, 0)",
                New With {.IdCompania = pCompania, .Tabla = "medidas", .Fecha = Date.Today})
            tbIdMedida.Text = pRec + 1
        End Using

        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True
        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
