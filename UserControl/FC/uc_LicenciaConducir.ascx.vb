Imports Dapper

Partial Public Class uc_LicenciaConducir
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As Integer
        Get
            Return drpLicencia.SelectedValue
        End Get
        Set(ByVal value As Integer)
            drpLicencia.SelectedValue = value
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim q = db.Query(Of Codigo)("EXEC spuc_Codigos @IdMCodigo", New With {.IdMCodigo = 61}).ToList()

                    drpLicencia.DataTextField = "DescCodigo"
                    drpLicencia.DataValueField = "IdCodigo"
                    drpLicencia.DataSource = q
                    drpLicencia.DataBind()
                    drpLicencia.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))

                End Using
            Catch ex As Exception
                Dim Mensaje As String = "Mensaje de Excepcion..."
            End Try
        End If
    End Sub

End Class