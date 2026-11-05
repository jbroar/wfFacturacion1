Imports Dapper

Partial Public Class fc_MEstados
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_MEstados.aspx"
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
    ' MAESTRO - MEstados
    '=====================================================================

    Private Sub Mrefrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoMEstadosList)("EXEC sp_MEstados_list").ToList()
                rptMEstados.DataSource = lista
                rptMEstados.DataBind()
            End Using

            pnlL_Maestros.Visible = True
            pnlD_Maestros.Visible = False
            pnlL_Detalles.Visible = False
            pnlD_Detalles.Visible = False
            pnlMensaje.Visible = False
            lblMEstadoDesc.Text = Nothing
            mLimpiarCampos()
            btnMEditar.Visible = False
            btnMGuardar.Visible = False
            btnMListar.Visible = False
        Catch ex As Exception
            pnlMensaje.Visible = True
            lblMensaje.Text = "Lista de maestro de Estados no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Function mselecciona(ByVal pMEstado As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.QueryFirstOrDefault(Of dtoMEstadosEdit)("EXEC sp_MEstados_edit @IdMEstado",
                                               New With {.IdMEstado = pMEstado})
                If q IsNot Nothing Then
                    tbIdMEstado.Text = pMEstado
                    tbDescMEstado.Text = q.DescMEstado

                    Dim sDescEstado As String = "(" & q.DescEstado & ")"
                    If q.Estado = "A" Or q.Estado = "N" Then
                        lblMEstado.ForeColor = Drawing.Color.Blue
                        lblMEstado.Text = sDescEstado
                    Else
                        lblMEstado.ForeColor = Drawing.Color.Red
                        lblMEstado.Text = sDescEstado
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
            lblMensaje.Text = "Problemas al seleccionar el estado. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Function Mantenimiento() As Boolean
        Try
            If tbDescMEstado.Text = Nothing Then
                lblMensaje.Text = "Descripcion del Estado obligatorio ..."
                tbDescMEstado.Focus()
                Return False
            End If

            Using db = DbConnectionFactory.CrearConexion()
                Dim existe As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_MEstados_Exist @IdMEstado",
                    New With {.IdMEstado = tbIdMEstado.Text})

                Dim iRes As Integer
                If existe = 0 Then
                    iRes = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_MEstados_Insert @IdMEstado, @DescMEstado, @Estado",
                        New With {.IdMEstado = tbIdMEstado.Text, .DescMEstado = tbDescMEstado.Text, .Estado = "A"})
                Else
                    iRes = db.ExecuteScalar(Of Integer)(
                        "EXEC sp_MEstados_update @IdMEstado, @DescMEstado, @Estado",
                        New With {.IdMEstado = tbIdMEstado.Text, .DescMEstado = tbDescMEstado.Text, .Estado = "A"})
                End If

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
            db.Execute("EXEC sp_MEstados_est @IdMEstado, @Estado",
                       New With {.IdMEstado = tbIdMEstado.Text, .Estado = "A"})
        End Using
        Mrefrescar()
    End Sub

    Private Sub btnMInactivar_Click(sender As Object, e As EventArgs) Handles btnMInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_MEstados_est @IdMEstado, @Estado",
                       New With {.IdMEstado = tbIdMEstado.Text, .Estado = "I"})
        End Using
        Mrefrescar()
    End Sub

    Private Sub mLimpiarCampos()
        tbIdMEstado.Text = Nothing
        tbDescMEstado.Text = Nothing
        tbIdEstado.Text = Nothing
        tbDescEstado.Text = Nothing
        lblMEstado.Text = Nothing
    End Sub

    Sub Disponibles()
        tbIdMEstado.Enabled = False
        tbDescMEstado.Enabled = True
        tbDescMEstado.ForeColor = Drawing.Color.Black
    End Sub

    Sub NoDisponibles()
        tbIdMEstado.Enabled = False
        tbDescMEstado.Enabled = False
        tbIdMEstado.ForeColor = Drawing.Color.Black
        tbDescMEstado.ForeColor = Drawing.Color.Black
    End Sub

    Protected Sub rptMEstados_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptMEstados.ItemCommand
        Dim pMEstado As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
        tbIdMEstado.Text = pMEstado

        If e.CommandName = "editar" Then
            mselecciona(pMEstado)
            NoDisponibles()
            pnlL_Maestros.Visible = False
            pnlD_Maestros.Visible = True
        ElseIf e.CommandName = "activar" Then
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_MEstados_est @IdMEstado, @Estado",
                           New With {.IdMEstado = pMEstado, .Estado = "A"})
            End Using
            Mrefrescar()
        ElseIf e.CommandName = "inactivar" Then
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_MEstados_est @IdMEstado, @Estado",
                           New With {.IdMEstado = pMEstado, .Estado = "I"})
            End Using
            Mrefrescar()
        ElseIf e.CommandName = "lista" Then
            Using db = DbConnectionFactory.CrearConexion()
                Dim est = db.QueryFirstOrDefault(Of dtoMEstadosEdit)("EXEC sp_MEstados_edit @IdMEstado",
                                                 New With {.IdMEstado = pMEstado})
                If est IsNot Nothing Then lblMEstadoDesc.Text = est.DescMEstado
            End Using
            Drefrescar(pMEstado)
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
            Dim pRec As Integer = db.ExecuteScalar(Of Integer)("SELECT ISNULL(MAX(IdMEstado), 0) FROM MEstados")
            tbIdMEstado.Text = pRec + 1
        End Using

        tbDescMEstado.Focus()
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
    ' DETALLE - Estados
    '=====================================================================

    Private Sub Drefrescar(ByVal pMEstado As Integer)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim lista = db.Query(Of dtoEstadosList)("EXEC sp_Estados_list @IdMEstado",
                                     New With {.IdMEstado = pMEstado}).ToList()
                rptEstados.DataSource = lista
                rptEstados.DataBind()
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
            lblMensaje.Text = "Lista de Estados no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Function dMantenimiento() As Boolean
        Try
            If tbDescEstado.Text = Nothing Then
                lblMensaje.Text = "Descripcion del Estado obligatorio ..."
                tbDescEstado.Focus()
                Return False
            End If

            Using db = DbConnectionFactory.CrearConexion()
                Dim existe As Integer = db.ExecuteScalar(Of Integer)(
                    "EXEC sp_Estados_Exist @IdMEstado, @IdEstado",
                    New With {.IdMEstado = tbIdMEstado.Text, .IdEstado = tbIdEstado.Text})

                If existe = 0 Then
                    db.Execute("EXEC sp_Estados_Insert @IdMEstado, @IdEstado, @DescEstado, @Estado",
                               New With {.IdMEstado = tbIdMEstado.Text, .IdEstado = tbIdEstado.Text,
                                         .DescEstado = tbDescEstado.Text, .Estado = "A"})
                Else
                    db.Execute("EXEC sp_Estados_update @IdMEstado, @IdEstado, @DescEstado, @Estado",
                               New With {.IdMEstado = tbIdMEstado.Text, .IdEstado = tbIdEstado.Text,
                                         .DescEstado = tbDescEstado.Text, .Estado = "A"})
                End If
            End Using
            Drefrescar(tbIdMEstado.Text)
        Catch ex As Exception
            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Function dmselecciona(ByVal pEstado As String) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim q = db.QueryFirstOrDefault(Of dtoEstadosEdit)("EXEC sp_Estados_edit @IdMEstado, @IdEstado",
                                               New With {.IdMEstado = tbIdMEstado.Text, .IdEstado = pEstado})
                If q IsNot Nothing Then
                    tbIdEstado.Text = q.IdEstado
                    tbDescEstado.Text = q.DescEstado

                    Dim sDescEstado As String = "(" & q.DescEstado & ")"
                    If q.Estado = "A" Or q.Estado = "N" Then
                        lblDEstado.ForeColor = Drawing.Color.Blue
                        lblDEstado.Text = sDescEstado
                    Else
                        lblDEstado.ForeColor = Drawing.Color.Red
                        lblDEstado.Text = sDescEstado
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
            lblMensaje.Text = "Problemas al seleccionar el estado detalle. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Private Sub dLimpiarCampos()
        tbIdEstado.Text = Nothing
        tbDescEstado.Text = Nothing
        lblDEstado.Text = Nothing
    End Sub

    Sub dDisponibles()
        tbIdEstado.Enabled = True
        tbDescEstado.Enabled = True
        tbDescEstado.ForeColor = Drawing.Color.Black
    End Sub

    Sub dNoDisponibles()
        tbIdEstado.Enabled = False
        tbDescEstado.Enabled = False
        tbIdEstado.ForeColor = Drawing.Color.Black
        tbDescEstado.ForeColor = Drawing.Color.Black
    End Sub

    Protected Sub rptEstados_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptEstados.ItemCommand
        If e.CommandName = "select" Then
            Dim pEstado As String = e.CommandArgument.ToString()
            dmselecciona(pEstado)
            dNoDisponibles()
            pnlL_Detalles.Visible = False
            pnlD_Detalles.Visible = True
        End If
    End Sub

    Private Sub btnDActivar_Click(sender As Object, e As EventArgs) Handles btnDActivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Estados_est @IdMEstado, @IdEstado, @Estado",
                       New With {.IdMEstado = tbIdMEstado.Text, .IdEstado = tbIdEstado.Text, .Estado = "A"})
        End Using
        Drefrescar(tbIdMEstado.Text)
    End Sub

    Private Sub btnDInactivar_Click(sender As Object, e As EventArgs) Handles btnDInactivar.Click
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_Estados_est @IdMEstado, @IdEstado, @Estado",
                       New With {.IdMEstado = tbIdMEstado.Text, .IdEstado = tbIdEstado.Text, .Estado = "I"})
        End Using
        Drefrescar(tbIdMEstado.Text)
    End Sub

    Protected Sub btnDGuardar_Click(sender As Object, e As EventArgs) Handles btnDGuardar.Click
        dMantenimiento()
        Drefrescar(tbIdMEstado.Text)
    End Sub

    Protected Sub btnDListar_Click(sender As Object, e As EventArgs) Handles btnDListar.Click
        Drefrescar(tbIdMEstado.Text)
    End Sub

    Protected Sub btnDCrear_Click(sender As Object, e As EventArgs) Handles btnDCrear.Click
        dLimpiarCampos()
        dDisponibles()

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
