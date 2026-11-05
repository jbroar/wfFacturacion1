Imports Dapper

Partial Public Class uc_MarcasProductos
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As String
        Get
            Return dprMarcasProductos.SelectedValue
        End Get
        Set(ByVal value As String)
            dprMarcasProductos.SelectedValue = value.Trim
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
                Dim q = db.Query(Of dtoMarcasProductosSelect)(
                    "EXEC sp_MarcasProductos_select @IdCompania",
                    New With {.IdCompania = Class_Seccion.Compania}).ToList()

                dprMarcasProductos.DataTextField = "Descripcion"
                dprMarcasProductos.DataValueField = "IdMarca"
                dprMarcasProductos.DataSource = q
                dprMarcasProductos.DataBind()
                dprMarcasProductos.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))

            End Using
        Catch ex As Exception
        End Try
    End Sub

End Class
