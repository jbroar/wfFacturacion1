Imports Dapper

Partial Public Class uc_TipFichas
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As Integer
        Get
            Dim resultado As Integer
            If Integer.TryParse(dprTipos.SelectedValue, resultado) Then
                Return resultado
            End If
            Return 0
        End Get
        Set(ByVal value As Integer)
            dprTipos.SelectedValue = value
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim q = db.Query(Of Codigo)("EXEC spuc_Codigos @IdMCodigo", New With {.IdMCodigo = 19}).ToList()

                    dprTipos.DataTextField = "DescCodigo"
                    dprTipos.DataValueField = "IdCodigo"
                    dprTipos.DataSource = q
                    dprTipos.DataBind()
                    dprTipos.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))

                End Using
            Catch ex As Exception
                Dim Mensaje As String = "Mensaje de Excepcion..."
            End Try
        End If
    End Sub

End Class
