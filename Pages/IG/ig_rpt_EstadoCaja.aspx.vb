Imports Dapper

' Estado de caja: movimientos de efectivo vigentes del rango con saldo corrido.
' La primera fila es el saldo anterior (saldo inicial + movimientos previos al rango).
Partial Public Class ig_rpt_EstadoCaja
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
            Try
                IgCombos.Cajas(ddlCaja, pCompania, "-- Seleccione --", False)
            Catch ex As Exception
                lblMensaje.Text = "No se pudo cargar la lista de cajas. (" & ex.Message & ")"
            End Try
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    ' Valida filtros y trae las filas; Nothing si hay algun error (el mensaje queda en lblMensaje)
    Private Function Consultar() As List(Of dtoIgRptMovimiento)
        Dim desde, hasta As Date
        If CInt(ddlCaja.SelectedValue) = 0 Then
            lblMensaje.Text = "Seleccione la caja."
            Return Nothing
        End If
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
                Return db.Query(Of dtoIgRptMovimiento)("EXEC spIgRpt_EstadoCaja @IdCompania, @IdCaja, @Desde, @Hasta",
                    New With {.IdCompania = pCompania, .IdCaja = CInt(ddlCaja.SelectedValue), .Desde = desde, .Hasta = hasta}).ToList()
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
        rptMov.DataSource = filas
        rptMov.DataBind()
        lblTitulo.Text = ddlCaja.SelectedItem.Text & "  |  " & ClsFunciones.FechaDMA(tbDesde.Text) & " al " & ClsFunciones.FechaDMA(tbHasta.Text)
        lblEntradas.Text = filas.Sum(Function(f) f.Entrada).ToString("N2")
        lblSalidas.Text = filas.Sum(Function(f) f.Salida).ToString("N2")
        lblSaldoFinal.Text = filas.Last().Saldo.ToString("N2")
        divResultado.Visible = True
    End Sub

    Protected Sub btnExportar_Click(sender As Object, e As EventArgs) Handles btnExportar.Click
        Dim filas = Consultar()
        If filas Is Nothing Then Return
        IgCsv.Enviar(Response, "estado_caja_" & Date.Today.ToString("yyyyMMdd") & ".csv",
                     {"Fecha", "Tipo", "Origen", "Concepto", "Entradas", "Salidas", "Saldo"},
                     filas.Select(Function(f) New String() {f.Fecha, f.DescTipo, f.NumeroReferencia, f.Concepto,
                                                            IgCsv.Num(f.Entrada), IgCsv.Num(f.Salida), IgCsv.Num(f.Saldo)}).ToList())
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
