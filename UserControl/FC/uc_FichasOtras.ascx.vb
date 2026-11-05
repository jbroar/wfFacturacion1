Imports Dapper

Partial Public Class uc_FichasOtras
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As String
        Get
            Return dprFichas.SelectedValue
        End Get
        Set(ByVal value As String)
            Dim item = dprFichas.Items.FindByValue(value.Trim)
            dprFichas.ClearSelection()
            If item IsNot Nothing Then item.Selected = True
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
            CargarFichas()
        End If
    End Sub

    Private Sub CargarFichas()
        Try
            ' Se limpia antes de re-poblar para evitar que ASP.NET intente restaurar, durante el
            ' DataBind, una seleccion previa (guardada en ViewState) que ya no exista en la lista
            ' (mismo problema y fix que uc_Choferes.ascx.vb).
            dprFichas.Items.Clear()

            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of DtoFichaItem)("EXEC spuc_FichasOtras @IdCompania", New With {.IdCompania = Class_Seccion.Compania}).ToList()

                dprFichas.DataTextField = "aFicha"
                dprFichas.DataValueField = "IdFicha"
                dprFichas.DataSource = q
                dprFichas.DataBind()
                dprFichas.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))

            End Using
        Catch ex As Exception
            dprFichas.Items.Clear()
            dprFichas.Items.Insert(0, New Web.UI.WebControls.ListItem("ERROR: " & ex.Message, "0"))
        End Try
    End Sub

End Class
