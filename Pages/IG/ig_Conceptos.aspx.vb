Imports Dapper

' Conceptos de ingresos y gastos (IgConceptos). Cada concepto pertenece a un grupo (que fija la compania)
' y a un origen (Ingresos / Gastos). Reglas en spIgConceptos_* con THROW: descripcion unica por grupo,
' grupo y cuenta de la compania, un tipo de factura alimenta un solo concepto, y con operaciones
' registradas no se cambia el grupo ni el origen.
Partial Public Class ig_Conceptos
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then
            Try
                IgCombos.TiposOperaciones(ddlFiltroOrigen, "Todos")
                IgCombos.TiposOperaciones(ddlOrigen, "-- Seleccione --")
                IgCombos.TiposFactura(ddlTipFactura, "-- Ninguno --")
                CargarCombosCompania(0, 0)
            Catch ex As Exception
                lblMensaje.Text = "No se pudieron cargar los combos. (" & ex.Message & ")"
            End Try
            refrescar()
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

    ' Grupos y cuentas dependen de la compania; se conserva el actual aunque este inactivo
    Private Sub CargarCombosCompania(ByVal idGrupoActual As Integer, ByVal idCuentaActual As Integer)
        IgCombos.Grupos(ddlGrupo, pCompania, "-- Seleccione --", idGrupoActual)
        IgCombos.CuentasActivas(ddlCuentaIng, pCompania, "-- Ninguna --", idCuentaActual)
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptConceptos.DataSource = db.Query(Of dtoIgConceptoItem)("EXEC spIgConceptos_list @IdCompania, @Origen",
                    New With {.IdCompania = pCompania, .Origen = CInt(ddlFiltroOrigen.SelectedValue)}).ToList()
                rptConceptos.DataBind()
            End Using
            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            btnCrear.Enabled = True
            btnEditar.Visible = False
            btnGuardar.Visible = False
            btnActivar.Visible = False
            btnInactivar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registros no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub ddlFiltroOrigen_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlFiltroOrigen.SelectedIndexChanged
        refrescar()
    End Sub

    Protected Sub rptConceptos_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptConceptos.ItemCommand
        If e.CommandName <> "select" Then Return
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoIgConceptoItem)("EXEC spIgConceptos_Edit @IdCompania, @IdConcepto",
                              New With {.IdCompania = pCompania, .IdConcepto = CInt(ClsFunciones.ValidarNumero(e.CommandArgument))})
                If dat Is Nothing Then
                    lblMensaje.Text = "El concepto no existe."
                    Return
                End If
                CargarCombosCompania(dat.IdGrupo, If(dat.IdCuentaIng, 0))
                tbId.Text = dat.IdConcepto.ToString()
                tbDescripcion.Text = dat.Descripcion
                ddlGrupo.SelectedValue = dat.IdGrupo.ToString()
                ddlOrigen.SelectedValue = dat.Origen.ToString()
                ddlCuentaIng.SelectedValue = If(dat.IdCuentaIng, 0).ToString()
                ddlTipFactura.SelectedValue = If(dat.IdTipFactura, 0).ToString()
                lblEstado.Text = dat.DescEstado
                Dim activo As Boolean = dat.Estado = 1
                lblEstado.ForeColor = If(activo, Drawing.Color.Blue, Drawing.Color.Red)
                btnActivar.Visible = Not activo
                btnInactivar.Visible = activo
            End Using
            CambiarCampos(False)
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnEditar.Visible = True
            btnGuardar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub CambiarEstado(ByVal nuevo As Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC spIgConceptos_est @IdCompania, @IdConcepto, @Estado",
                           New With {.IdCompania = pCompania, .IdConcepto = CInt(ClsFunciones.ValidarNumero(tbId.Text)), .Estado = nuevo})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        CambiarEstado(1)
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        CambiarEstado(2)
    End Sub

    Private Sub mLimpiarCampos()
        tbId.Text = Nothing
        tbDescripcion.Text = Nothing
        ddlGrupo.SelectedIndex = 0
        ddlOrigen.SelectedIndex = 0
        ddlCuentaIng.SelectedIndex = 0
        ddlTipFactura.SelectedIndex = 0
    End Sub

    Private Sub CambiarCampos(ByVal habilitado As Boolean)
        tbDescripcion.Enabled = habilitado
        ddlGrupo.Enabled = habilitado
        ddlOrigen.Enabled = habilitado
        ddlCuentaIng.Enabled = habilitado
        ddlTipFactura.Enabled = habilitado
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If CInt(ddlGrupo.SelectedValue) = 0 Then
            lblMensaje.Text = "Seleccione el grupo."
            Return
        End If
        If CInt(ddlOrigen.SelectedValue) = 0 Then
            lblMensaje.Text = "Seleccione el origen."
            Return
        End If
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.ExecuteScalar(Of Integer)(
                    "EXEC spIgConceptos_Mant @IdConcepto, @IdCompania, @IdGrupo, @Descripcion, @Origen, @IdCuentaIng, @IdTipFactura",
                    New With {.IdConcepto = CInt(ClsFunciones.ValidarNumero(tbId.Text)), .IdCompania = pCompania,
                              .IdGrupo = CInt(ddlGrupo.SelectedValue), .Descripcion = tbDescripcion.Text,
                              .Origen = CInt(ddlOrigen.SelectedValue), .IdCuentaIng = CInt(ddlCuentaIng.SelectedValue),
                              .IdTipFactura = CInt(ddlTipFactura.SelectedValue)})
            End Using
            refrescar()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            tbDescripcion.Focus()
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        mLimpiarCampos()
        Try
            CargarCombosCompania(0, 0)
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
        tbId.Text = "0"
        CambiarCampos(True)
        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        divListado.Visible = False
        divFormulario.Visible = True
        btnActivar.Visible = False
        btnInactivar.Visible = False
        btnCrear.Enabled = False
        btnEditar.Visible = False
        btnGuardar.Visible = True
    End Sub

    Protected Sub btnEditar_Click(sender As Object, e As EventArgs) Handles btnEditar.Click
        pnlMensaje.Visible = False
        btnCrear.Enabled = True
        btnEditar.Visible = False
        btnGuardar.Visible = True
        CambiarCampos(True)
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Cookies.Clear()
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
