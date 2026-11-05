Imports Dapper

Partial Public Class uc_CuentasBCK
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

    Public Property pCuenta() As Integer
        Get
            Return ViewState("pCuenta")
        End Get
        Set(ByVal value As Integer)
            ViewState("pCuenta") = value
        End Set
    End Property

    Public Property SelectedValue() As String
        Get
            Return Me.Drp_Cuentas.SelectedValue
        End Get
        Set(ByVal value As String)
            Me.Drp_Cuentas.SelectedValue = value.Trim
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
                Dim q = db.Query(Of DtoCuentaItem)(
                    "SELECT IdCuenta, DescCuenta + ' (' + NumCuenta + ')' AS Descripcion " &
                    "FROM IgCuentas " &
                    "WHERE IdCompania = @IdCompania AND (IdCuenta = @pCuenta OR @pCuenta = 0) " &
                    "ORDER BY IdCuenta",
                    New With {.IdCompania = pCompania, .pCuenta = pCuenta}).ToList()

                Drp_Cuentas.Items.Clear()
                Drp_Cuentas.Items.Add(New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))
                Me.Drp_Cuentas.DataTextField = "Descripcion"
                Me.Drp_Cuentas.DataValueField = "IdCuenta"
                Me.Drp_Cuentas.DataSource = q
                Me.Drp_Cuentas.DataBind()
            End Using
        Catch ex As Exception
            Dim Mensaje As String = "Mensaje de Excepcion..."
        End Try
    End Sub

End Class
