Imports Dapper
Imports System.Linq

Partial Public Class cm_StockActual
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            CargarFiltros()
            Buscar()
        End If

        lblMensaje.Text = Nothing
    End Sub

    Private Sub CargarFiltros()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim cats = db.Query(Of dtoCatProductosSelect)(
                    "EXEC sp_CatProductos_select @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()
                drpCategoria.Items.Clear()
                drpCategoria.Items.Add(New Web.UI.WebControls.ListItem("-- Todas --", "0"))
                For Each c In cats
                    drpCategoria.Items.Add(New Web.UI.WebControls.ListItem(c.Descripcion, c.IdCategoria.ToString))
                Next

                Dim marcas = db.Query(Of dtoMarcasProductosSelect)(
                    "EXEC sp_MarcasProductos_select @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()
                drpMarca.Items.Clear()
                drpMarca.Items.Add(New Web.UI.WebControls.ListItem("-- Todas --", "0"))
                For Each m In marcas
                    drpMarca.Items.Add(New Web.UI.WebControls.ListItem(m.Descripcion, m.IdMarca.ToString))
                Next
            End Using
        Catch ex As Exception
        End Try
    End Sub

    Private Sub Buscar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoStockActualList)(
                    "EXEC sp_StockActual_list @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()

                ' Filtros en memoria
                If drpCategoria.SelectedValue <> "0" Then
                    ' No podemos filtrar directamente sin un SP parametrizado, usamos la lista completa
                    ' Para categoría y marca, necesitamos los nombres, no los IDs
                    ' Los obtenemos del item seleccionado
                    Dim nomCat = drpCategoria.SelectedItem.Text
                    lista = lista.Where(Function(x) x.DescCategoria = nomCat).ToList()
                End If

                If drpMarca.SelectedValue <> "0" Then
                    Dim nomMarca = drpMarca.SelectedItem.Text
                    lista = lista.Where(Function(x) x.DescMarca = nomMarca).ToList()
                End If

                If tbBuscar.Text.Trim <> "" Then
                    Dim busca = tbBuscar.Text.Trim.ToUpper
                    lista = lista.Where(Function(x)
                                            Return x.Codigo.ToUpper.Contains(busca) OrElse
                                                   x.Descripcion.ToUpper.Contains(busca)
                                        End Function).ToList()
                End If

                If chkSoloBajos.Checked Then
                    lista = lista.Where(Function(x) x.Alerta <> "OK").ToList()
                End If

                rptStock.DataSource = lista
                rptStock.DataBind()

                ' Contadores
                lblCriticos.Text = lista.Where(Function(x) x.Alerta = "CRITICO").Count().ToString
                lblBajos.Text = lista.Where(Function(x) x.Alerta = "BAJO").Count().ToString
                lblOK.Text = lista.Where(Function(x) x.Alerta = "OK").Count().ToString
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al cargar stock. (" & ex.Message & ")"
            pnlMensaje.Visible = True
        End Try
    End Sub

    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        Buscar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
