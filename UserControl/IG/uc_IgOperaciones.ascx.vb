Imports Dapper

' Mantenimiento / consulta de operaciones de Ingresos y Gastos (IgOperaciones).
' Lo comparten ig_Cheques (CK), ig_Ingresos (DP, con carga automatica), ig_Ingresos_Add (DP digitados),
' ig_Operaciones / ig_Consultas (todos los tipos, solo consulta) e ig_AnularOp (consulta + anular).
'
' Las reglas de negocio las valida spIgOperaciones_* con THROW. El origen (ingreso/gasto) y el grupo de la
' operacion NO se capturan: los fija el concepto, asi nunca pueden contradecirlo.
Partial Public Class uc_IgOperaciones
    Inherits System.Web.UI.UserControl

#Region "Propiedades (se fijan desde la pagina que aloja el control)"

    Public Property Titulo As String
        Get
            Return CStr(If(ViewState("Titulo"), "OPERACIONES"))
        End Get
        Set(value As String)
            ViewState("Titulo") = value
        End Set
    End Property

    ' "CK", "DP" o "" (todos los tipos; en ese caso no se pueden crear operaciones)
    Public Property TipDoc As String
        Get
            Return CStr(If(ViewState("TipDoc"), ""))
        End Get
        Set(value As String)
            ViewState("TipDoc") = value
        End Set
    End Property

    ' Solo las digitadas (excluye las de la carga automatica)
    Public Property SoloManuales As Boolean
        Get
            Return CBool(If(ViewState("SoloManuales"), False))
        End Get
        Set(value As Boolean)
            ViewState("SoloManuales") = value
        End Set
    End Property

    Public Property PermiteCrear As Boolean
        Get
            Return CBool(If(ViewState("PermiteCrear"), True))
        End Get
        Set(value As Boolean)
            ViewState("PermiteCrear") = value
        End Set
    End Property

    Public Property PermiteEditar As Boolean
        Get
            Return CBool(If(ViewState("PermiteEditar"), True))
        End Get
        Set(value As Boolean)
            ViewState("PermiteEditar") = value
        End Set
    End Property

    Public Property PermiteAnular As Boolean
        Get
            Return CBool(If(ViewState("PermiteAnular"), True))
        End Get
        Set(value As Boolean)
            ViewState("PermiteAnular") = value
        End Set
    End Property

    Public Property MostrarCargaAuto As Boolean
        Get
            Return CBool(If(ViewState("MostrarCargaAuto"), False))
        End Get
        Set(value As Boolean)
            ViewState("MostrarCargaAuto") = value
        End Set
    End Property

