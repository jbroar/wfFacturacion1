Imports Dapper
Imports System.Data

Partial Public Class servRecibos
    Inherits System.Web.UI.Page

    Const ModuloRecibo As String = "SERVRECIBO"

    Dim pCompania As Integer

    ' Facturas elegidas en el paso 1 (se vuelven a leer de la base al guardar, no se confia en lo que muestra la pantalla).
    Private Property FacturasSeleccionadas As List(Of Integer)
        Get
            Return If(TryCast(ViewState("FacturasSeleccionadas"), List(Of Integer)), New List(Of Integer))
        End Get
        Set(value As List(Of Integer))
            ViewState("FacturasSeleccionadas") = value
        End Set
    End Property

    Private Property IdClienteRecibo As Integer
        Get
            Return If(ViewState("IdClienteRecibo") Is Nothing, 0, CInt(ViewState("IdClienteRecibo")))
        End Get
        Set(value As Integer)
            ViewState("IdClienteRecibo") = value
        End Set
    End Property

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        lblMensaje.Text = Nothing

        If Not Page.IsPostBack Then
            refrescar()
        End If
    End Sub

    Private Function ListaPendientes() As List(Of dtoLvPendiente)
        Using db = DbConnectionFactory.CrearConexion()
            Return db.Query(Of dtoLvPendiente)("EXEC sp_ServFacturas_PendContado_list @pCompania",
                                               New With {.pCompania = pCompania}).ToList()
        End Using
    End Function

    Private Sub refrescar()
        Try
            Dim lista = ListaPendientes()
            rptPendientes.DataSource = lista
            rptPendientes.DataBind()
            lblSinPendientes.Visible = (lista.Count = 0)
            btnSeleccionar.Visible = (lista.Count > 0)

            FacturasSeleccionadas = New List(Of Integer)
            IdClienteRecibo = 0
            divPendientes.Visible = True
            divRecibo.Visible = False
            btnListar.Visible = False
            btnGuardar.Visible = False
            pnlMensaje.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "La lista de facturas pendientes no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnSeleccionar_Click(sender As Object, e As EventArgs) Handles btnSeleccionar.Click
        Dim ids As New List(Of Integer)
        Dim clientes As New HashSet(Of Integer)

        For Each item As RepeaterItem In rptPendientes.Items
            If CType(item.FindControl("chkSel"), CheckBox).Checked Then
                ids.Add(CInt(CType(item.FindControl("hfIdFactura"), HiddenField).Value))
                clientes.Add(CInt(CType(item.FindControl("hfIdCliente"), HiddenField).Value))
            End If
        Next

        If ids.Count = 0 Then
            lblMensaje.Text = "No hay facturas seleccionadas para aplicar el cobro."
            Return
        End If
        If clientes.Count > 1 Then
            lblMensaje.Text = "Seleccione facturas de un solo cliente por recibo."
            Return
        End If

        Try
            FacturasSeleccionadas = ids
            IdClienteRecibo = clientes.First()
            MostrarRecibo()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    ' Facturas elegidas con su pendiente actual en la base de datos.
    Private Function PendientesElegidas() As List(Of dtoLvPendiente)
        Dim ids = FacturasSeleccionadas
        Return ListaPendientes().Where(Function(p) ids.Contains(p.IdFactura) AndAlso p.IdCliente = IdClienteRecibo).ToList()
    End Function

    Private Sub MostrarRecibo()
        Dim elegidas = PendientesElegidas()
        If elegidas.Count = 0 Then
            lblMensaje.Text = "Las facturas seleccionadas ya no estan pendientes."
            refrescar()
            Return
        End If

        Using db = DbConnectionFactory.CrearConexion()
            tbRecibo.Text = db.ExecuteScalar(Of Integer)("EXEC sp_FacturaSecuenciaMensual_peek @IdCompania, @Modulo, @FechaFactura",
                New With {.IdCompania = pCompania, .Modulo = ModuloRecibo, .FechaFactura = Today}).ToString()
        End Using

        tbFecha.Text = Today.ToString("dd/MM/yyyy")
        tbCliente.Text = elegidas.First().NombreComp
        tbImporte.Text = elegidas.Sum(Function(p) p.Pendiente).ToString("N2")
        tbComentario.Text = Nothing
        rptCobro.DataSource = elegidas
        rptCobro.DataBind()

        divPendientes.Visible = False
        divRecibo.Visible = True
        btnListar.Visible = True
        btnGuardar.Visible = True
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Dim elegidas = PendientesElegidas()
        If elegidas.Count = 0 OrElse elegidas.Count <> FacturasSeleccionadas.Count Then
            lblMensaje.Text = "Alguna factura seleccionada ya no esta pendiente. Vuelva a seleccionar."
            refrescar()
            Return
        End If

        Dim detalle As New DataTable()
        detalle.Columns.Add("IdFactura", GetType(Integer))
        detalle.Columns.Add("Cobrado", GetType(Decimal))
        For Each p In elegidas
            detalle.Rows.Add(p.IdFactura, p.Pendiente)
        Next

        Dim fecha As Date = Today
        Dim importe As Decimal = elegidas.Sum(Function(p) p.Pendiente)
        Dim cliente As String = elegidas.First().NombreComp

        Try
            Dim creado As dtoLvReciboCreado
            Using db = DbConnectionFactory.CrearConexion()
                Dim prm As New DynamicParameters()
                prm.Add("@IdCompania", pCompania)
                prm.Add("@FecRecibo", fecha, DbType.Date)
                prm.Add("@IdCliente", IdClienteRecibo)
                prm.Add("@Comentario", If(tbComentario.Text.Trim() = "", "sin comentario", tbComentario.Text.Trim()), DbType.String)
                prm.Add("@Usuario", Class_Seccion.Usuario, DbType.String)
                prm.Add("@Detalles", detalle.AsTableValuedParameter("dbo.ServReciboDetalleType"))

                creado = db.QuerySingle(Of dtoLvReciboCreado)("dbo.sp_ServRecibos_Crear", prm, commandType:=CommandType.StoredProcedure)
            End Using

            Dim lineas As New List(Of Class_LavadoPrint.LineaRecibo)
            For Each p In elegidas
                lineas.Add(New Class_LavadoPrint.LineaRecibo With {.NumFactura = p.NumFactura, .FecFactura = p.FecFactura, .Placa = p.Placa, .Cobrado = p.Pendiente})
            Next

            ' Original y copia, como en los demas recibos.
            Class_POSPrint.AbrirParaImprimir(Me, Class_LavadoPrint.GenerarReciboHtml(creado.NumRecibo, fecha, cliente, lineas, importe, "Original", tbComentario.Text.Trim()))
            Class_POSPrint.AbrirParaImprimir(Me, Class_LavadoPrint.GenerarReciboHtml(creado.NumRecibo, fecha, cliente, lineas, importe, "Copia", tbComentario.Text.Trim()))

            refrescar()
            lblMensaje.Text = "Recibo " & creado.NumRecibo & " creado por " & importe.ToString("N2") & "."
        Catch ex As Exception
            lblMensaje.Text = "No se pudo crear el recibo. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
