Imports Dapper

Partial Public Class fc_Compras_Partes
    Inherits System.Web.UI.Page

    Dim pPrograma As String = "fc_Compras_Partes.aspx"
    Dim pCompania As Integer

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If

        If Not Page.IsPostBack Then
            CargarPartes()
            refrescar()
        End If

        If divFormulario.Visible Then
            CargarSuplidorInfo(uc_Suplidores.SelectedValue)
        End If

        lblMensaje.Text = Nothing
    End Sub

    ' No existe un sp_Partes_list/edit verificado para este flujo, asi que se consulta la tabla
    ' Partes directamente.
    Private Sub CargarPartes()
        Using db = DbConnectionFactory.CrearConexion()
            Dim partes = db.Query(Of PartesDrop)(
                "SELECT IdParte, Descripcion, PrecioCompra FROM Partes WHERE IdCompania = @IdCompania AND Estado = 'A' ORDER BY Descripcion",
                New With {.IdCompania = pCompania}).ToList()
            drp_Partes.Items.Clear()
            drp_Partes.Items.Add(New System.Web.UI.WebControls.ListItem("PARTES", ""))
            For Each p In partes
                drp_Partes.Items.Add(New System.Web.UI.WebControls.ListItem(CStr(p.Descripcion), CStr(p.IdParte)))
            Next
        End Using
    End Sub

    ' Trae direccion/telefono/RNC actuales del suplidor seleccionado, para mostrarlos en pantalla
    ' mientras se arma la compra (el snapshot que realmente se guarda en ComprasCab se toma en
    ' Mantenimiento() al momento de guardar).
    Private Sub CargarSuplidorInfo(ByVal pIdSuplidor As String)
        If pIdSuplidor <> "" AndAlso pIdSuplidor <> "0" Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim sup = db.QueryFirstOrDefault(Of dtoSuplidoresEdit)("EXEC sp_Suplidores_edit @Id",
                                                     New With {.Id = CInt(pIdSuplidor)})
                    If sup IsNot Nothing Then
                        lblSuplidorInfo.Text = "Direccion: " & sup.direccion &
                            "<br />Telefono: " & sup.Telefono & "&nbsp;&nbsp;&nbsp;&nbsp;RNC: " & sup.RNC
                    Else
                        lblSuplidorInfo.Text = ""
                    End If
                End Using
            Catch ex As Exception
                lblMensaje.Text = ex.Message
            End Try
        Else
            lblSuplidorInfo.Text = ""
        End If
    End Sub

    Private Class PartesDrop
        Public Property IdParte As String
        Public Property Descripcion As String
        Public Property PrecioCompra As Decimal
    End Class

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                ' sp_ComprasCab_list pide solo @IdCompania y ya devuelve Suplidor/SuplidorTel como texto
                ' (ComprasCab no tiene FK a Suplidores, guarda un snapshot al momento de la compra).
                Dim cab = db.Query(Of dtoComprasCabList)("EXEC sp_ComprasCab_list @IdCompania",
                                   New With {.IdCompania = pCompania}).ToList()

                rpt_ComprasCab.DataSource = cab
                rpt_ComprasCab.DataBind()
            End Using

            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            pnlMensaje.Visible = False
            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnAdd.Visible = False
            btnGuardar.Visible = False
            btnActivar.Visible = False
            btnInactivar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "Lista de registos no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Protected Sub rpt_ComprasCab_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_ComprasCab.ItemCommand
        Dim pId As Integer = CInt(e.CommandArgument)

        If e.CommandName = "selectf" Then
            mSelecciona(pId)
            divListado.Visible = False
            divFormulario.Visible = True
            btnCrear.Enabled = True
            btnListar.Enabled = True
        End If

        If e.CommandName = "activar" Then
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_ComprasCab_est @IdCompania, @Id, @Estado",
                           New With {.IdCompania = pCompania, .Id = pId, .Estado = "A"})
            End Using
            refrescar()
        End If

        If e.CommandName = "inactivar" Then
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_ComprasCab_est @IdCompania, @Id, @Estado",
                           New With {.IdCompania = pCompania, .Id = pId, .Estado = "I"})
            End Using
            refrescar()
        End If
    End Sub

    Function mSelecciona(ByVal pId As Integer) As Boolean
        Try
            btnListar.Enabled = True
            Disponibles()

            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoComprasCabEdit)("EXEC sp_ComprasCab_edit @IdCompania, @Id",
                                                 New With {.IdCompania = pCompania, .Id = pId})

                If dat IsNot Nothing Then
                    tbId.Text = dat.Id.ToString()
                    tbNumCompra.Text = dat.NumCompra.ToString()
                    tbFecCompra.Text = ClsFunciones.ParseFecha(dat.FecCompra).ToString("yyyy-MM-dd")
                    tbImporte.Text = CDbl(dat.Importe).ToString("n")
                    ' divFormulario esta invisible en este punto del postback (se hace visible
                    ' despues, en rpt_ComprasCab_ItemCommand), y ASP.NET no dispara el Load de
                    ' los controles hijos de un contenedor invisible, asi que uc_Suplidores aun
                    ' no cargo su lista. Se fuerza la carga aqui antes de fijar el valor.
                    uc_Suplidores.CargarLista()
                    ' ComprasCab no tiene FK a Suplidores (guarda nombre/direccion/telefono como texto,
                    ' snapshot al momento de la compra), asi que se ubica el suplidor en el dropdown
                    ' por nombre; el label se llena con el snapshot guardado, no con datos actuales.
                    uc_Suplidores.SelectByText(dat.Suplidor)
                    lblSuplidorInfo.Text = "Direccion: " & dat.SuplidorDir &
                        "<br />Telefono: " & dat.SuplidorTel
                    lblEstado.Font.Size = 10
                    lblEstado.Text = dat.DescEstado

                    If dat.Estado = "I" Then
                        lblEstado.ForeColor = Drawing.Color.Red
                        btnActivar.Visible = True
                        btnInactivar.Visible = False
                        btnGuardar.Visible = False
                        btnAdd.Visible = False
                        NoDisponibles()
                    ElseIf dat.Estado = "A" Then
                        lblEstado.ForeColor = Drawing.Color.Blue
                        btnActivar.Visible = False
                        btnInactivar.Visible = True
                        btnGuardar.Visible = True
                        btnAdd.Visible = True
                    End If
                End If

                ' sp_ComprasDet_list pide @IdCompra pero no trae la descripcion de la parte,
                ' asi que se completa aqui mismo.
                Dim datd = db.Query(Of dtoComprasDetPartesList)("EXEC sp_ComprasDet_list @IdCompra",
                             New With {.IdCompra = pId}).Where(Function(x) x.Estado = "A").ToList()
                Dim partes = db.Query(Of PartesDrop)(
                    "SELECT IdParte, Descripcion, PrecioCompra FROM Partes WHERE IdCompania = @IdCompania",
                    New With {.IdCompania = pCompania}).ToList()

                ListaDetalle = New List(Of CompraDetalle)
                ListaDetalleOriginal = New List(Of CompraDetalle)
                For Each r In datd
                    Dim pDesc = partes.FirstOrDefault(Function(p) p.IdParte = r.IdParte)
                    Dim item As New CompraDetalle
                    item.Id = r.Id
                    item.IdParte = CStr(r.IdParte)
                    item.Descripcion = If(pDesc IsNot Nothing, pDesc.Descripcion, "")
                    item.Cantidad = CDec(r.Cantidad)
                    item.Precio = CDec(r.Precio)
                    item.Importe = CDec(r.Importe)
                    ListaDetalle.Add(item)

                    Dim itemOrig As New CompraDetalle
                    itemOrig.Id = item.Id
                    itemOrig.IdParte = item.IdParte
                    itemOrig.Cantidad = item.Cantidad
                    itemOrig.Precio = item.Precio
                    itemOrig.Importe = item.Importe
                    ListaDetalleOriginal.Add(itemOrig)
                Next
                CargarDetalle()
            End Using
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rpt_ComprasDet_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rpt_ComprasDet.ItemCommand
        Dim pParte As String = CStr(e.CommandArgument)

        If e.CommandName = "select" Then
            Dim item = ListaDetalle.FirstOrDefault(Function(x) x.IdParte = pParte)
            If item IsNot Nothing Then
                drp_Partes.SelectedValue = item.IdParte
                tbCantidad.Text = item.Cantidad.ToString()
                tbPrecio.Text = item.Precio.ToString()
                tbMonto.Text = item.Importe.ToString()
            End If
        End If

        If e.CommandName = "delete" Then
            Dim item = ListaDetalle.FirstOrDefault(Function(x) x.IdParte = pParte)
            If item IsNot Nothing Then
                ListaDetalle.Remove(item)
            End If
            CargarDetalle()
        End If
    End Sub

    Private Sub mLimpiarCampos()
        tbId.Text = Nothing
        tbNumCompra.Text = Nothing
        tbFecCompra.Text = Nothing
        lblSuplidorInfo.Text = Nothing
        tbPrecio.Text = "0"
        tbMonto.Text = "0"
        tbCantidad.Text = "0"
        uc_Suplidores.CargarLista()
        uc_Suplidores.SelectedValue = "0"
    End Sub

    Sub Disponibles()
        tbFecCompra.Enabled = True : tbFecCompra.ForeColor = Drawing.Color.Blue
        uc_Suplidores.Enabled = True
    End Sub

    Sub NoDisponibles()
        tbFecCompra.Enabled = False : tbFecCompra.ForeColor = Drawing.Color.Red
        uc_Suplidores.Enabled = False
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Mantenimiento()
    End Sub

    ' Guarda la cabecera (ComprasCab, via sp_ComprasCab_mant) y el detalle (ComprasDet).
    '
    ' sp_ComprasCab_mant no devuelve el Id nuevo cuando inserta, asi que si es una compra nueva
    ' se busca el Id recien creado por (IdCompania, NumCompra), que es unico porque el numero
    ' sale de Class_Consultas.Secuencia.
    '
    ' sp_ComprasDet_insert NO actualiza Partes.CantExistente y sp_ComprasDet_est (inactivar) NO la
    ' revierte, asi que ese ajuste de existencia se hace aqui: se revierten las lineas originales (si se esta
    ' editando una compra ya guardada) y se vuelve a sumar con las lineas actuales, para que editar
    ' una compra no duplique ni pierda existencia.
    Function Mantenimiento() As Boolean
        Try
            If ListaDetalle Is Nothing OrElse ListaDetalle.Count = 0 Then
                lblMensaje.Text = "Debe agregar al menos un articulo"
                pnlMensaje.Visible = True
                Return False
            End If

            If uc_Suplidores.SelectedValue = 0 Then
                lblMensaje.Text = "Debe seleccionar un suplidor"
                pnlMensaje.Visible = True
                Return False
            End If

            Dim pId As Integer = If(tbId.Text Is Nothing OrElse tbId.Text.Trim() = "", 0, CInt(tbId.Text))
            Dim pNumCompra As Integer = CInt(tbNumCompra.Text)
            Dim pFecCompra As Date = CDate(tbFecCompra.Text)
            Dim pIdSuplidor As Integer = CInt(uc_Suplidores.SelectedValue)
            Dim pImporte As Decimal = ListaDetalle.Sum(Function(x) x.Importe)

            Using db = DbConnectionFactory.CrearConexion()
            Using tran = db.BeginTransaction()
                ' Numero definitivo: se genera aqui, en la misma transaccion, para no saltar la secuencia
                If pId = 0 Then
                    pNumCompra = Class_Consultas.Secuencia(db, tran, pCompania, "COMPRA", pFecCompra, Class_Seccion.Usuario)
                    tbNumCompra.Text = pNumCompra.ToString()
                End If

                ' ComprasCab no tiene FK a Suplidores: guarda nombre/direccion/telefono como texto
                ' (snapshot al momento de la compra), tal como lo espera sp_ComprasCab_mant.
                Dim sup = db.QueryFirstOrDefault(Of dtoSuplidoresEdit)("EXEC sp_Suplidores_edit @Id",
                                                 New With {.Id = pIdSuplidor}, tran)

                db.Execute("EXEC sp_ComprasCab_mant @Id, @NumCompra, @FecCompra, @IdCompania, @Suplidor, @SuplidorDir, @SuplidorTel, @Importe, @Estado",
                           New With {.Id = pId,
                                     .NumCompra = pNumCompra,
                                     .FecCompra = pFecCompra,
                                     .IdCompania = pCompania,
                                     .Suplidor = uc_Suplidores.SelectedText,
                                     .SuplidorDir = If(sup IsNot Nothing, sup.direccion, ""),
                                     .SuplidorTel = If(sup IsNot Nothing, sup.Telefono, ""),
                                     .Importe = pImporte,
                                     .Estado = "A"}, tran)

                Dim newId As Integer = pId
                If newId = 0 Then
                    newId = db.ExecuteScalar(Of Integer)(
                        "SELECT ISNULL(MAX(Id), 0) FROM ComprasCab WHERE IdCompania = @IdCompania AND NumCompra = @NumCompra",
                        New With {.IdCompania = pCompania, .NumCompra = pNumCompra}, tran)
                End If

                For Each old In ListaDetalleOriginal
                    db.Execute("EXEC sp_ComprasDet_est @IdCompania, @Id, @Estado",
                               New With {.IdCompania = pCompania, .Id = old.Id, .Estado = "I"}, tran)
                    db.Execute(
                        "UPDATE Partes SET CantExistente = ISNULL(CantExistente, 0) - @Cantidad WHERE IdCompania = @IdCompania AND IdParte = @IdParte",
                        New With {.Cantidad = old.Cantidad, .IdCompania = pCompania, .IdParte = old.IdParte}, tran)
                Next

                For Each item In ListaDetalle
                    db.Execute(
                        "EXEC sp_ComprasDet_insert @Id, @IdCompra, @IdParte, @Cantidad, @PrecioUnit, @Importe, @Estado",
                        New With {.Id = 0, .IdCompra = newId, .IdParte = item.IdParte, .Cantidad = item.Cantidad,
                                  .PrecioUnit = item.Precio, .Importe = item.Importe, .Estado = "A"}, tran)
                    db.Execute(
                        "UPDATE Partes SET CantExistente = ISNULL(CantExistente, 0) + @Cantidad WHERE IdCompania = @IdCompania AND IdParte = @IdParte",
                        New With {.Cantidad = item.Cantidad, .IdCompania = pCompania, .IdParte = item.IdParte}, tran)
                Next

                tran.Commit()
                tbId.Text = newId.ToString()
            End Using
            End Using

            lblMensaje.Text = "Compra guardada correctamente"
            pnlMensaje.Visible = True

            refrescar()
            crearRegistro()
            tbNumCompra.Focus()
        Catch ex As Exception
            lblMensaje.Text = "Error al insertar registro. (" & ex.Message & ")"
            Return False
        End Try
        Return True
    End Function

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        crearRegistro()
    End Sub

    Sub crearRegistro()
        Disponibles()
        Dim Modulo As String = "COMPRA"
        tbFecCompra.Text = Format(Today.Date, "yyyy-MM-dd")
        Dim fecha As Date = CDate(tbFecCompra.Text)

        tbId.Text = ""
        ' Solo muestra el proximo numero; el definitivo se asigna al guardar (dentro de la transaccion)
        tbNumCompra.Text = Class_Consultas.SecuenciaPeek(pCompania, Modulo, fecha).ToString()

        ListaDetalle = New List(Of CompraDetalle)
        ListaDetalleOriginal = New List(Of CompraDetalle)
        CargarDetalle()
        divListado.Visible = False
        divFormulario.Visible = True

        lblSuplidorInfo.Text = ""
        uc_Suplidores.CargarLista()
        uc_Suplidores.SelectedValue = "0"

        lblEstado.Text = "(NUEVO)"
        lblEstado.ForeColor = Drawing.Color.Blue
        lblEstado.Font.Bold = True

        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnGuardar.Visible = True
        btnAdd.Visible = True
        btnActivar.Visible = False
        btnInactivar.Visible = False
    End Sub

    Private Sub btnAdd_Click(sender As Object, e As EventArgs) Handles btnAdd.Click
        Try
            If drp_Partes.SelectedValue = "" Then
                lblMensaje.Text = "Seleccione un articulo"
                pnlMensaje.Visible = True
                Return
            End If

            Dim item As New CompraDetalle
            item.IdParte = drp_Partes.SelectedValue
            item.Descripcion = drp_Partes.SelectedItem.Text
            item.Cantidad = CDec(tbCantidad.Text)
            item.Precio = CDec(tbPrecio.Text)
            item.Importe = item.Cantidad * item.Precio

            Dim existe = ListaDetalle.FirstOrDefault(Function(x) x.IdParte = item.IdParte)
            If existe Is Nothing Then
                ListaDetalle.Add(item)
            Else
                existe.Cantidad += item.Cantidad
                existe.Importe = existe.Cantidad * existe.Precio
            End If

            CargarDetalle()
            tbExistencia.Text = "0"
            tbCantidad.Text = "0"
            tbPrecio.Text = "0"
            tbMonto.Text = "0"
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub tbCantidad_TextChanged(sender As Object, e As EventArgs) Handles tbCantidad.TextChanged
        Dim cantidad As Decimal = CDec(If(tbCantidad.Text = Nothing, "0", tbCantidad.Text))
        Dim precio As Decimal = CDec(If(tbPrecio.Text = Nothing, "0", tbPrecio.Text))
        tbMonto.Text = (cantidad * precio).ToString("N2")
    End Sub

    Private Sub drp_Partes_SelectedIndexChanged(sender As Object, e As EventArgs) Handles drp_Partes.SelectedIndexChanged
        If drp_Partes.SelectedValue <> "" Then
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim parte = db.QueryFirstOrDefault(Of dtoPartesEdit)("EXEC sp_Partes_edit @IdCompania, @IdParte",
                                                       New With {.IdCompania = pCompania, .IdParte = drp_Partes.SelectedValue})
                    If parte IsNot Nothing Then
                        tbPrecio.Text = parte.PrecioVenta
                        tbExistencia.Text = parte.CantExistente
                    End If
                End Using
            Catch ex As Exception
                lblMensaje.Text = ex.Message
            End Try
        End If
        tbCantidad.Focus()
    End Sub

    <Serializable()>
    Public Class CompraDetalle
        Public Property Id As Integer ' 0 = linea nueva; > 0 = ya existe en ComprasDet
        Public Property IdParte As String
        Public Property Descripcion As String
        Public Property Cantidad As Decimal
        Public Property Precio As Decimal
        Public Property Importe As Decimal
    End Class

    Private Property ListaDetalle As List(Of CompraDetalle)
        Get
            If ViewState("ListaDetalle") Is Nothing Then
                ViewState("ListaDetalle") = New List(Of CompraDetalle)
            End If
            Return CType(ViewState("ListaDetalle"), List(Of CompraDetalle))
        End Get
        Set(value As List(Of CompraDetalle))
            ViewState("ListaDetalle") = value
        End Set
    End Property

    ' Copia de las lineas tal como estaban guardadas al abrir una compra existente para editarla;
    ' se usa en Mantenimiento() para borrarlas y revertir su efecto en Partes.CantExistente.
    Private Property ListaDetalleOriginal As List(Of CompraDetalle)
        Get
            If ViewState("ListaDetalleOriginal") Is Nothing Then
                ViewState("ListaDetalleOriginal") = New List(Of CompraDetalle)
            End If
            Return CType(ViewState("ListaDetalleOriginal"), List(Of CompraDetalle))
        End Get
        Set(value As List(Of CompraDetalle))
            ViewState("ListaDetalleOriginal") = value
        End Set
    End Property

    Private Sub CargarDetalle()
        rpt_ComprasDet.DataSource = ListaDetalle
        rpt_ComprasDet.DataBind()
        CalcularTotal()
    End Sub

    Private Sub CalcularTotal()
        Dim total As Decimal = 0
        If ListaDetalle.Count > 0 Then
            total = ListaDetalle.Sum(Function(x) x.Importe)
        End If
        tbImporte.Text = total.ToString("N2")
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
