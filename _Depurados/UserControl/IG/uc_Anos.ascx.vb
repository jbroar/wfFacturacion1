Imports Dapper

Partial Public Class uc_Anos
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As Integer
        Get
            Return Me.Drp_Anos.SelectedValue
        End Get
        Set(ByVal value As Integer)
            Me.Drp_Anos.SelectedValue = value
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            Try
                Dim pano As Integer = Today.Date.ToString("yyyy")
                Using db = DbConnectionFactory.CrearConexion()
                    Dim q = db.Query(Of DtoAno)("EXEC sp_Anos").Where(Function(x) x.IdAno > 2018).ToList()

                    Drp_Anos.Items.Clear()
                    Drp_Anos.Items.Add(New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))
                    If q Is Nothing OrElse q.Count = 0 Then
                        Drp_Anos.Items.Add(New Web.UI.WebControls.ListItem(pano, pano))
                    Else
                        Drp_Anos.DataTextField = "DescAno"
                        Drp_Anos.DataValueField = "IdAno"
                        Drp_Anos.DataSource = q
                    End If
                    Drp_Anos.DataBind()

                End Using
            Catch ex As Exception
                Dim Mensaje As String = "Mensaje de Excepcion..." & ex.Message
            End Try
        End If
    End Sub

End Class
