﻿Imports Dapper

Partial Public Class fc_AnularRecibos
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "AnularRecibos.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then refrescar()
        lblMensaje.Text = Nothing
    End Sub

    Private Sub refrescar()
        Try
            Dim pFecha As Date = Today.Date
            Using db = DbConnectionFactory.CrearConexion()
                Dim Pad = db.Query(Of dtoRecibosFecha)("EXEC sp_Recibos_Fecha @IdCompania, @Fecha, @IdUsuario",
                                   New With {.IdCompania = pCompania,
                                             .Fecha = pFecha,
                                             .IdUsuario = Class_Seccion.IdUsuario}).ToList()
                '                                   New With {.IdCompania = pCompania, .Fecha = pFecha, .IdUsuario = Class_Seccion.IdUsuario}).ToList()
                rpt_Recibos.DataSource = Pad
                rpt_Recibos.DataBind()
            End Using
            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            pnlMensaje.Visible = False
            btnListar.Enabled = True
        Catch ex As Exception
            lblMensaje.Text = "Lista de registos no puede ser presentada. (" & ex.Message & ")"
            Return
        End Try
    End Sub

    Protected Sub rpt_RecibosRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_Recibos.ItemCommand
        Dim commandArgs() As String = e.CommandArgument.ToString().Split(New Char() {","c})
        Dim pIdRecibo As Integer = CInt(commandArgs(0).ToString())
        Dim pFecRecibo As Date = CDate(commandArgs(1).ToString())
        If e.CommandName = "select" Then
            mSelecciona(pIdRecibo, pFecRecibo)
            NoDisponibles()
            divListado.Visible = False
            divFormulario.Visible = True
            btnListar.Enabled = True
            btnGuardar.Visible = True
        End If
    End Sub

    Function mSelecciona(ByVal pIdRecibo As Integer, ByVal pFecRecibo As Date) As Boolean
        Dim okey As Boolean = True
        Try
            btnListar.Enabled = True
            NoDisponibles()
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoRecibosEdit)("EXEC sp_Recibos_edit @IdCompania, @IdRecibo, @FecRecibo",
                                                 New With {.IdCompania = pCompania, .IdRecibo = pIdRecibo, .FecRecibo = pFecRecibo})
                Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                 New With {.IdCompania = pCompania, .IdFicha = dat.IdFicha})
                tbIdRecibo.Text = dat.IdRecibo
                tbFecRecibo.Text = ClsFunciones.ParseFecha(dat.FecRecibo).ToString("dd/MM/yyyy")
                tbIdFicha.Text = dat.IdFicha
                tbNombre.Text = fic.nombre
                tbImporte.Text = dat.Importe
                tbComentario.Text = dat.Comentario
                lblEstado.Text = dat.DescEstado

                If dat.Estado = "I" Then
                    lblEstado.ForeColor = Drawing.Color.Red
                ElseIf dat.Estado = "A" Then
                    lblEstado.ForeColor = Drawing.Color.Blue
                Else
                    btnListar.Enabled = True
                    btnGuardar.Visible = True
                End If

                Dim Pad = db.Query(Of dtoRecibosDetalleList)("EXEC sp_RecibosDetalle_list @IdCompania, @IdRecibo, @FecRecibo",
                                   New With {.IdCompania = pCompania, .IdRecibo = pIdRecibo, .FecRecibo = pFecRecibo}).ToList()
                rpt_RecibosDetalle.DataSource = Pad
                rpt_RecibosDetalle.DataBind()
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            okey = False
        End Try
        Return okey
    End Function

    Private Sub mLimpiarCampos()
        tbIdRecibo.Text = Nothing
        tbFecRecibo.Text = Nothing
        tbIdFicha.Text = Nothing
        tbNombre.Text = Nothing
        tbImporte.Text = Nothing
        tbComentario.Text = Nothing
    End Sub

    Sub NoDisponibles()
        tbIdRecibo.Enabled = False
        tbFecRecibo.Enabled = False
        tbIdFicha.Enabled = False
        tbNombre.Enabled = False
        tbImporte.Enabled = False
        tbComentario.Enabled = False

        tbIdRecibo.ForeColor = Drawing.Color.Red
        tbFecRecibo.ForeColor = Drawing.Color.Red
        tbIdFicha.ForeColor = Drawing.Color.Red
        tbNombre.ForeColor = Drawing.Color.Red
        tbImporte.ForeColor = Drawing.Color.Red
        tbComentario.ForeColor = Drawing.Color.Red

        tbComentario.Enabled = True
        tbComentario.ForeColor = Drawing.Color.Blue
    End Sub

    Protected Sub btnGuardar_Click1(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Try
            If Mantenimiento() = True Then
                Dim htmlRecibo As Byte() = Nothing
                Dim htmlBytes As Byte() = Nothing
                Impresion_Recibo(htmlBytes)

                Dim msg = Class_RecibosNotifica.Notificar(pCompania, tbIdFicha.Text, "Recibo", CInt(tbIdRecibo.Text), CDate(tbFecRecibo.Text), tbNombre.Text, CDec(tbImporte.Text), htmlRecibo)
                If msg <> "" Then
                    lblMensaje.Text = "Impreso. Avisos: " & msg
                    pnlMensaje.Visible = True
                End If

                refrescar()
            End If
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/btnImprimir. Error : " & ex.Message & " " & tbFecRecibo.Text
            tbComentario.Focus()
        End Try
    End Sub

    Function Mantenimiento() As Boolean
        Dim iRes As Integer = 0
        Try
            If Trim(tbComentario.Text) = "" Then
                lblMensaje.Text = "Debe registrar la razon de la anulacion..."
                tbComentario.Focus()
                Return False
            End If
            Using db = DbConnectionFactory.CrearConexion()
                iRes = db.ExecuteScalar(Of Integer)("EXEC sp_Anular_Recibos @Usuario, @Programa, @FechaUdt, @IdCompania, @IdRecibo, @FecRecibo, @IdFicha, @Comentario, @Estado",
                                                    New With {.Usuario = Class_Seccion.Usuario,
                                                              .Programa = pPrograma,
                                                              .FechaUdt = DateTime.Now,
                                                              .IdCompania = pCompania,
                                                              .IdRecibo = CInt(tbIdRecibo.Text),
                                                              .FecRecibo = CDate(tbFecRecibo.Text),
                                                              .IdFicha = tbIdFicha.Text,
                                                              .Comentario = tbComentario.Text,
                                                              .Estado = "I"})
            End Using
            If iRes <> 0 Then
                lblMensaje.Text = "Actualizacion no realizada"
                Return False
            End If
        Catch ex As Exception
            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    'Private Sub Impresion_Recibo(ByRef pHtmlBytes As Byte())

    '    Dim pComp As Integer = pCompania
    '    Dim recibo As Integer = CInt(tbRecibo.Text)
    '    Dim fecha As Date = CDate(tbFecha.Text)

    '    Try
    '        Using db = DbConnectionFactory.CrearConexion()
    '            Dim c = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_Edit @IdCompania",
    '                                           New With {.IdCompania = pComp})
    '            Dim fp = db.QueryFirstOrDefault(Of dtoRecibosEdit)("EXEC sp_Recibos_edit @IdCompania, @IdRecibo, @FecRecibo",
    '                                            New With {.IdCompania = pComp, .IdRecibo = recibo, .FecRecibo = fecha})
    '            Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
    '                                             New With {.IdCompania = pComp, .IdFicha = fp.IdFicha})
    '            Dim q = db.Query(Of dtoRecibosDetalleEdit)("EXEC sp_RecibosDetalle_list @IdCompania, @IdRecibo, @FecRecibo",
    '                             New With {.IdCompania = pComp, .IdRecibo = recibo, .FecRecibo = fecha}).ToList()

    '            ' Class_POSPrint.PrintRecibo(c, fp, fic, q, "RECIBOS ABONO COMBUSTIBLE", "Original")
    '            Class_POSPrint.PrintRecibo(c, fp, fic, q, "RECIBOS ABONO COMBUSTIBLE", "Copia")

    '            Dim html = Class_POSPrint.GenerarReciboHtmlDto(c, fp, fic, q, "RECIBOS ABONO COMBUSTIBLE")
    '            pHtmlBytes = Class_POSPrint.HtmlToBytes(html)

    '        End Using
    '    Catch ex As Exception
    '        lblMensaje.Text = pPrograma & "/Impresion_Recibo. Error: " & ex.Message
    '        pnlMensaje.Visible = True
    '    End Try
    'End Sub

    Private Sub Impresion_Recibo(ByRef pHtmlBytes As Byte())
        Dim Recibo As Integer = CInt(tbIdRecibo.Text)
        Dim Fecha As Date = CDate(tbFecRecibo.Text)
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim fp = db.QueryFirstOrDefault(Of dtoRecibosEdit)("EXEC sp_Recibos_edit @IdCompania, @IdRecibo, @FecRecibo",
                                                New With {.IdCompania = pCompania, .IdRecibo = Recibo, .FecRecibo = Fecha})
                Dim q = db.Query(Of dtoRecibosDetalleList)("EXEC sp_RecibosDetalle_list @IdCompania, @IdRecibo, @FecRecibo",
                                 New With {.IdCompania = pCompania, .IdRecibo = Recibo, .FecRecibo = Fecha}).ToList()
                Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                                                 New With {.IdCompania = pCompania, .IdFicha = fp.IdFicha})
                Dim c = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_Edit @IdCompania",
                                               New With {.IdCompania = pCompania})

                Dim letrero As String = ""
                If fp.TipPago = 1 Then
                    letrero = "ANULAR RECIBOS COMBUSTIBLES"
                ElseIf fp.TipPago = 2 Then
                    letrero = "ANULAR RECIBOS PARTES"
                ElseIf fp.TipPago = 4 Then
                    letrero = "ANULAR RECIBOS RODAJES"
                ElseIf fp.TipPago = 8 Then
                    letrero = "ANULAR RECIBOS LAVADOS"
                Else
                    letrero = "ANULAR RECIBOS"
                End If
                ' La impresion ESC/POS directa (Class_POSPrint.PrintReciboFromList) no funciona desde Azure: el servidor no
                ' tiene acceso a la impresora del usuario. En su lugar se abre el mismo ticket, ya generado como HTML,
                ' en una pestana nueva del navegador para que se imprima desde ahi.
                Dim html = Class_POSPrint.GenerarReciboHtmlFromListDto(c, fp, fic, q, letrero, letra:="Original")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

                html = Class_POSPrint.GenerarReciboHtmlFromListDto(c, fp, fic, q, letrero, letra:="Copia")
                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
                Class_POSPrint.AbrirParaImprimir(Me, html)

            End Using
        Catch ex As Exception
            lblMensaje.Text = pPrograma & "/Impresion_Recibo. Error: " & ex.Message
            pnlMensaje.Visible = True
        End Try
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub
End Class

