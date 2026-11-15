Imports Dapper

Partial Public Class rn_rpt_Envios_Periodo
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "rn_rpt_Envios_Periodo.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            refrescar()
        End If
        lblMensaje.Text = Nothing
    End Sub

    Private Sub refrescar()
        divFormulario.Visible = True
        divReporte.Visible = False
        uc_Agencias.SelectedValue = Class_Seccion.IdAgencia.ToString()
        ' Por defecto: del primer dia del mes a hoy (TextMode=Date usa yyyy-MM-dd)
        tbFecIni.Text = New Date(Today.Year, Today.Month, 1).ToString("yyyy-MM-dd")
        tbFecFin.Text = Today.ToString("yyyy-MM-dd")
        tbFecIni.Focus()
    End Sub

    Protected Sub btnProcesar_Click(sender As Object, e As EventArgs) Handles btnProcesar.Click
        mCrearReporte()
    End Sub

    ' Parametros: agencia, fecha inicio y fecha final.
    Private Sub mCrearReporte()
        Try
            Dim pIdAgencia As Integer = ClsFunciones.ValidarNumero(uc_Agencias.SelectedValue)
            If pIdAgencia <= 0 Then
                lblMensaje.Text = "Agencia es requerida"
                Return
            End If

            Dim pFecIni As Date
            If Not Date.TryParse(tbFecIni.Text, pFecIni) Then
                lblMensaje.Text = "Fecha inicio es requerida"
                tbFecIni.Focus()
                Return
            End If

            Dim pFecFin As Date
            If Not Date.TryParse(tbFecFin.Text, pFecFin) Then
                lblMensaje.Text = "Fecha final es requerida"
                tbFecFin.Focus()
                Return
            End If

            If pFecFin < pFecIni Then
                lblMensaje.Text = "La fecha final no puede ser menor que la fecha inicio"
                tbFecFin.Focus()
                Return
            End If

            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of DtoRptCuadreEnvios)("EXEC sp_Rpt_EnviosPeriodo @IdCompania, @IdAgencia, @FecIni, @FecFin",
                            New With {.IdCompania = pCompania,
                                      .IdAgencia = pIdAgencia,
                                      .FecIni = pFecIni,
                                      .FecFin = pFecFin}).ToList()

                Dim origen = q.Where(Function(x) x.Oficina = "ORIGEN").ToList()
                Dim destino = q.Where(Function(x) x.Oficina = "DESTINO").ToList()

                rpt_Origen.DataSource = origen
                rpt_Origen.DataBind()
                rpt_Destino.DataSource = destino
                rpt_Destino.DataBind()

                lblOrigenImporte.Text = origen.Sum(Function(x) x.Importe).ToString("n2")
                lblOrigenCobrado.Text = origen.Sum(Function(x) x.Cobrado).ToString("n2")
                lblOrigenPendiente.Text = origen.Sum(Function(x) x.Pendiente).ToString("n2")
                lblDestinoImporte.Text = destino.Sum(Function(x) x.Importe).ToString("n2")
                lblDestinoCobrado.Text = destino.Sum(Function(x) x.Cobrado).ToString("n2")
                lblDestinoPendiente.Text = destino.Sum(Function(x) x.Pendiente).ToString("n2")

                lblTotalCobrado.Text = q.Sum(Function(x) x.Cobrado).ToString("n2")
                lblTotalPendiente.Text = q.Sum(Function(x) x.Pendiente).ToString("n2")
                lblCabecera.Text = "ENVIOS DEL " & pFecIni.ToString("dd/MM/yyyy") & " AL " & pFecFin.ToString("dd/MM/yyyy") &
                                   " - " & uc_Agencias.SelectedText
            End Using

            divReporte.Visible = True
            divFormulario.Visible = False
        Catch ex As Exception
            lblMensaje.Text = pPrograma & ". Error generando el reporte. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnRegresar_Click(sender As Object, e As EventArgs) Handles btnRegresar.Click
        refrescar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
