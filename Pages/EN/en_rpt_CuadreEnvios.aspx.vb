Imports Dapper

Partial Public Class en_rpt_CuadreEnvios
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "en_rpt_CuadreEnvios.aspx"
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
        tbFecha.Text = Today.Date.ToString("dd/MM/yyyy")
        tbFecha.Focus()
    End Sub

    Protected Sub btnProcesar_Click(sender As Object, e As EventArgs) Handles btnProcesar.Click
        mCrearReporte()
    End Sub

    ' Cierre del usuario en sesion: cada usuario genera solo su propio cuadre.
    Private Sub mCrearReporte()
        Try
            Dim pFecha As Date
            If Not Date.TryParse(tbFecha.Text, pFecha) Then
                lblMensaje.Text = "Fecha es requerida"
                tbFecha.Focus()
                Return
            End If

            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.Query(Of DtoRptCuadreEnvios)("EXEC sp_Rpt_CuadreEnvios @IdCompania, @Fecha, @IdUsuario, @IdAgencia",
                            New With {.IdCompania = pCompania,
                                      .Fecha = pFecha,
                                      .IdUsuario = Class_Seccion.IdUsuario,
                                      .IdAgencia = Class_Seccion.IdAgencia}).ToList()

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
                lblCabecera.Text = "CUADRE DE ENVIOS " & pFecha.ToString("dd/MM/yyyy")

                ' Cierre del dia: deja registrado/actualizado el ingreso del dia en IgOperaciones
                ' (si ya existe para usuario + fecha + concepto solo se actualiza el importe).
                Try
                    lblMensaje.Text = Class_Consultas.ActualizarCierreDia(db, pCompania, 5, pFecha, q.Sum(Function(x) x.Cobrado))
                Catch ex As Exception
                    lblMensaje.Text = "No se pudo actualizar el cierre en IgOperaciones. (" & ex.Message & ")"
                End Try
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