'Imports Dapper

'Partial Public Class fc_AnularRecibos
'    Inherits System.Web.UI.Page

'    Dim pPrograma As String = "AnularRecibos.aspx"
'    Dim pCompania As Integer

'    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
'        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
'            pCompania = Class_Seccion.Compania
'        Else
'            Response.Redirect("~/Main.aspx")
'        End If
'        If Not Page.IsPostBack Then refrescar()
'        lblMensaje.Text = Nothing
'    End Sub

'    Private Sub refrescar()
'        Try
'            Dim pFecha As Date = Today.Date
'            Using db = DbConnectionFactory.CrearConexion()
'                Dim Pad = db.Query(Of dtoRecibosFecha)("EXEC sp_Recibos_Fecha @IdCompania, @Fecha, @IdUsuario",
'                                   New With {.IdCompania = pCompania,
'                                             .Fecha = pFecha,
'                                             .IdUsuario = Class_Seccion.IdUsuario}).ToList()
'                '                                   New With {.IdCompania = pCompania, .Fecha = pFecha, .IdUsuario = Class_Seccion.IdUsuario}).ToList()
'                rpt_Recibos.DataSource = Pad
'                rpt_Recibos.DataBind()
'            End Using
'            mLimpiarCampos()
'            divListado.Visible = True
'            divFormulario.Visible = False
'            pnlMensaje.Visible = False
'            btnListar.Enabled = True
'        Catch ex As Exception
'            lblMensaje.Text = "Lista de registos no puede ser presentada. (" & ex.Message & ")"
'            Return
'        End Try
'    End Sub

