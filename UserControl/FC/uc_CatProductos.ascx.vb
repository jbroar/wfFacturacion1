Imports Dapper

Partial Public Class uc_CatProductos
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As String
        Get
            Return dprCatProductos.SelectedValue
        End Get
        Set(ByVal value As String)
            dprCatProductos.SelectedValue = value.Trim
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
                Dim q = db.Query(Of dtoCatProductosSelect)(
                    "EXEC sp_CatProductos_select @IdCompania",
                    New With {.IdCompania = Class_Seccion.Compania}).ToList()

                dprCatProductos.DataTextField = "Descripcion"
                dprCatProductos.DataValueField = "IdCategoria"
                dprCatProductos.DataSource = q
                dprCatProductos.DataBind()
                dprCatProductos.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))

            End Using
        Catch ex As Exception
        End Try
    End Sub

End Class
