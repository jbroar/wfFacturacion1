Imports Dapper

Partial Public Class uc_Agencias
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As String
        Get
            Return dprAgencias.SelectedValue
        End Get
        Set(ByVal value As String)
            ' No usar dprAgencias.SelectedValue = value directo: el setter nativo lanza
            ' ArgumentOutOfRangeException si el valor no existe en la lista (mismo
            ' problema y fix que uc_Choferes/uc_Fichas*/uc_Paradas/uc_Autoriza.ascx.vb).
            Dim item = dprAgencias.Items.FindByValue(value.Trim)
            dprAgencias.ClearSelection()
            If item IsNot Nothing Then item.Selected = True
        End Set
    End Property

    <ComponentModel.Browsable(True)>
    Public ReadOnly Property SelectedText() As String
        Get
            If dprAgencias.SelectedItem Is Nothing Then Return ""
            Return dprAgencias.SelectedItem.Text
        End Get
    End Property

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)>
    Public Property Enabled() As Boolean
        Get
            Return dprAgencias.Enabled
        End Get
        Set(ByVal value As Boolean)
            dprAgencias.Enabled = value
        End Set
    End Property

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)>
    Public Property ForeColor() As Drawing.Color
        Get
            Return dprAgencias.ForeColor
        End Get
        Set(ByVal value As Drawing.Color)
            dprAgencias.ForeColor = value
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            Try
                ' Se limpia antes de re-poblar para evitar que ASP.NET intente restaurar, durante
                ' el DataBind, una seleccion previa (guardada en ViewState) que ya no exista en la
                ' lista (mismo problema y fix que uc_Choferes.ascx.vb).
                dprAgencias.Items.Clear()

                Using db = DbConnectionFactory.CrearConexion()
                    Dim q = db.Query(Of Agencia)(
                        "SELECT IdAgencia, Nombre FROM Agencias " &
                        "WHERE IdCompania = @IdCompania AND Estado <> 'I' " &
                        "ORDER BY Nombre",
                        New With {.IdCompania = Class_Seccion.Compania}).ToList()

                    dprAgencias.DataTextField = "Nombre"
                    dprAgencias.DataValueField = "IdAgencia"
                    dprAgencias.DataSource = q
                    dprAgencias.DataBind()
                    dprAgencias.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))
                End Using
            Catch ex As Exception
                Dim Mensaje As String = "Mensaje de Excepcion..." + ex.Message
            End Try
        End If
    End Sub

End Class
