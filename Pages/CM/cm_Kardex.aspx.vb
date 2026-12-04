Imports Dapper

Partial Public Class cm_Kardex
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            CargarProductos()
            tbFecDesde.Text = Format(New Date(Today.Year, Today.Month, 1), "yyyy-MM-dd")
            tbFecHasta.Text = Format(Today.Date, "yyyy-MM-dd")
        End If

        lblMensaje.Text = Nothing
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
        End Try
    End Sub

    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        If drpProducto.SelectedValue = "0" Then
            lblMensaje.Text = "Debe seleccionar un producto."
            divResultados.Visible = False
            Return
        End If

        Dim fecDesde As Date = Nothing
        Dim fecHasta As Date = Nothing

        If tbFecDesde.Text.Trim <> "" Then
            If Not Date.TryParseExact(tbFecDesde.Text, "dd/MM/yyyy",
                    System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, fecDesde) Then
                lblMensaje.Text = "Fecha desde inválida."
                Return
            End If
        End If

        If tbFecHasta.Text.Trim <> "" Then
            If Not Date.TryParseExact(tbFecHasta.Text, "dd/MM/yyyy",
                    System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, fecHasta) Then
                lblMensaje.Text = "Fecha hasta inválida."
                Return
            End If
        End If

        Try
            Dim pIdProducto = CInt(drpProducto.SelectedValue)
            Using db = DbConnectionFactory.CrearConexion()
                Dim kardex = db.Query(Of dtoKardexList)(
                    "EXEC sp_Kardex_list @IdCompania, @IdProducto, @FecDesde, @FecHasta",
                    New With {
                        .IdCompania = pCompania,
                        .IdProducto = pIdProducto,
                        .FecDesde = If(fecDesde = Nothing, CType(DBNull.Value, Object), fecDesde),
                        .FecHasta = If(fecHasta = Nothing, CType(DBNull.Value, Object), fecHasta)
                    }).ToList()

                rptKardex.DataSource = kardex
                rptKardex.DataBind()

                ' Info del producto
                Dim prod = db.QueryFirstOrDefault(Of dtoProductosEdit)(
                    "EXEC sp_Productos_edit @IdCompania, @IdProducto",
                    New With {.IdCompania = pCompania, .IdProducto = pIdProducto})
                If prod IsNot Nothing Then
                    lblProducto.Text = prod.Codigo & " - " & prod.Descripcion
                    lblStockActual.Text = prod.StockActual.ToString("N2")
                    lblStockActual.ForeColor = If(prod.StockActual <= prod.StockMinimo,
                        Drawing.Color.Red, Drawing.Color.Green)
                End If

                lblPeriodo.Text = If(tbFecDesde.Text <> "", ClsFunciones.FechaDMA(tbFecDesde.Text), "inicio") &
                                  " al " & If(tbFecHasta.Text <> "", ClsFunciones.FechaDMA(tbFecHasta.Text), "hoy")
                lblTotalMovimientos.Text = kardex.Count.ToString & " registro(s)"
                divResultados.Visible = True
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al consultar kardex. (" & ex.Message & ")"
            divResultados.Visible = False
        End Try
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
