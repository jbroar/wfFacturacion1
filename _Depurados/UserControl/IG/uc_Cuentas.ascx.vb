Imports Dapper

Partial Public Class uc_Cuentas
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As String
        Get
            Return Me.Drp_Cuentas.SelectedValue
        End Get
        Set(ByVal value As String)
            Me.Drp_Cuentas.SelectedValue = value
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim q = db.Query(Of IgCuenta)(
                        "SELECT IdCuenta, DescCuenta FROM IgCuentas " &
                        "WHERE Estado <> 'I' " &
                        "ORDER BY DescCuenta").ToList()

                    Drp_Cuentas.Items.Clear()
                    Drp_Cuentas.Items.Add(New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))
                    Me.Drp_Cuentas.DataTextField = "DescCuenta"
                    Me.Drp_Cuentas.DataValueField = "IdCuenta"
                    Me.Drp_Cuentas.DataSource = q
                    Me.Drp_Cuentas.DataBind()
                End Using
            Catch ex As Exception
                Dim Mensaje As String = "Mensaje de Excepcion..."
            End Try
        End If
    End Sub

End Class
