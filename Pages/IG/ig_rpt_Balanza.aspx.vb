Imports Dapper

' Balanza de comprobacion por cuenta contable (saldo anterior, debitos, creditos y saldo final).
' Como cada comprobante cuadra, los debitos y creditos del periodo siempre deben coincidir.
Partial Public Class ig_rpt_Balanza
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

    Private Function Consultar() As List(Of dtoIgRptBalanza)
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
                Return db.Query(Of dtoIgRptBalanza)("EXEC spIgRpt_Balanza @IdCompania, @Desde, @Hasta",
                    New With {.IdCompania = pCompania, .Desde = desde, .Hasta = hasta}).ToList()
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
        rptBalanza.DataSource = filas
        rptBalanza.DataBind()
        lblTitulo.Text = "Del " & ClsFunciones.FechaDMA(tbDesde.Text) & " al " & ClsFunciones.FechaDMA(tbHasta.Text)
        Dim deb As Decimal = filas.Sum(Function(f) f.Debitos)
        Dim cred As Decimal = filas.Sum(Function(f) f.Creditos)
        lblDebitos.Text = deb.ToString("N2")
        lblCreditos.Text = cred.ToString("N2")
        If filas.Count = 0 Then
            lblCuadre.Text = "No hay movimientos contables en el rango."
            lblCuadre.ForeColor = Drawing.Color.Black
        ElseIf deb = cred Then
            lblCuadre.Text = "Balanza cuadrada: debitos = creditos."
            lblCuadre.ForeColor = Drawing.Color.Green
        Else
            lblCuadre.Text = "ATENCION: la balanza no cuadra. Diferencia: " & (deb - cred).ToString("N2")
            lblCuadre.ForeColor = Drawing.Color.Red
        End If
        divResultado.Visible = True
    End Sub

    Protected Sub btnExportar_Click(sender As Object, e As EventArgs) Handles btnExportar.Click
        Dim filas = Consultar()
        If filas Is Nothing Then Return
        IgCsv.Enviar(Response, "balanza_" & Date.Today.ToString("yyyyMMdd") & ".csv",
                     {"Codigo", "Cuenta", "Tipo", "Saldo anterior", "Debitos", "Creditos", "Saldo final"},
                     filas.Select(Function(f) New String() {f.Codigo, f.Nombre, f.TipoCuenta, IgCsv.Num(f.SaldoAnterior),
                                                            IgCsv.Num(f.Debitos), IgCsv.Num(f.Creditos), IgCsv.Num(f.SaldoFinal)}).ToList())
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
