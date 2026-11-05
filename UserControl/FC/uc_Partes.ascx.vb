Imports Dapper

Partial Public Class uc_Partes
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As String
        Get
            Return dprPartes.SelectedValue
        End Get
        Set(ByVal value As String)
            dprPartes.SelectedValue = value.Trim
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim q = db.Query(Of Parte)(
                        "SELECT IdParte, Descripcion FROM Partes " &
                        "WHERE IdCompania = @IdCompania AND CAST(IdParte AS INT) BETWEEN 1000 AND 9990 AND Estado = 'A' " &
                        "ORDER BY IdParte",
                        New With {.IdCompania = Class_Seccion.Compania}).ToList()

                    dprPartes.DataTextField = "Descripcion"
                    dprPartes.DataValueField = "IdParte"
                    dprPartes.DataSource = q
                    dprPartes.DataBind()
                    dprPartes.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))

                End Using
            Catch ex As Exception
                Dim Mensaje As String = "Mensaje de Excepcion..."
            End Try
        End If
    End Sub

End Class
