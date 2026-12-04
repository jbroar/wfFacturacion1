Imports Dapper

' Libro diario: lineas de los comprobantes contables del rango, por fecha y numero.
' Los totales cuentan solo comprobantes vigentes (los anulados se listan tachados si se piden).
Partial Public Class ig_rpt_LibroDiario
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then
            tbDesde.Text = New Date(Date.Today.Year, Date.Today.Month, 1).ToString("yyyy-MM-dd")
            tbHasta.Text = Date.Today.ToString("yyyy-MM-dd")
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Function Consultar() As List(Of dtoIgRptLibro)
        Dim desde, hasta As Date
        If Not Date.TryParse(tbDesde.Text, desde) OrElse Not Date.TryParse(tbHasta.Text, hasta) Then
            lblMensaje.Text = "Indique un rango de fechas valido."
            Return Nothing
        End If
        If desde > hasta Then
            lblMensaje.Text = "La fecha 'desde' no puede ser mayor que 'hasta'."
            Return Nothing
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Return db.Query(Of dtoIgRptLibro)("EXEC spIgRpt_LibroDiario @IdCompania, @Desde, @Hasta, @IncluirAnulados",
                    New With {.IdCompania = pCompania, .Desde = desde, .Hasta = hasta, .IncluirAnulados = chkAnulados.Checked}).ToList()
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return Nothing
        End Try
    End Function

    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        Dim filas = Consultar()
        If filas Is Nothing Then
            divResultado.Visible = False
            Return
        End If
        rptLibro.DataSource = filas
        rptLibro.DataBind()
        lblTitulo.Text = "Del " & ClsFunciones.FechaDMA(tbDesde.Text) & " al " & ClsFunciones.FechaDMA(tbHasta.Text)
        Dim vigentes = filas.Where(Function(f) f.Estado.Trim() <> "X")
        lblDebito.Text = vigentes.Sum(Function(f) f.Debito).ToString("N2")
        lblCredito.Text = vigentes.Sum(Function(f) f.Credito).ToString("N2")
        divResultado.Visible = True
    End Sub

    Protected Sub btnExportar_Click(sender As Object, e As EventArgs) Handles btnExportar.Click
        Dim filas = Consultar()
        If filas Is Nothing Then Return
        IgCsv.Enviar(Response, "libro_diario_" & Date.Today.ToString("yyyyMMdd") & ".csv",
                     {"Fecha", "Comprobante", "Concepto", "Codigo", "Cuenta", "Debito", "Credito", "Estado"},
                     filas.Select(Function(f) New String() {f.Fecha, f.Numero.ToString(), f.Concepto, f.Codigo, f.Nombre,
                                                            IgCsv.Num(f.Debito), IgCsv.Num(f.Credito),
                                                            If(f.Estado.Trim() = "X", "Anulado", "Vigente")}).ToList())
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