'    Protected Sub rpt_RecibosRegistrados_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_Recibos.ItemCommand
'        Dim commandArgs() As String = e.CommandArgument.ToString().Split(New Char() {","c})
'        Dim pIdRecibo As Integer = CInt(commandArgs(0).ToString())
'        Dim pFecRecibo As Date = CDate(commandArgs(1).ToString())
'        If e.CommandName = "select" Then
'            mSelecciona(pIdRecibo, pFecRecibo)
'            NoDisponibles()
'            divListado.Visible = False
'            divFormulario.Visible = True
'            btnListar.Enabled = True
'            btnGuardar.Visible = True
'        End If
'    End Sub

'    Function mSelecciona(ByVal pIdRecibo As Integer, ByVal pFecRecibo As Date) As Boolean
'        Dim okey As Boolean = True
'        Try
'            btnListar.Enabled = True
'            NoDisponibles()
'            Using db = DbConnectionFactory.CrearConexion()
'                Dim dat = db.QueryFirstOrDefault(Of dtoRecibosEdit)("EXEC sp_Recibos_edit @IdCompania, @IdRecibo, @FecRecibo",
'                                                 New With {.IdCompania = pCompania, .IdRecibo = pIdRecibo, .FecRecibo = pFecRecibo})
'                Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
'                                                 New With {.IdCompania = pCompania, .IdFicha = dat.IdFicha})
'                tbIdRecibo.Text = dat.IdRecibo
'                tbFecRecibo.Text = ClsFunciones.ParseFecha(dat.FecRecibo).ToString("dd/MM/yyyy")
'                tbIdFicha.Text = dat.IdFicha
'                tbNombre.Text = fic.nombre
'                tbImporte.Text = dat.Importe
'                tbComentario.Text = dat.Comentario
'                lblEstado.Text = dat.DescEstado

