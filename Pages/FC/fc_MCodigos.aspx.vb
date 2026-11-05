Imports Dapper
Imports wfFacturacion

Partial Public Class fc_MCodigos
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_MCodigos.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            mLimpiarCampos()
            Mrefrescar()
        End If
        lblMensaje.Text = Nothing
    End Sub

    '=====================================================================
    ' MAESTRO - MCodigos
    '=====================================================================

    Private Sub Mrefrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoMCodigoList)("EXEC sp_MCodigos_list").ToList()
                rptMCodigos.DataSource = lista
                rptMCodigos.DataBind()
            End Using

            pnlL_Maestros.Visible = True
            pnlD_Maestros.Visible = False
            pnlL_Detalles.Visible = False
            pnlD_Detalles.Visible = False
            pnlMensaje.Visible = False
            lblMCodigoDesc.Text = Nothing
            mLimpiarCampos()
            btnMEditar.Visible = False
            btnMGuardar.Visible = False
            btnMListar.Visible = False
        Catch ex As Exception
            pnlMensaje.Visible = True
            lblMensaje.Text = "Lista de maestro de Codigos no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Function mselecciona(ByVal pMCodigo As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.QueryFirstOrDefault(Of dtoMCodigoList)("EXEC sp_MCodigos_edit @IdMCodigo",
                                                   New With {.IdMCodigo = pMCodigo})
                If q IsNot Nothing Then
                    tbIdMCodigo.Text = pMCodigo
                    tbDescMCodigo.Text = q.DescMcodigo

                    Dim sDescCodigo As String = "(" & q.DescEstado & ")"
                    If q.Estado = "A" Or q.Estado = "N" Then
                        lblMEstado.ForeColor = Drawing.Color.Blue
                        lblMEstado.Text = sDescCodigo
                    Else
                        lblMEstado.ForeColor = Drawing.Color.Red
                        lblMEstado.Text = sDescCodigo
                        btnMEditar.Visible = False
                        btnMGuardar.Visible = False
                    End If
                End If
            End Using
            btnMEditar.Visible = True
            btnMListar.Visible = True
            NoDisponibles()
        Catch ex As Exception
            pnlMensaje.Visible = True
            lblMensaje.Text = "Problemas al seleccionar el codigo. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Function Mantenimiento() As Boolean
        Try
            If tbDescMCodigo.Text = Nothing Then
                lblMensaje.Text = "Descripcion del Codigo obligatorio ..."
                tbDescMCodigo.Focus()
                Return False
            End If

            Using db = DbConnectionFactory.CrearConexion()
                Dim iRes As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_MCodigos_mant @IdMCodigo, @DescMCodigo, @TipoFicha, @Estado",
                    New With {.IdMCodigo = tbIdMCodigo.Text, .DescMCodigo = tbDescMCodigo.Text,
                              .TipoFicha = "F", .Estado = "A"})
                If iRes <> 0 Then
                    lblMensaje.Text = "Actualizacion no realizada"
                    Return False
                End If
            End Using
            Mrefrescar()
        Catch ex As Exception
            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Private Sub btnMActivar_Click(sender As Object, e As EventArgs) Handles btnMActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_MCodigos_est @IdMCodigo, @Estado",
                       New With {.IdMCodigo = tbIdMCodigo.Text, .Estado = "A"})
        End Using
        Mrefrescar()
    End Sub

    Private Sub btnMInactivar_Click(sender As Object, e As EventArgs) Handles btnMInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_MCodigos_est @IdMCodigo, @Estado",
                       New With {.IdMCodigo = tbIdMCodigo.Text, .Estado = "I"})
        End Using
        Mrefrescar()
    End Sub

    Private Sub mLimpiarCampos()
        tbIdMCodigo.Text = Nothing
        tbDescMCodigo.Text = Nothing
        tbIdCodigo.Text = Nothing
        tbDescCodigo.Text = Nothing
        lblMEstado.Text = Nothing
    End Sub

    Sub Disponibles()
        tbIdMCodigo.Enabled = False
        tbDescMCodigo.Enabled = True
        tbDescMCodigo.ForeColor = Drawing.Color.Black
    End Sub

    Sub NoDisponibles()
        tbIdMCodigo.Enabled = False
        tbDescMCodigo.Enabled = False
        tbIdMCodigo.ForeColor = Drawing.Color.Black
        tbDescMCodigo.ForeColor = Drawing.Color.Black
    End Sub

    Protected Sub rptMCodigos_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptMCodigos.ItemCommand
        Dim pMCodigo As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
        tbIdMCodigo.Text = pMCodigo

        If e.CommandName = "editar" Then
            mselecciona(pMCodigo)
            NoDisponibles()
            pnlL_Maestros.Visible = False
            pnlD_Maestros.Visible = True
        ElseIf e.CommandName = "activar" Then
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_MCodigos_est @IdMCodigo, @Estado",
                           New With {.IdMCodigo = pMCodigo, .Estado = "A"})
            End Using
            Mrefrescar()
        ElseIf e.CommandName = "inactivar" Then
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_MCodigos_est @IdMCodigo, @Estado",
                           New With {.IdMCodigo = pMCodigo, .Estado = "I"})
            End Using
            Mrefrescar()
        ElseIf e.CommandName = "lista" Then
            Using db = DbConnectionFactory.CrearConexion()
                Dim est = db.QueryFirstOrDefault(Of dtoMCodigoList)("EXEC sp_MCodigos_edit @IdMCodigo",
                                                 New With {.IdMCodigo = pMCodigo})
                If est IsNot Nothing Then lblMCodigoDesc.Text = est.DescMcodigo
            End Using
            Drefrescar(pMCodigo)
            pnlL_Maestros.Visible = True
            pnlD_Maestros.Visible = False
        End If
    End Sub

    Protected Sub btnMGuardar_Click(sender As Object, e As EventArgs) Handles btnMGuardar.Click
        Mantenimiento()
    End Sub

    Protected Sub btnMListar_Click(sender As Object, e As EventArgs) Handles btnMListar.Click
        Mrefrescar()
    End Sub

    Protected Sub btnMCrear_Click(sender As Object, e As EventArgs) Handles btnMCrear.Click
        mLimpiarCampos()
        Disponibles()

        Using db = DbConnectionFactory.CrearConexion()
            Dim pRec As Integer = db.ExecuteScalar(Of Integer)(
                "DECLARE @r INT; EXEC @r = spMax_ID @IdCompania, @Tabla, @Fecha; SELECT ISNULL(@r, 0)",
                New With {.IdCompania = pCompania, .Tabla = "mcodigos", .Fecha = Date.Today})
            tbIdMCodigo.Text = pRec + 1
        End Using

        tbDescMCodigo.Focus()
        lblMEstado.Text = "(Nuevo)"
        lblMEstado.ForeColor = Drawing.Color.Blue
        lblMEstado.Font.Bold = True
        pnlL_Maestros.Visible = False
        pnlD_Maestros.Visible = True
        btnMListar.Visible = True
        btnMEditar.Visible = False
        btnMGuardar.Visible = True
    End Sub

    Protected Sub btnMEditar_Click(sender As Object, e As EventArgs) Handles btnMEditar.Click
        pnlMensaje.Visible = False
        btnMEditar.Visible = False
        btnMGuardar.Visible = True
        Disponibles()
    End Sub

    '=====================================================================
    ' DETALLE - Codigos
    '=====================================================================

    Private Sub Drefrescar(ByVal pMCodigo As Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoCodigosList)("EXEC sp_Codigos_list @IdMCodigo",
                                     New With {.IdMCodigo = pMCodigo}).ToList()
                rptCodigos.DataSource = lista
                rptCodigos.DataBind()
            End Using

            pnlL_Detalles.Visible = True
            pnlD_Detalles.Visible = False
            pnlMensaje.Visible = False
            dLimpiarCampos()
            btnDEditar.Visible = False
            btnDGuardar.Visible = False
            btnDListar.Visible = False
        Catch ex As Exception
            pnlMensaje.Visible = True
            lblMensaje.Text = "Lista de Codigos no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Function dMantenimiento() As Boolean
        Try
            If tbDescCodigo.Text = Nothing Then
                lblMensaje.Text = "Descripcion del Codigo obligatorio ..."
                tbDescCodigo.Focus()
                Return False
            End If

            Using db = DbConnectionFactory.CrearConexion()
                Dim existe As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Codigos_Exist @IdMCodigo, @IdCodigo",
                    New With {.IdMCodigo = tbIdMCodigo.Text, .IdCodigo = tbIdCodigo.Text})

                Dim iRes As Integer
                If existe = 0 Then
                    iRes = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_Codigos_Insert @IdMCodigo, @IdCodigo, @DescCodigo, @Estado",
                        New With {.IdMCodigo = tbIdMCodigo.Text, .IdCodigo = tbIdCodigo.Text,
                                  .DescCodigo = tbDescCodigo.Text, .Estado = "A"})
                Else
                    iRes = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_Codigos_Update @IdMCodigo, @IdCodigo, @DescCodigo, @Estado",
                        New With {.IdMCodigo = tbIdMCodigo.Text, .IdCodigo = tbIdCodigo.Text,
                                  .DescCodigo = tbDescCodigo.Text, .Estado = "A"})
                End If

                If iRes <> 0 Then
                    lblMensaje.Text = "Actualizacion no realizada"
                    Return False
                End If
            End Using
            Drefrescar(tbIdMCodigo.Text)
        Catch ex As Exception
            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Function dmselecciona(ByVal pCodigo As String) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.QueryFirstOrDefault(Of dtoCodigosList)("EXEC sp_Codigos_edit @IdMCodigo, @IdCodigo",
                                               New With {.IdMCodigo = tbIdMCodigo.Text, .IdCodigo = pCodigo})
                If q IsNot Nothing Then
                    tbIdCodigo.Text = q.IdCodigo
                    tbDescCodigo.Text = q.DescCodigo

                    Dim sDescCodigo As String = "(" & q.DescCodigo & ")"
                    If q.Estado = "A" Or q.Estado = "N" Then
                        lblDEstado.ForeColor = Drawing.Color.Blue
                        lblDEstado.Text = sDescCodigo
                    Else
                        lblDEstado.ForeColor = Drawing.Color.Red
                        lblDEstado.Text = sDescCodigo
                        btnDEditar.Visible = False
                        btnDGuardar.Visible = False
                    End If
                End If
            End Using
            btnDEditar.Visible = True
            btnDListar.Visible = True
            btnDGuardar.Visible = False
            dNoDisponibles()
        Catch ex As Exception
            pnlMensaje.Visible = True
            lblMensaje.Text = "Problemas al seleccionar el codigo detalle. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Private Sub dLimpiarCampos()
        tbIdCodigo.Text = Nothing
        tbDescCodigo.Text = Nothing
        lblDEstado.Text = Nothing
    End Sub

    Sub dDisponibles()
        tbIdCodigo.Enabled = True
        tbDescCodigo.Enabled = True
        tbDescCodigo.ForeColor = Drawing.Color.Black
    End Sub

    Sub dNoDisponibles()
        tbIdCodigo.Enabled = False
        tbDescCodigo.Enabled = False
        tbIdCodigo.ForeColor = Drawing.Color.Black
        tbDescCodigo.ForeColor = Drawing.Color.Black
    End Sub

    Protected Sub rptCodigos_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptCodigos.ItemCommand
        If e.CommandName = "select" Then
            Dim pCodigo As String = e.CommandArgument.ToString()
            dmselecciona(pCodigo)
            dNoDisponibles()
            pnlL_Detalles.Visible = False
            pnlD_Detalles.Visible = True
        End If
    End Sub

    Private Sub btnDActivar_Click(sender As Object, e As EventArgs) Handles btnDActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Codigos_est @IdMCodigo, @IdCodigo, @Estado",
                       New With {.IdMCodigo = tbIdMCodigo.Text, .IdCodigo = tbIdCodigo.Text, .Estado = "A"})
        End Using
        Drefrescar(tbIdMCodigo.Text)
    End Sub

    Private Sub btnDInactivar_Click(sender As Object, e As EventArgs) Handles btnDInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Codigos_est @IdMCodigo, @IdCodigo, @Estado",
                       New With {.IdMCodigo = tbIdMCodigo.Text, .IdCodigo = tbIdCodigo.Text, .Estado = "I"})
        End Using
        Drefrescar(tbIdMCodigo.Text)
    End Sub

    Protected Sub btnDGuardar_Click(sender As Object, e As EventArgs) Handles btnDGuardar.Click
        dMantenimiento()
        Drefrescar(tbIdMCodigo.Text)
    End Sub

    Protected Sub btnDListar_Click(sender As Object, e As EventArgs) Handles btnDListar.Click
        Drefrescar(tbIdMCodigo.Text)
    End Sub

    Protected Sub btnDCrear_Click(sender As Object, e As EventArgs) Handles btnDCrear.Click
        dLimpiarCampos()
        dDisponibles()

        Using db = DbConnectionFactory.CrearConexion()
            Dim pRec As Integer = db.ExecuteScalar(Of Integer)(
                "EXEC spMax_Codigo @IdMCodigo",
                New With {.IdMCodigo = tbIdMCodigo.Text})
            tbIdCodigo.Text = pRec + 1
        End Using
        tbIdCodigo.Enabled = False

        lblDEstado.Text = "(Nuevo)"
        lblDEstado.ForeColor = Drawing.Color.Blue
        lblDEstado.Font.Bold = True
        pnlL_Detalles.Visible = False
        pnlD_Detalles.Visible = True
        btnDListar.Visible = True
        btnDEditar.Visible = False
        btnDGuardar.Visible = True
    End Sub

    Protected Sub btnDEditar_Click(sender As Object, e As EventArgs) Handles btnDEditar.Click
        pnlMensaje.Visible = False
        btnDEditar.Visible = False
        btnDGuardar.Visible = True
        dDisponibles()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
