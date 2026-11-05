Imports Dapper

Partial Public Class uc_Autoriza
    Inherits System.Web.UI.UserControl

#Region "Propiedades"

    <ComponentModel.Browsable(True)> <ComponentModel.Bindable(True)> <ComponentModel.Localizable(True)>
    Public Property SelectedValue() As Integer
        Get
            Dim resultado As Integer
            If Integer.TryParse(dprAutoriza.SelectedValue, resultado) Then
                Return resultado
            End If
            Return 0
        End Get
        Set(ByVal value As Integer)
            ' No usar dprAutoriza.SelectedValue = value directo: el setter nativo lanza
            ' ArgumentOutOfRangeException si el valor no existe en la lista (ej. cuando la
            ' venta es al Contado y divAutoriza nunca cargo/persistio sus Items porque estuvo
            ' oculto). Mismo problema y fix que uc_Choferes/uc_Fichas*.ascx.vb.
            Dim item = dprAutoriza.Items.FindByValue(value.ToString())
            dprAutoriza.ClearSelection()
            If item IsNot Nothing Then item.Selected = True
        End Set
    End Property

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If dprAutoriza.Items.Count = 0 Then
            Try
                ' Se limpia antes de re-poblar para evitar que ASP.NET intente restaurar, durante
                ' el DataBind, una seleccion previa (guardada en ViewState) que ya no exista en la
                ' lista (mismo problema y fix que uc_Choferes.ascx.vb).
                dprAutoriza.Items.Clear()

                Using db = DbConnectionFactory.CrearConexion()
                    Dim q = db.Query(Of Autorizadore)("EXEC spUC_Autoriza").ToList()

                    dprAutoriza.DataTextField = "Nombre"
                    dprAutoriza.DataValueField = "Id"
                    dprAutoriza.DataSource = q
                    dprAutoriza.DataBind()
                    dprAutoriza.Items.Insert(0, New Web.UI.WebControls.ListItem("-- Seleccione --", "0"))

                End Using
            Catch ex As Exception
                dprAutoriza.Items.Clear()
                dprAutoriza.Items.Add(New ListItem("Error: " & ex.Message, ""))
            End Try
        End If
    End Sub

End Class