'                If dat.Estado = "I" Then
'                    lblEstado.ForeColor = Drawing.Color.Red
'                ElseIf dat.Estado = "A" Then
'                    lblEstado.ForeColor = Drawing.Color.Blue
'                Else
'                    btnListar.Enabled = True
'                    btnGuardar.Visible = True
'                End If

'                Dim Pad = db.Query(Of dtoRecibosDetalleList)("EXEC sp_RecibosDetalle_list @IdCompania, @IdRecibo, @FecRecibo",
'                                   New With {.IdCompania = pCompania, .IdRecibo = pIdRecibo, .FecRecibo = pFecRecibo}).ToList()
'                rpt_RecibosDetalle.DataSource = Pad
'                rpt_RecibosDetalle.DataBind()
'            End Using
'        Catch ex As Exception
'            lblMensaje.Text = ex.Message
'            okey = False
'        End Try
'        Return okey
'    End Function

'    Private Sub mLimpiarCampos()
'        tbIdRecibo.Text = Nothing
'        tbFecRecibo.Text = Nothing
'        tbIdFicha.Text = Nothing
'        tbNombre.Text = Nothing
'        tbImporte.Text = Nothing
'        tbComentario.Text = Nothing
'    End Sub

'    Sub NoDisponibles()
'        tbIdRecibo.Enabled = False
'        tbFecRecibo.Enabled = False
'        tbIdFicha.Enabled = False
'        tbNombre.Enabled = False
'        tbImporte.Enabled = False
'        tbComentario.Enabled = False

