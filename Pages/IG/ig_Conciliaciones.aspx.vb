Imports Dapper

' Conciliacion bancaria. Se crea en borrador (cuenta, corte, saldo del estado bancario), se marcan los
' movimientos que aparecen en el estado y se cierra cuando la diferencia es 0:
'   Diferencia = SaldoEstadoBancario - (SaldoInicial + movimientos conciliados)
' Los movimientos y depositos marcados quedan bloqueados (no se pueden anular).
' Las reglas las valida spIgConciliaciones_* con THROW.
Partial Public Class ig_Conciliaciones
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then
            CargarCuentas()
            refrescar()
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    Private Sub CargarCuentas()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim cuentas = db.Query(Of dtoIgCuentaCombo)(
                    "SELECT c.IdCuenta, c.DescCuenta, c.NumCuenta, NombreBanco = b.Nombre, c.Moneda, c.Estado " &
                    "FROM IgCuentas c INNER JOIN IgBancos b ON b.IdBanco = c.IdBanco " &
                    "WHERE c.IdCompania = @IdCompania ORDER BY b.Nombre, c.NumCuenta",
                    New With {.IdCompania = pCompania}).ToList()
                ddlFiltroCuenta.Items.Clear()
                ddlFiltroCuenta.Items.Add(New ListItem("Todas", "0"))
                ddlCuenta.Items.Clear()
                ddlCuenta.Items.Add(New ListItem("-- Seleccione --", "0"))
                For Each c In cuentas
                    Dim texto As String = c.NombreBanco & " - " & c.DescCuenta & " (" & c.NumCuenta & ") " & c.Moneda
                    ddlFiltroCuenta.Items.Add(New ListItem(texto, c.IdCuenta.ToString()))
                    If c.Estado.Trim() = "A" Then ddlCuenta.Items.Add(New ListItem(texto, c.IdCuenta.ToString()))
                Next
            End Using
        Catch ex As Exception
            lblMensaje.Text = "No se pudo cargar la lista de cuentas. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub MostrarVista(ByVal listado As Boolean, ByVal nueva As Boolean, ByVal detalle As Boolean)
        divListado.Visible = listado
        divNueva.Visible = nueva
        divDetalle.Visible = detalle
        btnCrear.Enabled = Not nueva
        If Not detalle Then
            btnGuardar.Visible = False
            btnCerrar.Visible = False
            btnAnular.Visible = False
        End If
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptConciliaciones.DataSource = db.Query(Of dtoIgConciliacionList)("EXEC spIgConciliaciones_List @IdCompania, @IdCuenta, @Estado",
                    New With {.IdCompania = pCompania, .IdCuenta = CInt(ddlFiltroCuenta.SelectedValue), .Estado = ddlFiltroEstado.SelectedValue}).ToList()
                rptConciliaciones.DataBind()
            End Using
            MostrarVista(True, False, False)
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

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        ddlCuenta.SelectedIndex = 0
        tbNuevaFecha.Text = Date.Today.ToString("yyyy-MM-dd")
        tbNuevoSaldo.Text = Nothing
        MostrarVista(False, True, False)
    End Sub

    Private Function LeerFecha(ByVal texto As String, ByRef fecha As Date) As Boolean
        If Not Date.TryParse(texto, fecha) Then
            lblMensaje.Text = "Indique una fecha de corte valida."
            Return False
        End If
        Return True
    End Function

    Protected Sub btnCrearConc_Click(sender As Object, e As EventArgs) Handles btnCrearConc.Click
        Dim fecha As Date, saldo As Decimal
        If Not LeerFecha(tbNuevaFecha.Text, fecha) Then Return
        If Not Decimal.TryParse(tbNuevoSaldo.Text, saldo) Then
            lblMensaje.Text = "El saldo del estado bancario no es un numero valido."
            Return
        End If
        If CInt(ddlCuenta.SelectedValue) = 0 Then
            lblMensaje.Text = "Seleccione la cuenta bancaria."
            Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim id As Long = db.ExecuteScalar(Of Long)(
                    "EXEC spIgConciliaciones_Mant 0, @IdCompania, @IdCuenta, @FechaCorte, @Saldo, @IdUsuario",
                    New With {.IdCompania = pCompania, .IdCuenta = CInt(ddlCuenta.SelectedValue), .FechaCorte = fecha,
                              .Saldo = saldo, .IdUsuario = Class_Seccion.IdUsuario})
                AbrirDetalle(id)
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub rptConciliaciones_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptConciliaciones.ItemCommand
        If e.CommandName = "select" Then AbrirDetalle(CLng(ClsFunciones.ValidarNumero(e.CommandArgument)))
    End Sub

    ' Carga cabecera, totales y movimientos de la conciliacion
    Private Sub AbrirDetalle(ByVal id As Long)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim cab = db.Query(Of dtoIgConciliacionList)("EXEC spIgConciliaciones_List @IdCompania, 0, ''",
                              New With {.IdCompania = pCompania}).FirstOrDefault(Function(c) c.IdConciliacion = id)
                If cab Is Nothing Then
                    lblMensaje.Text = "La conciliacion no existe."
                    Return
                End If
                Dim tot = db.QueryFirstOrDefault(Of dtoIgConciliacionTotales)("EXEC spIgConciliaciones_Totales @IdCompania, @Id",
                              New With {.IdCompania = pCompania, .Id = id})
                Dim movs = db.Query(Of dtoIgConcPendiente)("EXEC spIgConciliaciones_Pendientes @IdCompania, @Id",
                              New With {.IdCompania = pCompania, .Id = id}).ToList()

                Dim estado As String = cab.Estado.Trim()
                hfId.Value = id.ToString()
                hfEstado.Value = estado
                lblNumero.Text = id.ToString()
                lblEstado.Text = cab.DescEstado
                lblEstado.ForeColor = If(estado = "B", Drawing.Color.Blue, If(estado = "C", Drawing.Color.Green, Drawing.Color.Red))
                lblCuenta.Text = cab.NombreBanco & " - " & cab.DescCuenta & " (" & cab.NumCuenta & ") " & cab.Moneda
                tbFechaCorte.Text = tot.FechaCorte
                tbSaldoEstado.Text = tot.SaldoEstadoBancario.ToString("0.00")
                tbSaldoLibros.Text = tot.SaldoLibros.ToString("N2")
                tbDiferencia.Text = tot.Diferencia.ToString("N2")
                tbDiferencia.ForeColor = If(tot.Diferencia = 0, Drawing.Color.Green, Drawing.Color.Red)

                ' Cerrada o anulada: solo lectura (en cerrada se ven unicamente los movimientos conciliados)
                If estado <> "B" Then movs = movs.Where(Function(m) m.Marcado).ToList()
                rptPendientes.DataSource = movs
                rptPendientes.DataBind()

                Dim editable As Boolean = estado = "B"
                tbFechaCorte.Enabled = editable
                tbSaldoEstado.Enabled = editable
                For Each item As RepeaterItem In rptPendientes.Items
                    CType(item.FindControl("chkMarca"), CheckBox).Enabled = editable
                Next
                tbObservacion.Text = Nothing
                tbObservacion.Enabled = estado <> "X"
                btnGuardar.Visible = editable
                btnCerrar.Visible = editable
                btnAnular.Visible = estado <> "X"
            End Using
            MostrarVista(False, False, True)
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    ' Guarda cabecera y marcas. Devuelve False si algo fallo (el mensaje ya queda en lblMensaje)
    Private Function GuardarDetalle() As Boolean
        Dim id As Long = CLng(ClsFunciones.ValidarNumero(hfId.Value))
        Dim fecha As Date, saldo As Decimal
        If Not LeerFecha(tbFechaCorte.Text, fecha) Then Return False
        If Not Decimal.TryParse(tbSaldoEstado.Text, saldo) Then
            lblMensaje.Text = "El saldo del estado bancario no es un numero valido."
            Return False
        End If

        Dim ids As New List(Of String)
        For Each item As RepeaterItem In rptPendientes.Items
            If CType(item.FindControl("chkMarca"), CheckBox).Checked Then
                ids.Add(CType(item.FindControl("hidMov"), HiddenField).Value)
            End If
        Next

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim idCuenta As Integer = db.ExecuteScalar(Of Integer)("SELECT IdCuenta FROM IgConciliaciones WHERE IdConciliacion = @Id AND IdCompania = @IdCompania",
                                              New With {.Id = id, .IdCompania = pCompania})
                db.ExecuteScalar(Of Long)("EXEC spIgConciliaciones_Mant @Id, @IdCompania, @IdCuenta, @FechaCorte, @Saldo, @IdUsuario",
                    New With {.Id = id, .IdCompania = pCompania, .IdCuenta = idCuenta, .FechaCorte = fecha, .Saldo = saldo,
                              .IdUsuario = Class_Seccion.IdUsuario})
                db.Execute("EXEC spIgConciliaciones_SetMarcas @IdCompania, @Id, @Ids",
                           New With {.IdCompania = pCompania, .Id = id, .Ids = String.Join(",", ids)})
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If GuardarDetalle() Then
            AbrirDetalle(CLng(ClsFunciones.ValidarNumero(hfId.Value)))
            lblMensaje.Text = "Conciliacion guardada."
        End If
    End Sub

    Protected Sub btnCerrar_Click(sender As Object, e As EventArgs) Handles btnCerrar.Click
        If Not GuardarDetalle() Then Return
        Dim id As Long = CLng(ClsFunciones.ValidarNumero(hfId.Value))
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgConciliaciones_Cerrar @IdCompania, @Id, @IdUsuario",
                           New With {.IdCompania = pCompania, .Id = id, .IdUsuario = Class_Seccion.IdUsuario})
            End Using
            AbrirDetalle(id)
            lblMensaje.Text = "Conciliacion cerrada."
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            AbrirDetalle(id)   ' se recalculan los totales para ver la diferencia
        End Try
    End Sub

    Protected Sub btnAnular_Click(sender As Object, e As EventArgs) Handles btnAnular.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgConciliaciones_Anular @IdCompania, @Id, @Observacion",
                           New With {.IdCompania = pCompania, .Id = CLng(ClsFunciones.ValidarNumero(hfId.Value)), .Observacion = tbObservacion.Text})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
