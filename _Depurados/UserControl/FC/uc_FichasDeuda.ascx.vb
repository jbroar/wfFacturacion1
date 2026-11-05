Imports Dapper

Partial Public Class uc_FichasDeuda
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

    Public Property pTipFactura() As Integer
        Get
            Return ViewState("pTipFactura")
        End Get
        Set(ByVal value As Integer)
            ViewState("pTipFactura") = value
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not Me.Page.IsPostBack Then
        End If
    End Sub

    Public Sub mBuscarDeudas()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim pDeuda = db.Query(Of DtoDeudaFichaResumen)(
                    "EXEC sp_Facturas_List_Pend @IdCompania, @TipFactura",
                    New With {.IdCompania = pCompania, .TipFactura = pTipFactura}).ToList()

                rpt_Deudas.DataSource = pDeuda
                rpt_Deudas.DataBind()
            End Using
        Catch ex As Exception
        End Try
    End Sub

End Class
