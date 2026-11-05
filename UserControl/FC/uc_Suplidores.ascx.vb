Imports Dapper

Partial Public Class uc_Suplidores
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As Integer
        Get
            Dim v As String = dprSuplidores.SelectedValue
            If String.IsNullOrEmpty(v) Then Return 0
            Return CInt(v)
        End Get
        Set(ByVal value As Integer)
            Dim item = dprSuplidores.Items.FindByValue(value.ToString())
            dprSuplidores.ClearSelection()
            If item IsNot Nothing Then item.Selected = True
        End Set
    End Property

    Public ReadOnly Property SelectedText() As String
        Get
            Return dprSuplidores.SelectedItem.Text
        End Get
    End Property

    ' ComprasCab no tiene FK a Suplidores (guarda el nombre como texto), asi que al editar una
    ' compra ya guardada se ubica el suplidor en la lista por nombre en vez de por Id.
    Public Sub SelectByText(ByVal texto As String)
        For Each item As ListItem In dprSuplidores.Items
            If String.Equals(item.Text, texto, StringComparison.OrdinalIgnoreCase) Then
                dprSuplidores.ClearSelection()
                item.Selected = True
                Return
            End If
        Next
    End Sub

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)>
    Public Property Enabled() As Boolean
        Get
            Return dprSuplidores.Enabled
        End Get
        Set(ByVal value As Boolean)
            dprSuplidores.Enabled = value
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If dprSuplidores.Items.Count = 0 Then
            CargarLista()
        End If
    End Sub

    Public Sub CargarLista()
        Try
            ' Se limpia antes de re-poblar para evitar que ASP.NET intente restaurar, durante el
            ' DataBind, una seleccion previa (guardada en ViewState) que ya no exista en la lista.
            dprSuplidores.Items.Clear()

            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of dtoSuplidoresList)(
                    "EXEC spUC_Suplidores @IdCompania",
                    New With {.IdCompania = Class_Seccion.Compania}).ToList()

                dprSuplidores.DataTextField = "NombreCompania"
                dprSuplidores.DataValueField = "Id"
                dprSuplidores.DataSource = q
                dprSuplidores.DataBind()
                dprSuplidores.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))
            End Using
        Catch ex As Exception
            dprSuplidores.Items.Clear()
            dprSuplidores.Items.Add(New ListItem("Error: " & ex.Message, ""))
        End Try
    End Sub

End Class