'        tbIdRecibo.ForeColor = Drawing.Color.Red
'        tbFecRecibo.ForeColor = Drawing.Color.Red
'        tbIdFicha.ForeColor = Drawing.Color.Red
'        tbNombre.ForeColor = Drawing.Color.Red
'        tbImporte.ForeColor = Drawing.Color.Red
'        tbComentario.ForeColor = Drawing.Color.Red

'        tbComentario.Enabled = True
'        tbComentario.ForeColor = Drawing.Color.Blue
'    End Sub

'    Protected Sub btnGuardar_Click1(sender As Object, e As EventArgs) Handles btnGuardar.Click
'        Try
'            If Mantenimiento() = True Then
'                Dim htmlRecibo As Byte() = Nothing
'                Dim htmlBytes As Byte() = Nothing
'                Impresion_Recibo(htmlBytes)

'                Dim msg = Class_RecibosNotifica.Notificar(pCompania, tbIdFicha.Text, "Recibo", CInt(tbIdRecibo.Text), CDate(tbFecRecibo.Text), tbNombre.Text, CDec(tbImporte.Text), htmlRecibo)
'                If msg <> "" Then
'                    lblMensaje.Text = "Impreso. Avisos: " & msg
'                    pnlMensaje.Visible = True
'                End If

'                refrescar()
'            End If
'        Catch ex As Exception
'            lblMensaje.Text = pPrograma & "/btnImprimir. Error : " & ex.Message & " " & tbFecRecibo.Text
'            tbComentario.Focus()
'        End Try
'    End Sub

'    Function Mantenimiento() As Boolean
'        Dim iRes As Integer = 0
'        Try
'            If Trim(tbComentario.Text) = "" Then
'                lblMensaje.Text = "Debe registrar la razon de la anulacion..."
'                tbComentario.Focus()
'                Return False
'            End If
'            Using db = DbConnectionFactory.CrearConexion()
'                iRes = db.ExecuteScalar(Of Integer)("EXEC sp_Anular_Recibos @Usuario, @Programa, @FechaUdt, @IdCompania, @IdRecibo, @FecRecibo, @IdFicha, @Comentario, @Estado",
'                                                    New With {.Usuario = Class_Seccion.Usuario,
'                                                              .Programa = pPrograma,
'                                                              .FechaUdt = DateTime.Now,
'                                                              .IdCompania = pCompania,
'                                                              .IdRecibo = CInt(tbIdRecibo.Text),
'                                                              .FecRecibo = CDate(tbFecRecibo.Text),
'                                                              .IdFicha = tbIdFicha.Text,
'                                                              .Comentario = tbComentario.Text,
'                                                              .Estado = "I"})
'            End Using
'            If iRes <> 0 Then
'                lblMensaje.Text = "Actualizacion no realizada"
'                Return False
'            End If
'        Catch ex As Exception
'            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
'            Return False
'        End Try
'        Return True
'    End Function

'    'Private Sub Impresion_Recibo(ByRef pHtmlBytes As Byte())

'    '    Dim pComp As Integer = pCompania
'    '    Dim recibo As Integer = CInt(tbRecibo.Text)
'    '    Dim fecha As Date = CDate(tbFecha.Text)

'    '    Try
'    '        Using db = DbConnectionFactory.CrearConexion()
'    '            Dim c = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_Edit @IdCompania",
'    '                                           New With {.IdCompania = pComp})
'    '            Dim fp = db.QueryFirstOrDefault(Of dtoRecibosEdit)("EXEC sp_Recibos_edit @IdCompania, @IdRecibo, @FecRecibo",
'    '                                            New With {.IdCompania = pComp, .IdRecibo = recibo, .FecRecibo = fecha})
'    '            Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
'    '                                             New With {.IdCompania = pComp, .IdFicha = fp.IdFicha})
'    '            Dim q = db.Query(Of dtoRecibosDetalleEdit)("EXEC sp_RecibosDetalle_list @IdCompania, @IdRecibo, @FecRecibo",
'    '                             New With {.IdCompania = pComp, .IdRecibo = recibo, .FecRecibo = fecha}).ToList()

