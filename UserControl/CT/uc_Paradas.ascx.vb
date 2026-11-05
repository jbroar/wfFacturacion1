Imports Dapper

Partial Public Class uc_Paradas
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As Integer
        Get
            Dim v As String = dprParada.SelectedValue
            If String.IsNullOrEmpty(v) Then Return 0
            Return CInt(v)
        End Get
        Set(ByVal value As Integer)
            Dim item = dprParada.Items.FindByValue(value.ToString())
            dprParada.ClearSelection()
            If item IsNot Nothing Then item.Selected = True
        End Set
    End Property

    <ComponentModel.Browsable(True)>
    Public ReadOnly Property SelectedText() As String
        Get
            If dprParada.SelectedItem Is Nothing Then Return ""
            Return dprParada.SelectedItem.Text
        End Get
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            CargarLista()
        End If
    End Sub

    Public Sub CargarLista()
        Try
            dprParada.Items.Clear()

            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of DtoParada)("EXEC spUC_Paradas @IdCompania",
                                               New With {.IdCompania = Class_Seccion.Compania}).ToList()

                dprParada.DataTextField = "Nombre"
                dprParada.DataValueField = "IdParada"
                dprParada.DataSource = q
                dprParada.DataBind()
                dprParada.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))
            End Using
        Catch ex As Exception
            Dim Mensaje As String = "Mensaje de Excepcion... (" & ex.Message & ")"
        End Try
    End Sub

End Class
