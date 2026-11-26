Imports Dapper

Partial Public Class uc_Sangres
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As Integer
        Get
            Return If(drpSangre.SelectedValue = "", 0, CInt(drpSangre.SelectedValue))
        End Get
        Set(ByVal value As Integer)
            ' Un codigo que no existe en la lista deja "-- Seleccione --" en vez de dar error
            drpSangre.ClearSelection()
            Dim item = drpSangre.Items.FindByValue(value.ToString())
            If item IsNot Nothing Then item.Selected = True
        End Set
    End Property

    Public Property Habilitado() As Boolean
        Get
            Return drpSangre.Enabled
        End Get
        Set(ByVal value As Boolean)
            drpSangre.Enabled = value
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim q = db.Query(Of Codigo)("EXEC spuc_Codigos @IdMCodigo", New With {.IdMCodigo = 60}).ToList()

                    drpSangre.DataTextField = "DescCodigo"
                    drpSangre.DataValueField = "IdCodigo"
                    drpSangre.DataSource = q
                    drpSangre.DataBind()
                    drpSangre.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))

                End Using
            Catch ex As Exception
                Dim Mensaje As String = "Mensaje de Excepcion..."
            End Try
        End If
    End Sub

End Class