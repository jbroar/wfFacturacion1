Imports Dapper
Imports wfFacturacion

Partial Public Class uc_Companias
    Inherits System.Web.UI.UserControl

    Protected WithEvents dprSocios As System.Web.UI.WebControls.DropDownList

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As String
        Get
            Return dprCompanias.SelectedValue
        End Get
        Set(ByVal value As String)
            dprCompanias.SelectedValue = value.Trim
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim q = db.Query(Of Socio)(
                        "SELECT IdCompania, NombreComp FROM Companias " &
                        "WHERE IdCompania = @IdCompania " &
                        "ORDER BY NombreComp",
                        New With {.IdCompania = Class_Seccion.Compania}).ToList()

                    dprCompanias.DataTextField = "NombreComp"
                    dprCompanias.DataValueField = "IdCompania"
                    dprCompanias.DataSource = q
                    dprCompanias.DataBind()
                    dprCompanias.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))

                End Using
            Catch ex As Exception
                Dim Mensaje As String = "Mensaje de Excepcion..."
            End Try
        End If
    End Sub

End Class
