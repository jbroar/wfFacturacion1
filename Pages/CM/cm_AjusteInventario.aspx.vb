Imports Dapper

Partial Public Class cm_AjusteInventario
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "cm_AjusteInventario.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        lblMensaje.Text = Nothing

        If Not Page.IsPostBack Then
            CargarProductos()
            CargarHistorial()
        End If
    End Sub

    Private Sub CargarProductos()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoProductosSelect)(
                    "EXEC sp_Productos_select @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()
                drpProducto.Items.Clear()
                drpProducto.Items.Add(New Web.UI.WebControls.ListItem("-- Seleccione producto --", "0"))
                For Each p In lista
                    drpProducto.Items.Add(New Web.UI.WebControls.ListItem(p.Descripcion, p.IdProducto.ToString))
                Next
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error: " & ex.Message
        End Try
    End Sub

    Private Sub CargarHistorial()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoAjusteInventarioList)(
                    "EXEC sp_AjusteInventario_list @IdCompania, @Filas",
                    New With {.IdCompania = pCompania, .Filas = 50}).ToList()
                rptAjustes.DataSource = lista
                rptAjustes.DataBind()
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error: " & ex.Message
        End Try
    End Sub

    Private Sub drpProducto_SelectedIndexChanged(sender As Object, e As EventArgs) Handles drpProducto.SelectedIndexChanged
        If drpProducto.SelectedValue = "0" Then
            divInfoProducto.Visible = False
            Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim prod = db.QueryFirstOrDefault(Of dtoProductosEdit)(
                    "EXEC sp_Productos_edit @IdCompania, @IdProducto",
                    New With {.IdCompania = pCompania, .IdProducto = drpProducto.SelectedValue})
                If prod IsNot Nothing Then
                    lblStockActual.Text = prod.StockActual.ToString("N2")
                    lblStockActual.ForeColor = If(prod.StockActual <= prod.StockMinimo,
                        Drawing.Color.Red, Drawing.Color.DarkGreen)
                    lblStockMinimo.Text = prod.StockMinimo.ToString("N2")
                    divInfoProducto.Visible = True
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error: " & ex.Message
        End Try
    End Sub

    Protected Sub btnAplicar_Click(sender As Object, e As EventArgs) Handles btnAplicar.Click
        If drpProducto.SelectedValue = "0" Then
            lblMensaje.Text = "Debe seleccionar un producto."
            pnlMensaje.Visible = True
            Return
        End If

        Dim cant As Decimal = 0
        If Not Decimal.TryParse(tbCantidad.Text.Replace(",", ""), cant) OrElse cant <= 0 Then
            lblMensaje.Text = "La cantidad debe ser un número mayor a cero."
            pnlMensaje.Visible = True
            Return
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim result = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_AjusteInventario_insertar @pPrograma, @pUsuario, @IdCompania, @IdProducto, @TipoAjuste, @Cantidad, @Comentario",
                    New With {
                        .pPrograma = pPrograma,
                        .pUsuario = Class_Seccion.Usuario,
                        .IdCompania = pCompania,
                        .IdProducto = drpProducto.SelectedValue,
                        .TipoAjuste = drpTipoAjuste.SelectedValue,
                        .Cantidad = cant,
                        .Comentario = tbComentario.Text.Trim
                    })

                Select Case result
                    Case 0
                        lblMensaje.Text = "Ajuste aplicado correctamente."
                        pnlMensaje.CssClass = "alert alert-success"
                        ' Refrescar stock actual del producto seleccionado
                        Dim prod = db.QueryFirstOrDefault(Of dtoProductosEdit)(
                            "EXEC sp_Productos_edit @IdCompania, @IdProducto",
                            New With {.IdCompania = pCompania, .IdProducto = drpProducto.SelectedValue})
                        If prod IsNot Nothing Then
                            lblStockActual.Text = prod.StockActual.ToString("N2")
                            lblStockActual.ForeColor = If(prod.StockActual <= prod.StockMinimo,
                                Drawing.Color.Red, Drawing.Color.DarkGreen)
                            divInfoProducto.Visible = True
                        End If
                        tbCantidad.Text = "1"
                        tbComentario.Text = ""
                    Case -1
                        lblMensaje.Text = "La cantidad debe ser mayor a cero."
                        pnlMensaje.CssClass = "alert alert-warning"
                    Case -2
                        lblMensaje.Text = "Producto no encontrado."
                        pnlMensaje.CssClass = "alert alert-danger"
                    Case -3
                        lblMensaje.Text = "Stock insuficiente para aplicar la salida."
                        pnlMensaje.CssClass = "alert alert-danger"
                    Case Else
                        lblMensaje.Text = "Error desconocido al aplicar el ajuste."
                        pnlMensaje.CssClass = "alert alert-danger"
                End Select
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al aplicar ajuste. (" & ex.Message & ")"
            pnlMensaje.CssClass = "alert alert-danger"
        End Try

        CargarHistorial()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
