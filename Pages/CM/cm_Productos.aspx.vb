Imports Dapper

Partial Public Class cm_Productos
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "cm_Productos.aspx"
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
                Dim lista = db.Query(Of dtoProductosList)(
                    "EXEC sp_Productos_list @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()
                rptProductos.DataSource = lista
                rptProductos.DataBind()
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

    Function mSelecciona(ByVal pId As Integer) As Boolean
        Try
            btnEditar.Visible = True
            btnListar.Enabled = True
            NoDisponibles()

            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoProductosEdit)(
                    "EXEC sp_Productos_edit @IdCompania, @IdProducto",
                    New With {.IdCompania = pCompania, .IdProducto = pId})
                If dat IsNot Nothing Then
                    tbIdProducto.Text = dat.IdProducto
                    tbCodigo.Text = dat.Codigo
                    tbDescripcion.Text = dat.Descripcion
                    CallByName(uc_CatProductos, "SelectedValue", CallType.Set, dat.IdCategoria.ToString)
                    CallByName(uc_MarcasProductos, "SelectedValue", CallType.Set, dat.IdMarca.ToString)
                    tbTipMedida.Text = dat.TipMedida
                    tbPrecioCompra.Text = dat.PrecioCompra.ToString("N2")
                    tbPrecioVenta.Text = dat.PrecioVenta.ToString("N2")
                    tbITBIS.Text = dat.ITBIS.ToString("N2")
                    tbStockMinimo.Text = dat.StockMinimo.ToString("N2")
                    tbStockReorden.Text = dat.StockReorden.ToString("N2")
                    tbStockActual.Text = dat.StockActual.ToString("N2")
                    lblEstado.Text = dat.DescEstado

                    If dat.Estado = "I" Then
                        lblEstado.ForeColor = Drawing.Color.Red
                        btnActivar.Visible = True
                        btnInactivar.Visible = False
                    Else
                        lblEstado.ForeColor = Drawing.Color.Blue
                        btnActivar.Visible = False
                        btnInactivar.Visible = True
                    End If
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptProductos_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptProductos.ItemCommand
        If e.CommandName = "select" Then
            Dim pId As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
            mSelecciona(pId)
            NoDisponibles()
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
            db.Execute("EXEC sp_Productos_est @IdCompania, @IdProducto, @Estado",
                       New With {.IdCompania = pCompania, .IdProducto = tbIdProducto.Text, .Estado = "A"})
        End Using
        refrescar()
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Productos_est @IdCompania, @IdProducto, @Estado",
                       New With {.IdCompania = pCompania, .IdProducto = tbIdProducto.Text, .Estado = "I"})
        End Using
        refrescar()
    End Sub

    Private Sub mLimpiarCampos()
        tbIdProducto.Text = Nothing
        tbCodigo.Text = Nothing
        tbDescripcion.Text = Nothing
        tbTipMedida.Text = Nothing
        tbPrecioCompra.Text = "0.00"
        tbPrecioVenta.Text = "0.00"
        tbITBIS.Text = Class_Seccion.PorcITBIS.ToString("0.00")
        tbStockMinimo.Text = "0.00"
        tbStockReorden.Text = "0.00"
        tbStockActual.Text = "0.00"
    End Sub

    Sub Disponibles()
        tbCodigo.Enabled = True : tbCodigo.ForeColor = Drawing.Color.Blue
        tbDescripcion.Enabled = True : tbDescripcion.ForeColor = Drawing.Color.Blue
        tbTipMedida.Enabled = True : tbTipMedida.ForeColor = Drawing.Color.Blue
        tbPrecioCompra.Enabled = True : tbPrecioCompra.ForeColor = Drawing.Color.Blue
        tbPrecioVenta.Enabled = True : tbPrecioVenta.ForeColor = Drawing.Color.Blue
        tbITBIS.Enabled = True : tbITBIS.ForeColor = Drawing.Color.Blue
        tbStockMinimo.Enabled = True : tbStockMinimo.ForeColor = Drawing.Color.Blue
        tbStockReorden.Enabled = True : tbStockReorden.ForeColor = Drawing.Color.Blue
    End Sub

    Sub NoDisponibles()
        tbCodigo.Enabled = False : tbCodigo.ForeColor = Drawing.Color.Red
        tbDescripcion.Enabled = False : tbDescripcion.ForeColor = Drawing.Color.Red
        tbTipMedida.Enabled = False : tbTipMedida.ForeColor = Drawing.Color.Red
        tbPrecioCompra.Enabled = False : tbPrecioCompra.ForeColor = Drawing.Color.Red
        tbPrecioVenta.Enabled = False : tbPrecioVenta.ForeColor = Drawing.Color.Red
        tbITBIS.Enabled = False : tbITBIS.ForeColor = Drawing.Color.Red
        tbStockMinimo.Enabled = False : tbStockMinimo.ForeColor = Drawing.Color.Red
        tbStockReorden.Enabled = False : tbStockReorden.ForeColor = Drawing.Color.Red
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Mantenimiento() Then
            refrescar()
            crearRegistro()
            tbCodigo.Focus()
        End If
    End Sub

    Function Mantenimiento() As Boolean
        If tbCodigo.Text.Trim = String.Empty Then
            lblMensaje.Text = "Debe ingresar el codigo del producto."
            Return False
        End If
        If tbDescripcion.Text.Trim = String.Empty Then
            lblMensaje.Text = "Debe ingresar la descripcion."
            Return False
        End If

        Dim dPrecioCompra As Decimal = 0
        Dim dPrecioVenta As Decimal = 0
        Dim dITBIS As Decimal = 18
        Dim dStockMin As Decimal = 0
        Dim dStockReord As Decimal = 0

        If Not Decimal.TryParse(tbPrecioCompra.Text.Replace(",", ""), dPrecioCompra) Then
            lblMensaje.Text = "Precio de compra invalido."
            Return False
        End If
        If Not Decimal.TryParse(tbPrecioVenta.Text.Replace(",", ""), dPrecioVenta) Then
            lblMensaje.Text = "Precio de venta invalido."
            Return False
        End If
        Decimal.TryParse(tbITBIS.Text.Replace(",", ""), dITBIS)
        Decimal.TryParse(tbStockMinimo.Text.Replace(",", ""), dStockMin)
        Decimal.TryParse(tbStockReorden.Text.Replace(",", ""), dStockReord)

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim existe As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Productos_exist @IdCompania, @IdProducto",
                    New With {.IdCompania = pCompania, .IdProducto = tbIdProducto.Text})

                Dim iRes As Integer
                If existe = 0 Then
                    iRes = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_Productos_insert @pPrograma, @pUsuario, @IdCompania, @Codigo, @Descripcion, @IdCategoria, @IdMarca, @TipMedida, @PrecioCompra, @PrecioVenta, @ITBIS, @StockMinimo, @StockReorden, @Estado",
                        New With {.pPrograma = pPrograma, .pUsuario = Class_Seccion.Usuario,
                                  .IdCompania = pCompania,
                                  .Codigo = tbCodigo.Text.Trim.ToUpper,
                                  .Descripcion = tbDescripcion.Text.Trim.ToUpper,
                                  .IdCategoria = CStr(CallByName(uc_CatProductos, "SelectedValue", CallType.Get)),
                                  .IdMarca = CStr(CallByName(uc_MarcasProductos, "SelectedValue", CallType.Get)),
                                  .TipMedida = tbTipMedida.Text.Trim.ToUpper,
                                  .PrecioCompra = dPrecioCompra,
                                  .PrecioVenta = dPrecioVenta,
                                  .ITBIS = dITBIS,
                                  .StockMinimo = dStockMin,
                                  .StockReorden = dStockReord,
                                  .Estado = "A"})
                Else
                    iRes = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_Productos_update @pPrograma, @pUsuario, @IdCompania, @IdProducto, @Codigo, @Descripcion, @IdCategoria, @IdMarca, @TipMedida, @PrecioCompra, @PrecioVenta, @ITBIS, @StockMinimo, @StockReorden, @Estado",
                        New With {.pPrograma = pPrograma, .pUsuario = Class_Seccion.Usuario,
                                  .IdCompania = pCompania,
                                  .IdProducto = tbIdProducto.Text,
                                  .Codigo = tbCodigo.Text.Trim.ToUpper,
                                  .Descripcion = tbDescripcion.Text.Trim.ToUpper,
                                  .IdCategoria = CStr(CallByName(uc_CatProductos, "SelectedValue", CallType.Get)),
                                  .IdMarca = CStr(CallByName(uc_MarcasProductos, "SelectedValue", CallType.Get)),
                                  .TipMedida = tbTipMedida.Text.Trim.ToUpper,
                                  .PrecioCompra = dPrecioCompra,
                                  .PrecioVenta = dPrecioVenta,
                                  .ITBIS = dITBIS,
                                  .StockMinimo = dStockMin,
                                  .StockReorden = dStockReord,
                                  .Estado = "A"})
                End If

                If iRes = -1 Then
                    lblMensaje.Text = "El codigo ya esta en uso por otro producto."
                    Return False
                End If
                If iRes <> 0 Then
                    lblMensaje.Text = "Actualizacion no realizada."
                    Return False
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al guardar registro. (" & ex.Message & ")"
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
        tbIdProducto.Text = "0"
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True
        mLimpiarCampos()
        tbIdProducto.Text = "0"
        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        btnActivar.Visible = False
        btnInactivar.Visible = False
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
