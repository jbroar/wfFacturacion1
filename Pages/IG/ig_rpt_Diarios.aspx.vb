Imports Dapper
Imports System.Text

' Ingresos y gastos por dia: matriz concepto x dia del mes (sp_igop_rpt_Dias), con totales de ingresos,
' de gastos y neto por dia. Informe HTML con exportacion a CSV (el .rdlc que usaba esta pagina no existia).
Partial Public Class ig_rpt_Diarios
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then
            tbMes.Text = Date.Today.ToString("yyyy-MM")
            Try
                IgCombos.CuentasBancarias(DrpCuentas, pCompania, "Todas las cuentas")
            Catch ex As Exception
                lblMensaje.Text = "No se pudo cargar la lista de cuentas. (" & ex.Message & ")"
            End Try
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Function Consultar(ByRef mes As Date) As List(Of dtoIgRptDiaMatriz)
        If Not Date.TryParse(tbMes.Text & "-01", mes) Then
            lblMensaje.Text = "Indique el mes."
            Return Nothing
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Return db.Query(Of dtoIgRptDiaMatriz)("EXEC sp_igop_rpt_Dias @IdCompania, @Cuenta, @Ano, @Mes",
                    New With {.IdCompania = pCompania, .Cuenta = CInt(DrpCuentas.SelectedValue), .Ano = mes.Year, .Mes = mes.Month}).ToList()
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return Nothing
        End Try
    End Function

    ' Importes por dia (1..31) de una fila
    Private Shared Function Dias(ByVal f As dtoIgRptDiaMatriz) As Decimal()
        Return {f.Dia01, f.Dia02, f.Dia03, f.Dia04, f.Dia05, f.Dia06, f.Dia07, f.Dia08, f.Dia09, f.Dia10, f.Dia11, f.Dia12,
                f.Dia13, f.Dia14, f.Dia15, f.Dia16, f.Dia17, f.Dia18, f.Dia19, f.Dia20, f.Dia21, f.Dia22, f.Dia23, f.Dia24,
                f.Dia25, f.Dia26, f.Dia27, f.Dia28, f.Dia29, f.Dia30, f.Dia31}
    End Function

    Private Shared Function Suma(ByVal filas As IEnumerable(Of dtoIgRptDiaMatriz), ByVal n As Integer) As Decimal
        Return filas.Sum(Function(f) Dias(f)(n))
    End Function

    Private Shared Function Celda(ByVal valor As Decimal) As String
        Return If(valor = 0, "", valor.ToString("N2"))
    End Function

    Protected Sub btnProcesar_Click(sender As Object, e As EventArgs) Handles btnProcesar.Click
        Dim mes As Date
        Dim filas = Consultar(mes)
        If filas Is Nothing Then
            divResultado.Visible = False
            Return
        End If
        Dim ndias As Integer = Date.DaysInMonth(mes.Year, mes.Month)
        Dim ing = filas.Where(Function(f) f.Grupo = 1).ToList()
        Dim gas = filas.Where(Function(f) f.Grupo = 2).ToList()

        Dim sb As New StringBuilder()
        sb.Append("<table class='table table-condensed' style='font-size:10px; font-family:calibri;'><thead><tr><th>CONCEPTO</th>")
        For d As Integer = 1 To ndias
            sb.Append("<th style='text-align:right;'>").Append(d).Append("</th>")
        Next
        sb.Append("<th style='text-align:right;'>TOTAL</th></tr></thead><tbody>")

        Dim bloque = Sub(titulo As String, lista As List(Of dtoIgRptDiaMatriz))
                         sb.Append("<tr style='background:#eef6f6; font-weight:bold;'><td colspan='").Append(ndias + 2).Append("'>").Append(titulo).Append("</td></tr>")
                         For Each f In lista
                             sb.Append("<tr><td>").Append(Server.HtmlEncode(f.Descripcion)).Append("</td>")
                             Dim v = Dias(f)
                             For d As Integer = 0 To ndias - 1
                                 sb.Append("<td style='text-align:right;'>").Append(Celda(v(d))).Append("</td>")
                             Next
                             sb.Append("<td style='text-align:right; font-weight:bold;'>").Append(f.Total.ToString("N2")).Append("</td></tr>")
                         Next
                         sb.Append("<tr style='font-weight:bold; border-top:1px solid #008080;'><td>TOTAL ").Append(titulo).Append("</td>")
                         For d As Integer = 0 To ndias - 1
                             sb.Append("<td style='text-align:right;'>").Append(Celda(Suma(lista, d))).Append("</td>")
                         Next
                         sb.Append("<td style='text-align:right;'>").Append(lista.Sum(Function(f) f.Total).ToString("N2")).Append("</td></tr>")
                     End Sub
        bloque("INGRESOS", ing)
        bloque("GASTOS", gas)

        sb.Append("<tr style='font-weight:bold; border-top:2px solid #008080;'><td>NETO DEL DIA</td>")
        For d As Integer = 0 To ndias - 1
            sb.Append("<td style='text-align:right;'>").Append(Celda(Suma(ing, d) - Suma(gas, d))).Append("</td>")
        Next
        sb.Append("<td style='text-align:right;'>").Append((ing.Sum(Function(f) f.Total) - gas.Sum(Function(f) f.Total)).ToString("N2")).Append("</td></tr>")
        sb.Append("</tbody></table>")

        litTabla.Text = sb.ToString()
        lblTitulo.Text = mes.ToString("MMMM yyyy") & " - " & DrpCuentas.SelectedItem.Text
        divResultado.Visible = True
    End Sub

    Protected Sub btnExportar_Click(sender As Object, e As EventArgs) Handles btnExportar.Click
        Dim mes As Date
        Dim filas = Consultar(mes)
        If filas Is Nothing Then Return
        Dim ndias As Integer = Date.DaysInMonth(mes.Year, mes.Month)
        Dim cab As New List(Of String)({"Grupo", "Concepto"})
        For d As Integer = 1 To ndias
            cab.Add(d.ToString())
        Next
        cab.Add("Total")
        Dim lineas As New List(Of String())
        For Each f In filas
            Dim fila As New List(Of String)({If(f.Grupo = 1, "Ingresos", "Gastos"), f.Descripcion})
            Dim v = Dias(f)
            For d As Integer = 0 To ndias - 1
                fila.Add(IgCsv.Num(v(d)))
            Next
            fila.Add(IgCsv.Num(f.Total))
            lineas.Add(fila.ToArray())
        Next
        IgCsv.Enviar(Response, "ingresos_gastos_dia_" & mes.ToString("yyyyMM") & ".csv", cab.ToArray(), lineas)
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