'    '            ' Class_POSPrint.PrintRecibo(c, fp, fic, q, "RECIBOS ABONO COMBUSTIBLE", "Original")
'    '            Class_POSPrint.PrintRecibo(c, fp, fic, q, "RECIBOS ABONO COMBUSTIBLE", "Copia")

'    '            Dim html = Class_POSPrint.GenerarReciboHtmlDto(c, fp, fic, q, "RECIBOS ABONO COMBUSTIBLE")
'    '            pHtmlBytes = Class_POSPrint.HtmlToBytes(html)

'    '        End Using
'    '    Catch ex As Exception
'    '        lblMensaje.Text = pPrograma & "/Impresion_Recibo. Error: " & ex.Message
'    '        pnlMensaje.Visible = True
'    '    End Try
'    'End Sub

'    Private Sub Impresion_Recibo(ByRef pHtmlBytes As Byte())
'        Dim Recibo As Integer = CInt(tbIdRecibo.Text)
'        Dim Fecha As Date = CDate(tbFecRecibo.Text)
'        Try
'            Using db = DbConnectionFactory.CrearConexion()
'                Dim fp = db.QueryFirstOrDefault(Of dtoRecibosEdit)("EXEC sp_Recibos_edit @IdCompania, @IdRecibo, @FecRecibo",
'                                                New With {.IdCompania = pCompania, .IdRecibo = Recibo, .FecRecibo = Fecha})
'                Dim q = db.Query(Of dtoRecibosDetalleList)("EXEC sp_RecibosDetalle_list @IdCompania, @IdRecibo, @FecRecibo",
'                                 New With {.IdCompania = pCompania, .IdRecibo = Recibo, .FecRecibo = Fecha}).ToList()
'                Dim fic = db.QueryFirstOrDefault(Of dtoFichasSocioEdit)("EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
'                                                 New With {.IdCompania = pCompania, .IdFicha = fp.IdFicha})
'                Dim c = db.QueryFirstOrDefault(Of dtoCompaniasEdit)("EXEC sp_Companias_Edit @IdCompania",
'                                               New With {.IdCompania = pCompania})

'                Dim letrero As String = ""
'                If fp.TipPago = 1 Then
'                    letrero = "ANULAR RECIBOS COMBUSTIBLES"
'                ElseIf fp.TipPago = 2 Then
'                    letrero = "ANULAR RECIBOS PARTES"
'                ElseIf fp.TipPago = 4 Then
'                    letrero = "ANULAR RECIBOS RODAJES"
'                ElseIf fp.TipPago = 8 Then
'                    letrero = "ANULAR RECIBOS LAVADOS"
'                Else
'                    letrero = "ANULAR RECIBOS"
'                End If
'                ' La impresion ESC/POS directa (Class_POSPrint.PrintReciboFromList) no funciona desde Azure: el servidor no tiene
'                ' acceso a la impresora del usuario. En su lugar se abre el mismo ticket, ya generado como HTML, en una pestana
'                ' nueva del navegador para que se imprima desde ahi.
'                Dim html = Class_POSPrint.GenerarReciboHtmlFromListDto(c, fp, fic, q, letrero, letra:="Original")
'                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
'                Class_POSPrint.AbrirParaImprimir(Me, html)

'                html = Class_POSPrint.GenerarReciboHtmlFromListDto(c, fp, fic, q, letrero, letra:="Copia")
'                pHtmlBytes = Class_POSPrint.HtmlToBytes(html)
'                Class_POSPrint.AbrirParaImprimir(Me, html)

'            End Using
'        Catch ex As Exception
'            lblMensaje.Text = pPrograma & "/Impresion_Recibo. Error: " & ex.Message
'            pnlMensaje.Visible = True
'        End Try
'    End Sub

'    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
'        refrescar()
'    End Sub

'    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
'        pnlMensaje.Visible = lblMensaje.Text <> Nothing
'    End Sub
'End Class
