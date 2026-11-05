Imports Dapper

Partial Public Class uc_SociosId
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As String
        Get
            Return dprSocios.SelectedValue
        End Get
        Set(ByVal value As String)
            dprSocios.SelectedValue = value.Trim
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim q = db.Query(Of Socio)(
                        "SELECT IdSocio, Nombre FROM Socios " &
                        "WHERE IdCompania = @IdCompania " &
                        "ORDER BY IdSocio",
                        New With {.IdCompania = Class_Seccion.Compania}).ToList()

                    dprSocios.DataTextField = "Nombre"
                    dprSocios.DataValueField = "IdSocio"
                    dprSocios.DataSource = q
                    dprSocios.DataBind()
                    dprSocios.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))

                End Using
            Catch ex As Exception
                Dim Mensaje As String = "Mensaje de Excepcion..."
            End Try
        End If
    End Sub

End Class
