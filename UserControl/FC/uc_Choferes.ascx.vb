Imports Dapper

Partial Public Class uc_Choferes
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As Integer
        Get
            Dim v As String = dprChofer.SelectedValue
            If String.IsNullOrEmpty(v) Then Return 0
            Return CInt(v)
        End Get
        Set(ByVal value As Integer)
            Dim item = dprChofer.Items.FindByValue(value.ToString())
            dprChofer.ClearSelection()
            If item IsNot Nothing Then item.Selected = True
        End Set
    End Property

    <ComponentModel.Browsable(True)>
    Public ReadOnly Property SelectedText() As String
        Get
            If dprChofer.SelectedItem Is Nothing Then Return ""
            Return dprChofer.SelectedItem.Text
        End Get
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            CargarLista()
        End If
    End Sub

    ''' <summary>
    ''' Recarga la lista de choferes desde la base de datos. Publico para que
    ''' la pagina que hospeda el control pueda refrescarlo (ej. despues de
    ''' agregar un chofer nuevo) sin depender del ciclo normal de Page_Load.
    ''' </summary>
    Public Sub CargarLista()
        Try
            ' Se limpia antes de re-poblar para evitar que ASP.NET intente restaurar, durante el
            ' DataBind, una seleccion previa (guardada en ViewState) que ya no exista en la lista.
            dprChofer.Items.Clear()

            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of DtoChofer)("EXEC spUC_Choferes @IdCompania",
                                               New With {.IdCompania = Class_Seccion.Compania}).ToList()

                dprChofer.DataTextField = "Apodo"
                dprChofer.DataValueField = "IdChofer"
                dprChofer.DataSource = q
                dprChofer.DataBind()
                dprChofer.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))
            End Using
        Catch ex As Exception
            Dim Mensaje As String = "Mensaje de Excepcion... (" & ex.Message & ")"
        End Try
    End Sub

End Class
