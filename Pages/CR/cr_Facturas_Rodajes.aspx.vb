Imports Dapper
Imports System.Globalization

Partial Public Class cr_Facturas_Rodajes
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "cr_Facturas_Rodajes.aspx"
    Dim pTipFactura As Integer = 4
    Dim pCompania As Integer
    Dim Modulo As String = "COMBUSTIBLE"
    Dim fecha As Date
    Dim pFechaValida As Boolean = True

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            tbFecha.Text = Today.Date.ToString("yyyy-MM-dd")
            refrescar()
        End If

        Try
            fecha = DateTime.ParseExact(tbFecha.Text, "dd/MM/yyyy", CultureInfo.InvariantCulture)
            lblMensaje.Text = Nothing
        Catch ex As Exception
            pFechaValida = False
            lblMensaje.Text = "Fecha inválida. Debe tener el formato dd/mm/aaaa."
            tbFecha.Focus()
        End Try
    End Sub

    Private Sub refrescar()
        Try
            Dim monto As Double = 0
            divListado.Visible = True

            Using db = DbConnectionFactory.CrearConexion()
                Dim caliente = db.QueryFirstOrDefault(Of dtoDescCodigo)("SELECT DescCodigo FROM Codigos WHERE IdCodigo = @IdCodigo AND IdMCodigo = @IdMCodigo",
                                                      New With {.IdCodigo = 1, .IdMCodigo = 11})
                If caliente IsNot Nothing Then monto = CDbl(caliente.DescCodigo)
                tbCaliente.Text = monto.ToString("n")

                monto = 0
                Dim expreso = db.QueryFirstOrDefault(Of dtoDescCodigo)("SELECT DescCodigo FROM Codigos WHERE IdCodigo = @IdCodigo AND IdMCodigo = @IdMCodigo",
                                                     New With {.IdCodigo = 2, .IdMCodigo = 11})
                If expreso IsNot Nothing Then monto = CDbl(expreso.DescCodigo)
                tbExpreso.Text = monto.ToString("n")

                monto = 0
                Dim lavado = db.QueryFirstOrDefault(Of dtoDescCodigo)("SELECT DescCodigo FROM Codigos WHERE IdCodigo = @IdCodigo AND IdMCodigo = @IdMCodigo",
                                                    New With {.IdCodigo = 1, .IdMCodigo = 12})
                If lavado IsNot Nothing Then monto = CDbl(lavado.DescCodigo)
                tbLavado.Text = monto.ToString("n")
            End Using

            tbFestivo.Text = 0
            pnlMensaje.Visible = False
            btnCrear.Enabled = True
            CargarTablas()
        Catch ex As Exception
            lblMensaje.Text = "Lista de registos no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub CargarTablas()
        Using db = DbConnectionFactory.CrearConexion()
            rpt_FichasSocio.DataSource = db.Query(Of dtoSelectFichaRodaje)("EXEC spSelect_FichaRodaje @IdCompania, @FecFactura",
                                                   New With {.IdCompania = pCompania, .FecFactura = fecha}).ToList()
            rpt_FichasSocio.DataBind()

            rpt_FacturasRodaje.DataSource = Class_Listas.Busca_FactRodaje(pCompania, fecha).ToList()
            rpt_FacturasRodaje.DataBind()
        End Using
        tbFecha.Focus()
    End Sub

    Protected Sub rpt_FichasSocio_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_FichasSocio.ItemCommand
        If Not pFechaValida Then Return

        If drpLavado.SelectedValue = "0" Then
            lblMensaje.Text = "Debe especificar el lavado Si o No."
            drpLavado.Focus()
            Return
        End If

        Dim pFicha As String = e.CommandArgument

        Using db = DbConnectionFactory.CrearConexion()
        Using tran = db.BeginTransaction()
            ' Numero y factura en una sola transaccion: si falla, no se salta la secuencia
            Dim pIdFactura As Integer = Class_Consultas.Secuencia(db, tran, pCompania, "COMBUSTIBLE", fecha, Class_Seccion.Usuario)

            Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                "EXEC sp_Facturas_Rodaje @usuario, @Programa, @IdCompania, @FecFactura, @IdFicha, @IdFactura, @TipFactura, @Festivo, @Lavado",
                New With {.usuario = Class_Seccion.Usuario,
                          .Programa = pPrograma,
                          .idCompania = pCompania,
                          .FecFactura = fecha,
                          .IdFicha = pFicha,
                          .IdFactura = pIdFactura,
                          .TipFactura = pTipFactura,
                          .Festivo = tbFestivo.Text,
                          .Lavado = drpLavado.SelectedValue}, tran)

            If iRes < 0 Then
                tran.Rollback()
                lblMensaje.Text = "Datos no fueron transferido. Verifica e intentalo otra vez."
                tbFecha.Focus()
                Return
            End If

            tran.Commit()
        End Using
        End Using
        CargarTablas()
    End Sub

    Protected Sub rpt_FacturasRodaje_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_FacturasRodaje.ItemCommand
        Dim commandArgs() As String = e.CommandArgument.ToString().Split(New Char() {","c})
        Dim pIdFactura As Integer = CInt(commandArgs(0))
        Dim pFecFactura As Date = DateTime.ParseExact(commandArgs(1), "yyyy-MM-dd", CultureInfo.InvariantCulture)
        Dim pIdFicha As String = commandArgs(2)

        If e.CommandName = "select" Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_Facturas_Rodaje_Delete @IdCompania, @IdFactura, @FecFactura, @IdFicha",
                               New With {.IdCompania = pCompania,
                                         .IdFactura = pIdFactura,
                                         .FecFactura = pFecFactura,
                                         .IdFicha = pIdFicha,
                                         .Estado = "I"})
                End Using
                CargarTablas()
            Catch ex As Exception
                lblMensaje.Text = ex.Message
            End Try
        End If
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        If Not pFechaValida Then Return
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        If Not pFechaValida Then Return

        If drpLavado.SelectedValue = "0" Then
            lblMensaje.Text = "Debe especificar el lavado Si o No."
            drpLavado.Focus()
            Return
        End If

        If RTrim(tbFestivo.Text) = Nothing Then
            tbFestivo.Text = 0
        End If

        Dim pFactura As Integer = 0

        Using db = DbConnectionFactory.CrearConexion()
        Using tran = db.BeginTransaction()
            ' Todo el lote en una transaccion: si algo falla, se revierten facturas y numeros
            For Each r As System.Web.UI.WebControls.RepeaterItem In rpt_FichasSocio.Items
                Dim IdFicha As String = CType(r.FindControl("lblIdFicha"), System.Web.UI.WebControls.Label).Text

                'Dim fecha As Date = CDate(tbFecFactura.Text)
                pFactura = Class_Consultas.Secuencia(db, tran, pCompania, "COMBUSTIBLE", fecha, Class_Seccion.Usuario)

                db.Execute("EXEC sp_Facturas_Rodaje @usuario, @programa, @IdCompania, @FecFactura, @IdFicha, @IdFactura, @TipFactura, @Festivo, @Lavado",
                New With {.usuario = Class_Seccion.Usuario,
                          .Programa = pPrograma,
                          .idCompania = pCompania,
                          .FecFactura = fecha,
                          .IdFicha = IdFicha,
                          .IdFactura = pFactura,
                          .TipFactura = pTipFactura,
                          .Festivo = tbFestivo.Text,
                          .Lavado = drpLavado.SelectedValue}, tran)
            Next
            tran.Commit()
        End Using
        End Using
        CargarTablas()
    End Sub

    'Protected Sub btnSalir_Click(sender As Object, e As EventArgs) Handles btnSalir.Click
    '    Response.Cookies.Clear()
    '    Response.Redirect("~/Base_Rodajes.aspx")
    'End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
