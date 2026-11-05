Imports Dapper

Partial Public Class uc_EstadoEnvio
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    Public Property SelectedValue() As Integer
        Get
            Dim v As String = drpEstadoEnvio.SelectedValue
            If String.IsNullOrEmpty(v) Then Return 0
            Return CInt(v)
        End Get
        Set(ByVal value As Integer)
            Dim item = drpEstadoEnvio.Items.FindByValue(value.ToString())
            drpEstadoEnvio.ClearSelection()
            If item IsNot Nothing Then item.Selected = True
        End Set
    End Property

    Public ReadOnly Property SelectedText() As String
        Get
            If drpEstadoEnvio.SelectedItem Is Nothing Then Return ""
            Return drpEstadoEnvio.SelectedItem.Text
        End Get
    End Property

    Public Property Enabled() As Boolean
        Get
            Return drpEstadoEnvio.Enabled
        End Get
        Set(ByVal value As Boolean)
            drpEstadoEnvio.Enabled = value
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    ' Grupo 62 = Estado Envios; se ordena por codigo (1 Espera ... 5 Cancelado).
                    Dim q = db.Query(Of Codigo)("SELECT IdCodigo, DescCodigo FROM dbo.Codigos WHERE Estado = 'A' AND IdMCodigo = 62 ORDER BY IdCodigo").ToList()

                    drpEstadoEnvio.DataTextField = "DescCodigo"
                    drpEstadoEnvio.DataValueField = "IdCodigo"
                    drpEstadoEnvio.DataSource = q
                    drpEstadoEnvio.DataBind()
                    drpEstadoEnvio.SelectedValue = "1"
                End Using
            Catch ex As Exception
                drpEstadoEnvio.Items.Clear()
                drpEstadoEnvio.Items.Insert(0, New Web.UI.WebControls.ListItem("ERROR: " & ex.Message, "0"))
            End Try
        End If
    End Sub

End Class
