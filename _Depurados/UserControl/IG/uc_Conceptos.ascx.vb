Imports Dapper

Partial Public Class uc_Conceptos
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property pCompania() As Integer
        Get
            Return ViewState("pCompania")
        End Get
        Set(ByVal value As Integer)
            ViewState("pCompania") = value
        End Set
    End Property

    Public Property pCuenta() As String
        Get
            Return ViewState("pCuenta")
        End Get
        Set(ByVal value As String)
            ViewState("pCuenta") = value
        End Set
    End Property

    Public Property pOrigen() As Integer
        Get
            Return ViewState("pOrigen")
        End Get
        Set(ByVal value As Integer)
            ViewState("pOrigen") = value
        End Set
    End Property

    Public Property SelectedValue() As String
        Get
            Return Me.Drp_Conceptos.SelectedValue
        End Get
        Set(ByVal value As String)
            Me.Drp_Conceptos.SelectedValue = value.Trim
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
        End If
    End Sub

    Public Sub mBuscar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of IgConcepto)(
                    "SELECT c.IdConcepto, c.Descripcion FROM IgConceptos c INNER JOIN IgGrupos g ON g.Id = c.IdGrupo " &
                    "WHERE g.IdCompania = @IdCompania AND c.Estado = 1 AND (c.Origen = @pOrigen OR @pOrigen = 0) " &
                    "ORDER BY c.Descripcion",
                    New With {.IdCompania = pCompania, .pOrigen = pOrigen}).ToList()

                Drp_Conceptos.Items.Clear()
                Drp_Conceptos.Items.Add(New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))
                Me.Drp_Conceptos.DataTextField = "Descripcion"
                Me.Drp_Conceptos.DataValueField = "IdConcepto"
                Me.Drp_Conceptos.DataSource = q
                Me.Drp_Conceptos.DataBind()
            End Using
        Catch ex As Exception
            Dim Mensaje As String = "Mensaje de Excepcion..."
        End Try
    End Sub

End Class
