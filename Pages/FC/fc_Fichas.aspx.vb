Imports Dapper

Partial Public Class fc_Fichas
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_Fichas.aspx"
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
                Dim Pad = db.Query(Of DtoFichaList)("EXEC sp_Fichas_list @IdCompania", New With {.IdCompania = pCompania}).ToList()
                rptfichas.DataSource = Pad
                rptfichas.DataBind()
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

    Function mSelecciona(ByVal pficha As String) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoFichasEdit)("EXEC sp_Fichas_edit @IdCompania, @IdFicha",
                                                 New With {.IdCompania = pCompania, .IdFicha = pficha})
                If dat IsNot Nothing Then
                    tbIdFicha.Text = dat.IdFicha
                    uc_Socios.SelectedValue = dat.IdSocio
                    tbPlaca.Text = dat.Placa
                    tbMarca.Text = dat.Marca
                    tbModelo.Text = dat.Modelo
                    tbAno.Text = dat.Ano
                    tbRodaje.Text = dat.Rodaje
                    tbLimiteCredito.Text = dat.LimiteCredito
                    uc_TipFichas.SelectedValue = dat.TipFicha
                    tbEstado.Text = dat.Estado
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

    Protected Sub rptfichasRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptfichas.ItemCommand
        If e.CommandName = "select" Then
            Dim pficha As String = e.CommandArgument.ToString()
            mSelecciona(pficha)
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnListar.Enabled = True
        End If
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Fichas_est @IdCompania, @IdFicha, @Estado",
                       New With {.IdCompania = pCompania, .IdFicha = tbIdFicha.Text, .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Fichas_est @IdCompania, @IdFicha, @Estado",
                       New With {.IdCompania = pCompania, .IdFicha = tbIdFicha.Text, .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()
        tbIdFicha.Text = Nothing
        tbPlaca.Text = Nothing
        tbMarca.Text = Nothing
        tbModelo.Text = Nothing
        tbLimiteCredito.Text = Format(1000000.0, "###,###,##0.00")
        tbAno.Text = Nothing
    End Sub

    Sub Disponibles()
        tbIdFicha.Enabled = True : tbIdFicha.ForeColor = Drawing.Color.Blue
        tbPlaca.Enabled = True : tbPlaca.ForeColor = Drawing.Color.Blue
        tbMarca.Enabled = True : tbMarca.ForeColor = Drawing.Color.Blue
        tbModelo.Enabled = True : tbModelo.ForeColor = Drawing.Color.Blue
        tbLimiteCredito.Enabled = True : tbLimiteCredito.ForeColor = Drawing.Color.Blue
        tbAno.Enabled = True : tbAno.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbIdFicha.Enabled = False : tbIdFicha.ForeColor = Drawing.Color.Red
        tbPlaca.Enabled = False : tbPlaca.ForeColor = Drawing.Color.Red
        tbMarca.Enabled = False : tbMarca.ForeColor = Drawing.Color.Red
        tbModelo.Enabled = False : tbModelo.ForeColor = Drawing.Color.Red
        tbLimiteCredito.Enabled = False : tbLimiteCredito.ForeColor = Drawing.Color.Red
        tbAno.Enabled = False : tbAno.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            refrescar()
            crearRegistro()
        Else
            tbIdFicha.Focus()
            Return
        End If
    End Sub

    Function Mantenimiento() As Boolean
        Dim sRodaje As String = If(tbIdFicha.Text >= "F-01" And tbIdFicha.Text <= "F-70", "S", "N")
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Fichas_Mant @Usuario, @Programa, @FechaUdt, @IdCompania, @IdFicha, @IdSocio, @Placa, @Marca, @Modelo, @Ano, @LimiteCredito, @Estado, @TipFicha, @Rodaje, @Lavado",
                    New With {.Usuario = Class_Seccion.Usuario,
                              .Programa = pPrograma,
                              .FechaUdt = Today.Date,
                              .IdCompania = pCompania, 
                              .IdFicha = tbIdFicha.Text,
                              .IdSocio = uc_Socios.SelectedValue, 
                              .Placa = tbPlaca.Text,
                              .Marca = tbMarca.Text, 
                              .Modelo = tbModelo.Text,
                              .Ano = tbAno.Text, 
                              .LimiteCredito = tbLimiteCredito.Text,
                              .Estado = tbEstado.Text, 
                              .TipFicha = uc_TipFichas.SelectedValue,
                              .Rodaje = sRodaje, 
                              .Lavado = "S"})
                If iRes <> 0 Then
                    lblMensaje.Text = "Actualizacion no realizada"
                    Return False
                End If
            End Using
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
        mLimpiarCampos()
        Disponibles()
        divListado.Visible = False
        divFormulario.Visible = True
        tbIdFicha.Text = ""
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True
        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        tbIdFicha.Focus()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