#End Region

    Dim pCompania As Integer

    Private ReadOnly Property OrigenTipDoc As Integer
        Get
            If TipDoc = "DP" Then Return 1
            If TipDoc = "CK" Then Return 2
            Return 0
        End Get
    End Property

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then
            lblTitulo.Text = Titulo
            tbDesde.Text = New Date(Date.Today.Year, Date.Today.Month, 1).ToString("yyyy-MM-dd")
            tbHasta.Text = Date.Today.ToString("yyyy-MM-dd")
            tbMesCarga.Text = Date.Today.ToString("yyyy-MM")
            btnCargar.Visible = MostrarCargaAuto
            divCarga.Visible = MostrarCargaAuto
            Try
                IgCombos.CuentasBancarias(ddlFiltroCuenta, pCompania, "Todas")
                divFiltroTipo.Visible = TipDoc = ""
                If TipDoc = "" Then IgCombos.TiposDocumentos(ddlFiltroTipoDoc, "Todos")
            Catch ex As Exception
                lblMensaje.Text = "No se pudieron cargar los filtros. (" & ex.Message & ")"
            End Try
            refrescar()
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Sub refrescar()
        Dim desde, hasta As Date
        If Not Date.TryParse(tbDesde.Text, desde) OrElse Not Date.TryParse(tbHasta.Text, hasta) Then
            lblMensaje.Text = "Indique un rango de fechas valido."
            Return
        End If
        If desde > hasta Then
            lblMensaje.Text = "La fecha 'desde' no puede ser mayor que 'hasta'."
            Return
        End If

        Dim codigoTipo As String = TipDoc
        If codigoTipo = "" AndAlso ddlFiltroTipoDoc.SelectedValue <> "0" Then codigoTipo = ddlFiltroTipoDoc.SelectedValue
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim filas = db.Query(Of dtoIgOperacionItem)(
                    "EXEC spIgOperaciones_List @IdCompania, @Desde, @Hasta, @IdTipDoc, @Origen, @IdCuenta, @Estado, @EsAutomatica",
                    New With {.IdCompania = pCompania, .Desde = desde, .Hasta = hasta, .IdTipDoc = codigoTipo, .Origen = OrigenTipDoc,
                              .IdCuenta = CInt(ddlFiltroCuenta.SelectedValue), .Estado = CInt(ddlFiltroEstado.SelectedValue),
                              .EsAutomatica = If(SoloManuales, 0, -1)}).ToList()
                rptOperaciones.DataSource = filas
                rptOperaciones.DataBind()

                ' Los totales solo cuentan operaciones activas
                Dim activas = filas.Where(Function(f) f.Estado = 1)
                lblTotales.Text = "Ingresos: " & activas.Sum(Function(f) f.Ingresos).ToString("N2") &
                                  "   Gastos: " & activas.Sum(Function(f) f.Gastos).ToString("N2") &
                                  "   Neto: " & (activas.Sum(Function(f) f.Ingresos) - activas.Sum(Function(f) f.Gastos)).ToString("N2")
            End Using
            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            btnCrear.Visible = PermiteCrear AndAlso TipDoc <> ""
            btnCrear.Enabled = True
            btnEditar.Visible = False
            btnGuardar.Visible = False
            btnAnular.Visible = False
            btnReactivar.Visible = False
            btnCargar.Visible = MostrarCargaAuto
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        refrescar()
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Private Sub CargarCombos(ByVal origen As Integer, ByVal idCuentaActual As Integer, ByVal idConceptoActual As Integer)
        IgCombos.CuentasActivas(ddlCuenta, pCompania, "-- Seleccione --", idCuentaActual)
        IgCombos.Conceptos(ddlConcepto, pCompania, origen, "-- Seleccione --", idConceptoActual)
    End Sub

    Function mSelecciona(ByVal pOperacion As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgOperacionDet)("EXEC spIgOperaciones_Edit @IdCompania, @IdOperacion",
                              New With {.IdCompania = pCompania, .IdOperacion = pOperacion})
                If dat Is Nothing Then
                    lblMensaje.Text = "La operacion no existe."
                    Return False
                End If
                CargarCombos(dat.Origen, dat.CuentaId, dat.IdConcepto)
                tbIdOperacion.Text = dat.IdOperacion.ToString()
                hfTipDoc.Value = dat.IdTipDoc.Trim()
                hfAutomatica.Value = If(dat.EsAutomatica, "1", "0")
                tbTipoDoc.Text = dat.IdTipDoc.Trim() & " - " & dat.DescTipDoc
                tbFecha.Text = dat.Fecha
                tbNumero.Text = dat.Numero.ToString()
                ddlCuenta.SelectedValue = dat.CuentaId.ToString()
                ddlConcepto.SelectedValue = dat.IdConcepto.ToString()
                tbImporte.Text = dat.Importe.ToString("0.00")
                tbBeneficiario.Text = dat.Beneficiario
                tbNota.Text = dat.Nota
                lblEstado.Text = dat.DescEstado & If(dat.EsAutomatica, " (carga automatica)", "")
                lblEstado.ForeColor = If(dat.Estado = 1, Drawing.Color.Blue, Drawing.Color.Red)

                CambiarCampos(False)
                ' Las automaticas se reemplazan al recargar el mes: solo se anulan, no se editan
                btnEditar.Visible = dat.Estado = 1 AndAlso PermiteEditar AndAlso Not dat.EsAutomatica
                btnAnular.Visible = dat.Estado = 1 AndAlso PermiteAnular
                btnReactivar.Visible = dat.Estado = 3 AndAlso PermiteAnular
                tbNota.Enabled = btnAnular.Visible OrElse btnReactivar.Visible
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptOperaciones_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptOperaciones.ItemCommand
        If e.CommandName = "select" AndAlso mSelecciona(CInt(ClsFunciones.ValidarNumero(e.CommandArgument))) Then
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Visible = PermiteCrear AndAlso TipDoc <> ""
            btnCrear.Enabled = True
            btnGuardar.Visible = False
            btnCargar.Visible = False
        End If
    End Sub

    Private Sub mLimpiarCampos()
        tbIdOperacion.Text = Nothing
        tbTipoDoc.Text = Nothing
        tbFecha.Text = Nothing
        tbNumero.Text = Nothing
        tbImporte.Text = Nothing
        tbBeneficiario.Text = Nothing
        tbNota.Text = Nothing
    End Sub

    Private Sub CambiarCampos(ByVal habilitado As Boolean)
        tbFecha.Enabled = habilitado
        tbNumero.Enabled = habilitado
        ddlCuenta.Enabled = habilitado
        ddlConcepto.Enabled = habilitado
        tbImporte.Enabled = habilitado
        tbBeneficiario.Enabled = habilitado
        tbNota.Enabled = habilitado
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        mLimpiarCampos()
        Try
            CargarCombos(OrigenTipDoc, 0, 0)
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
        tbIdOperacion.Text = "0"
        hfTipDoc.Value = TipDoc
        hfAutomatica.Value = "0"
        tbTipoDoc.Text = TipDoc
        tbFecha.Text = Date.Today.ToString("yyyy-MM-dd")
        tbNumero.Text = "0"
        CambiarCampos(True)
        lblEstado.Text = "(NUEVA)"
        lblEstado.ForeColor = Drawing.Color.Blue
        divListado.Visible = False
        divFormulario.Visible = True
        btnCrear.Enabled = False
        btnEditar.Visible = False
        btnAnular.Visible = False
        btnReactivar.Visible = False
        btnGuardar.Visible = True
        btnCargar.Visible = False
    End Sub

    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click
        pnlMensaje.Visible = False
        btnCrear.Enabled = True
        btnEditar.Visible = False
        btnAnular.Visible = False
        btnReactivar.Visible = False
        btnGuardar.Visible = True
        CambiarCampos(True)
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Dim fecha As Date
        If Not Date.TryParse(tbFecha.Text, fecha) Then
            lblMensaje.Text = "Indique una fecha valida."
            Return
        End If
        Dim importe As Decimal
        If Not Decimal.TryParse(tbImporte.Text, importe) Then
            lblMensaje.Text = "El importe no es un numero valido."
            Return
        End If
        Dim numero As Integer
        If Not Integer.TryParse(If(tbNumero.Text.Trim() = "", "0", tbNumero.Text), numero) Then
            lblMensaje.Text = "El numero no es valido."
            Return
        End If
        If CInt(ddlCuenta.SelectedValue) = 0 Then
            lblMensaje.Text = "Seleccione la cuenta."
            Return
        End If
        If CInt(ddlConcepto.SelectedValue) = 0 Then
            lblMensaje.Text = "Seleccione el concepto."
            Return
        End If

        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Integer)(
                    "EXEC spIgOperaciones_Mant @IdOperacion, @IdCompania, @UsuarioId, @Numero, @Fecha, @IdTipDoc, @IdConcepto, @IdCuenta, @Importe, @Beneficiario, @Nota",
                    New With {.IdOperacion = CInt(ClsFunciones.ValidarNumero(tbIdOperacion.Text)), .IdCompania = pCompania,
                              .UsuarioId = Class_Seccion.IdUsuario, .Numero = numero, .Fecha = fecha, .IdTipDoc = hfTipDoc.Value,
                              .IdConcepto = CInt(ddlConcepto.SelectedValue), .IdCuenta = CInt(ddlCuenta.SelectedValue),
                              .Importe = importe, .Beneficiario = tbBeneficiario.Text, .Nota = tbNota.Text})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            tbImporte.Focus()
        End Try
    End Sub

    Private Sub CambiarEstado(ByVal nuevo As Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgOperaciones_Est @IdCompania, @IdOperacion, @Estado, @Nota",
                           New With {.IdCompania = pCompania, .IdOperacion = CInt(ClsFunciones.ValidarNumero(tbIdOperacion.Text)),
                                     .Estado = nuevo, .Nota = tbNota.Text})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub btnAnular_Click(sender As Object, e As EventArgs) Handles btnAnular.Click
        CambiarEstado(3)
    End Sub

    Protected Sub btnReactivar_Click(sender As Object, e As EventArgs) Handles btnReactivar.Click
        CambiarEstado(1)
    End Sub

    ' Carga automatica de ingresos (depositos DP) del mes indicado desde los cobros (RecibosDetalle)
    Protected Sub btnCargar_Click(sender As Object, e As EventArgs) Handles btnCargar.Click
        Dim mes As Date
        If Not Date.TryParse(tbMesCarga.Text & "-01", mes) Then
            lblMensaje.Text = "Indique el mes a cargar."
            Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim r = db.QueryFirstOrDefault(Of dtoIgCargaAuto)("EXEC spIgIngresosAuto @IdCompania, @Desde, @Hasta, @IdUsuario",
                            New With {.IdCompania = pCompania, .Desde = mes, .Hasta = mes.AddMonths(1).AddDays(-1), .IdUsuario = Class_Seccion.IdUsuario})
                tbDesde.Text = mes.ToString("yyyy-MM-dd")
                tbHasta.Text = mes.AddMonths(1).AddDays(-1).ToString("yyyy-MM-dd")
                refrescar()
                Dim msg As String = "Ingresos cargados: " & r.Cargadas.ToString() & "."
                If r.SinConcepto > 0 Then msg &= " " & r.SinConcepto.ToString() & " cobro(s) por tipo de factura sin concepto asociado (Conceptos > Tipo factura)."
                If r.SinCuenta > 0 Then msg &= " " & r.SinCuenta.ToString() & " cobro(s) cuyo concepto no tiene cuenta de ingreso activa."
                lblMensaje.Text = msg
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al cargar ingresos del mes. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
