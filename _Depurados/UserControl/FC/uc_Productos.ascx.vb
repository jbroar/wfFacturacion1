Imports Dapper

Partial Public Class uc_Productos
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As String
        Get
            Return dprProductos.SelectedValue
        End Get
        Set(ByVal value As String)
            dprProductos.SelectedValue = value.Trim
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            CargarLista()
        End If
    End Sub

    Public Sub CargarLista()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of dtoProductosSelect)(
                    "EXEC sp_Productos_select @IdCompania",
                    New With {.IdCompania = Class_Seccion.Compania}).ToList()

                dprProductos.DataTextField = "Descripcion"
                dprProductos.DataValueField = "IdProducto"
                dprProductos.DataSource = q
                dprProductos.DataBind()
                dprProductos.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))

            End Using
        Catch ex As Exception
        End Try
    End Sub

End Class
