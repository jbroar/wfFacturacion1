Imports Dapper

Partial Public Class cm_rpt_OrdenesCompra
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            tbFecDesde.Text = Format(New Date(Today.Year, Today.Month, 1), "dd/MM/yyyy")
            tbFecHasta.Text = Format(Today.Date, "yyyy-MM-dd")
        End If
        lblMensaje.Text = Nothing
    End Sub

    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        Dim fecDesde As Date
        Dim fecHasta As Date

        If Not Date.TryParseExact(tbFecDesde.Text, "dd/MM/yyyy",
                System.Globalization.CultureInfo.InvariantCulture,
                System.Globalization.DateTimeStyles.None, fecDesde) Then
            lblMensaje.Text = "Fecha desde inválida."
            divResultados.Visible = False
            Return
        End If
        If Not Date.TryParseExact(tbFecHasta.Text, "dd/MM/yyyy",
                System.Globalization.CultureInfo.InvariantCulture,
                System.Globalization.DateTimeStyles.None, fecHasta) Then
            lblMensaje.Text = "Fecha hasta inválida."
            divResultados.Visible = False
            Return
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoRptOrdenesCompra)(
                    "EXEC sp_rpt_OrdenesCompra @IdCompania, @FecDesde, @FecHasta, @Estado",
                    New With {.IdCompania = pCompania, .FecDesde = fecDesde,
                              .FecHasta = fecHasta, .Estado = drpEstado.SelectedValue}).ToList()

                rptResultados.DataSource = lista
                rptResultados.DataBind()

                lblPeriodo.Text = ClsFunciones.FechaDMA(tbFecDesde.Text) & " al " & ClsFunciones.FechaDMA(tbFecHasta.Text)
                lblTotalOrdenes.Text = lista.Count.ToString

                Dim grandTotal = lista.Sum(Function(x) x.Total)
                Dim footer = CType(rptResultados.Controls(rptResultados.Controls.Count - 1), RepeaterItem)
                If footer IsNot Nothing Then
                    Dim lbl = CType(footer.FindControl("lblGrandTotal"), Label)
                    If lbl IsNot Nothing Then lbl.Text = grandTotal.ToString("N2")
                End If

                divResultados.Visible = True
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al generar reporte. (" & ex.Message & ")"
            pnlMensaje.Visible = True
            divResultados.Visible = False
        End Try
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
