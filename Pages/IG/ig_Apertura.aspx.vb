Imports Dapper

' Asiento de apertura: lleva a libros los saldos iniciales de bancos y cajas con cuenta contable
' (debe: cada banco/caja; haber: la cuenta de capital elegida). Un comprobante por moneda.
' Reglas (capital valido, sin duplicar origenes, anular libera los saldos) en spIgApertura_* con THROW.
Partial Public Class ig_Apertura
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then
            tbFecha.Text = Date.Today.ToString("yyyy-MM-dd")
            Try
                IgCombos.CuentasContables(ddlCapital, pCompania, "-- Seleccione --", "CAPITAL")
            Catch ex As Exception
                lblMensaje.Text = "No se pudo cargar el catalogo contable. (" & ex.Message & ")"
            End Try
            refrescar()
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim pend = db.Query(Of dtoIgAperturaPendiente)("EXEC spIgApertura_Pendientes @IdCompania, @Moneda",
                               New With {.IdCompania = pCompania, .Moneda = ddlMoneda.SelectedValue}).ToList()
                rptPendientes.DataSource = pend
                rptPendientes.DataBind()
                Dim total As Decimal = pend.Where(Function(p) p.Incluible).Sum(Function(p) p.SaldoInicial)
                lblTotal.Text = total.ToString("N2") & " " & ddlMoneda.SelectedValue
                btnGenerar.Enabled = total > 0

                rptHistorial.DataSource = db.Query(Of dtoIgComprobante)("EXEC spIgApertura_List @IdCompania",
                                              New With {.IdCompania = pCompania}).ToList()
                rptHistorial.DataBind()
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub ddlMoneda_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlMoneda.SelectedIndexChanged
        refrescar()
    End Sub

    Protected Sub btnGenerar_Click(sender As Object, e As EventArgs) Handles btnGenerar.Click
        Dim fecha As Date
        If Not Date.TryParse(tbFecha.Text, fecha) Then
            lblMensaje.Text = "Indique una fecha valida."
            Return
        End If
        If CInt(ddlCapital.SelectedValue) = 0 Then
            lblMensaje.Text = "Seleccione la cuenta de capital."
            Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Long)("EXEC spIgApertura_Generar @IdCompania, @Fecha, @Moneda, @IdCuentaCapital, @IdUsuario",
                    New With {.IdCompania = pCompania, .Fecha = fecha, .Moneda = ddlMoneda.SelectedValue,
                              .IdCuentaCapital = CInt(ddlCapital.SelectedValue), .IdUsuario = Class_Seccion.IdUsuario})
            End Using
            refrescar()
            lblMensaje.Text = "Asiento de apertura generado."
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub rptHistorial_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptHistorial.ItemCommand
        If e.CommandName <> "anular" Then Return
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgApertura_Anular @IdCompania, @IdComprobante, @Observacion",
                           New With {.IdCompania = pCompania, .IdComprobante = CLng(ClsFunciones.ValidarNumero(e.CommandArgument)),
                                     .Observacion = tbMotivo.Text})
            End Using
            tbMotivo.Text = Nothing
            refrescar()
            lblMensaje.Text = "Asiento de apertura anulado."
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
