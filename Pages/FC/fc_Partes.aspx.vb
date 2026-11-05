Imports Dapper

Partial Public Class fc_Partes
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_Partes.aspx"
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
                Dim Pad = db.Query(Of DtoParteList)("EXEC sp_Partes_list @IdCompania", New With {.IdCompania = pCompania}).ToList()
                rpt_Partes.DataSource = Pad
                rpt_Partes.DataBind()
            End Using

            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            pnlMensaje.Visible = False
            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnEditar.Visible = False
            btnGuardar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Function mSelecciona(ByVal pParte As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoPartesEdit)("EXEC sp_Partes_edit @IdCompania, @IdParte",
                                                 New With {.IdCompania = pCompania, .IdParte = pParte})
                If dat IsNot Nothing Then
                    tbIdParte.Text = dat.IdParte
                    tbDescripcion.Text = dat.Descripcion
                    tbTipMedida.Text = dat.TipMedida
                    tbPrecioCompra.Text = dat.PrecioCompra
                    tbPrecioVenta.Text = dat.PrecioVenta
                    tbCantMinima.Text = dat.CantMinima
                    tbCantReorden.Text = dat.CantReorden
                    tbCantExistente.Text = dat.CantExistente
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

    Protected Sub rptPartesRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_Partes.ItemCommand
        If e.CommandName = "select" Then
            Dim pParte As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
            mSelecciona(pParte)
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnListar.Enabled = True
        End If
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Partes_est @IdCompania, @IdParte, @Estado",
                       New With {.IdCompania = pCompania, .IdParte = tbIdParte.Text, .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Partes_est @IdCompania, @IdParte, @Estado",
                       New With {.IdCompania = pCompania, .IdParte = tbIdParte.Text, .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()
        tbIdParte.Text = Nothing
        tbDescripcion.Text = Nothing
        tbTipMedida.Text = Nothing
        tbPrecioCompra.Text = Nothing
        tbPrecioVenta.Text = Nothing
        tbCantMinima.Text = Nothing
        tbCantReorden.Text = Nothing
        tbCantExistente.Text = Nothing
    End Sub

    Sub Disponibles()
        tbIdParte.Enabled = True : tbIdParte.ForeColor = Drawing.Color.Blue
        tbDescripcion.Enabled = True : tbDescripcion.ForeColor = Drawing.Color.Blue
        tbTipMedida.Enabled = True : tbTipMedida.ForeColor = Drawing.Color.Blue
        tbPrecioCompra.Enabled = True : tbPrecioCompra.ForeColor = Drawing.Color.Blue
        tbPrecioVenta.Enabled = True : tbPrecioVenta.ForeColor = Drawing.Color.Blue
        tbCantMinima.Enabled = True : tbCantMinima.ForeColor = Drawing.Color.Blue
        tbCantReorden.Enabled = True : tbCantReorden.ForeColor = Drawing.Color.Blue
        tbCantExistente.Enabled = True : tbCantExistente.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbIdParte.Enabled = False : tbIdParte.ForeColor = Drawing.Color.Red
        tbDescripcion.Enabled = False : tbDescripcion.ForeColor = Drawing.Color.Red
        tbTipMedida.Enabled = False : tbTipMedida.ForeColor = Drawing.Color.Red
        tbPrecioCompra.Enabled = False : tbPrecioCompra.ForeColor = Drawing.Color.Red
        tbPrecioVenta.Enabled = False : tbPrecioVenta.ForeColor = Drawing.Color.Red
        tbCantMinima.Enabled = False : tbCantMinima.ForeColor = Drawing.Color.Red
        tbCantReorden.Enabled = False : tbCantReorden.ForeColor = Drawing.Color.Red
        tbCantExistente.Enabled = False : tbCantExistente.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            refrescar()
            crearRegistro()
        Else
            tbIdParte.Focus()
            Return
        End If
    End Sub

    Function Mantenimiento() As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Partes_Mant @IdCompania, @IdParte, @Descripcion, @TipMedida, @PrecioCompra, @PrecioVenta, @CantMinima, @CantReorden, @CantExistente, @Estado",
                    New With {.IdCompania = pCompania,
                              .IdParte = tbIdParte.Text,
                              .Descripcion = tbDescripcion.Text,
                              .TipMedida = tbTipMedida.Text,
                              .PrecioCompra = tbPrecioCompra.Text,
                              .PrecioVenta = tbPrecioVenta.Text,
                              .CantMinima = tbCantMinima.Text,
                              .CantReorden = tbCantReorden.Text,
                              .CantExistente = tbCantExistente.Text,
                              .Estado = "A"})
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
        Disponibles()
        divListado.Visible = False
        divFormulario.Visible = True
        tbIdParte.Text = Nothing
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
