Imports Dapper

Partial Public Class fc_Compras
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_Compras.aspx"
    Dim pCompania As Integer

    ' True mientras el documento es nuevo: el numero mostrado es tentativo (peek)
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

        lblMensaje.Text = Nothing

        If Not Page.IsPostBack Then
            refrescar()
        End If
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim Pad = db.Query(Of dtoComprasList)("EXEC sp_Compras_list @IdCompania",
                                   New With {.IdCompania = pCompania}).ToList()
                rpt_Compras.DataSource = Pad
                rpt_Compras.DataBind()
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

    Function mSelecciona(ByVal pIdCompra As Integer, ByVal pFecCompra As String) As Boolean
        Try
            btnEditar.Visible = True
            btnListar.Enabled = True

            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoComprasEdit)("EXEC sp_Compras_edit @IdCompania, @IdCompra, @FecCompra",
                                                 New With {.IdCompania = pCompania, .IdCompra = pIdCompra, .FecCompra = ClsFunciones.ParseFecha(pFecCompra)})
                If dat IsNot Nothing Then
                    EsNuevo = False
                    tbIdCompra.ReadOnly = False
                    tbIdCompra.Text = dat.IdCompra
                    tbFecCompra.Text = ClsFunciones.ParseFecha(dat.FecCompra).ToString("yyyy-MM-dd")
                    tbIdFactura.Text = dat.IdFactura
                    tbFecFactura.Text = ClsFunciones.ParseFecha(dat.FecFactura).ToString("yyyy-MM-dd")
                    tbSuplidor.Text = dat.Suplidor
                    uc_Partes.SelectedValue = dat.IdParte
                    tbCantidad.Text = dat.Cantidad
                    tbPrecioCompra.Text = dat.PrecioCompra
                    tbImporte.Text = (CDbl(dat.Cantidad) * CDbl(dat.PrecioCompra)).ToString("n")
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

    Protected Sub rptComprasRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_Compras.ItemCommand
        If e.CommandName = "select" Then
            Dim commandArgs() As String = e.CommandArgument.ToString().Split(New Char() {","c})
            Dim pIdCompra As Integer = CInt(commandArgs(0))
            Dim pFecCompra As String = commandArgs(1)
            mSelecciona(pIdCompra, pFecCompra)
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
            db.Execute("EXEC sp_Compras_est @IdCompania, @IdCompra, @FecCompra, @Estado",
                       New With {.IdCompania = pCompania, .IdCompra = tbIdCompra.Text,
                                 .FecCompra = CDate(tbFecCompra.Text), .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Compras_est @IdCompania, @IdCompra, @FecCompra, @Estado",
                       New With {.IdCompania = pCompania, .IdCompra = tbIdCompra.Text,
                                 .FecCompra = CDate(tbFecCompra.Text), .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()
        EsNuevo = False
        tbIdCompra.ReadOnly = False
        tbIdCompra.Text = Nothing
        tbFecCompra.Text = Nothing
        tbIdFactura.Text = Nothing
        tbFecFactura.Text = Nothing
        tbSuplidor.Text = Nothing
        tbCantidad.Text = Nothing
        tbPrecioCompra.Text = Nothing
        tbImporte.Text = Nothing
    End Sub

    Sub Disponibles()
        tbIdCompra.Enabled = True : tbIdCompra.ForeColor = Drawing.Color.Blue
        tbFecCompra.Enabled = True : tbFecCompra.ForeColor = Drawing.Color.Blue
        tbIdFactura.Enabled = True : tbIdFactura.ForeColor = Drawing.Color.Blue
        tbFecFactura.Enabled = True : tbFecFactura.ForeColor = Drawing.Color.Blue
        tbSuplidor.Enabled = True : tbSuplidor.ForeColor = Drawing.Color.Blue
        tbCantidad.Enabled = True : tbCantidad.ForeColor = Drawing.Color.Blue
        tbPrecioCompra.Enabled = True : tbPrecioCompra.ForeColor = Drawing.Color.Blue
        tbImporte.Enabled = True : tbImporte.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbIdCompra.Enabled = False : tbIdCompra.ForeColor = Drawing.Color.Red
        tbFecCompra.Enabled = False : tbFecCompra.ForeColor = Drawing.Color.Red
        tbIdFactura.Enabled = False : tbIdFactura.ForeColor = Drawing.Color.Red
        tbFecFactura.Enabled = False : tbFecFactura.ForeColor = Drawing.Color.Red
        tbSuplidor.Enabled = False : tbSuplidor.ForeColor = Drawing.Color.Red
        tbCantidad.Enabled = False : tbCantidad.ForeColor = Drawing.Color.Red
        tbPrecioCompra.Enabled = False : tbPrecioCompra.ForeColor = Drawing.Color.Red
        tbImporte.Enabled = False : tbImporte.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Mantenimiento()
    End Sub

    Function Mantenimiento() As Boolean
        Try
            Dim fecCompra As Date = CDate(tbFecCompra.Text)
            Dim fecFactura As Date = CDate(tbFecFactura.Text)
            Using db = DbConnectionFactory.CrearConexion()
            Using tran = db.BeginTransaction()
                ' Numero definitivo: se genera aqui, en la misma transaccion, para no saltar la secuencia
                If EsNuevo Then
                    tbIdCompra.Text = Class_Consultas.Secuencia(db, tran, pCompania, "COMPRA", fecCompra, Class_Seccion.Usuario).ToString()
                End If

                Dim existe As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Compras_exist @IdCompania, @IdCompra, @FecCompra",
                    New With {.IdCompania = pCompania, .IdCompra = tbIdCompra.Text, .FecCompra = fecCompra}, tran)

                Dim iRes As Integer
                If existe = 0 Then
                    iRes = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_Compras_insert @IdCompania, @IdCompra, @FecCompra, @IdFactura, @FecFactura, @Suplidor, @IdParte, @Cantidad, @PrecioCompra, @Estado",
                        New With {.IdCompania = pCompania, .IdCompra = tbIdCompra.Text,
                                  .FecCompra = fecCompra, .IdFactura = tbIdFactura.Text,
                                  .FecFactura = fecFactura, .Suplidor = tbSuplidor.Text,
                                  .IdParte = uc_Partes.SelectedValue, .Cantidad = tbCantidad.Text,
                                  .PrecioCompra = tbPrecioCompra.Text, .Estado = "A"}, tran)
                Else
                    iRes = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_Compras_update @IdCompania, @IdCompra, @FecCompra, @IdFactura, @FecFactura, @Suplidor, @IdParte, @Cantidad, @PrecioCompra, @Estado",
                        New With {.IdCompania = pCompania, .IdCompra = tbIdCompra.Text,
                                  .FecCompra = fecCompra, .IdFactura = tbIdFactura.Text,
                                  .FecFactura = fecFactura, .Suplidor = tbSuplidor.Text,
                                  .IdParte = uc_Partes.SelectedValue, .Cantidad = tbCantidad.Text,
                                  .PrecioCompra = tbPrecioCompra.Text, .Estado = "A"}, tran)
                End If

                If iRes <> 0 Then
                    tran.Rollback()
                    lblMensaje.Text = "Actualizacion no realizada"
                    Return False
                End If

                tran.Commit()
            End Using
            End Using
            refrescar()
            crearRegistro()
            tbIdCompra.Focus()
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

        tbFecCompra.Text = Format(Today.Date, "yyyy-MM-dd")
        Dim fecha As Date = CDate(tbFecCompra.Text)
        ' Solo muestra el proximo numero; el definitivo se asigna al guardar
        tbIdCompra.Text = Class_Consultas.SecuenciaPeek(pCompania, "COMPRA", fecha).ToString()
        tbIdCompra.ReadOnly = True
        EsNuevo = True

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

    Private Sub tbCantidad_TextChanged(sender As Object, e As EventArgs) Handles tbCantidad.TextChanged, tbPrecioCompra.TextChanged
        If tbCantidad.Text <> Nothing And tbPrecioCompra.Text <> Nothing Then
            If CDbl(tbCantidad.Text) > 0 And CDbl(tbPrecioCompra.Text) > 0 Then
                tbImporte.Text = (CDbl(tbCantidad.Text) * CDbl(tbPrecioCompra.Text)).ToString("n")
            End If
        End If
    End Sub

End Class
