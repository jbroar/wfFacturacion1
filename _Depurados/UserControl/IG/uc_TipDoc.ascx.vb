Imports Dapper

Partial Public Class uc_TipDoc
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As String
        Get
            Return Me.DrpTipDoc.SelectedValue
        End Get
        Set(ByVal value As String)
            Me.DrpTipDoc.SelectedValue = value
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim q = db.Query(Of IgTipoDocumento)(
                        "SELECT IdTipDoc, Descripcion FROM igTiposDocumentos " &
                        "WHERE Estado = 1 " &
                        "ORDER BY Descripcion").ToList()

                    DrpTipDoc.Items.Clear()
                    DrpTipDoc.Items.Add(New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))
                    Me.DrpTipDoc.DataTextField = "Descripcion"
                    Me.DrpTipDoc.DataValueField = "IdTipDoc"
                    Me.DrpTipDoc.DataSource = q
                    Me.DrpTipDoc.DataBind()
                End Using
            Catch ex As Exception
                Dim Mensaje As String = "Mensaje de Excepcion..."
            End Try
        End If
    End Sub

End Class
