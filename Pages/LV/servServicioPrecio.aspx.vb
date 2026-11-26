Imports Dapper
Imports System.Globalization

Partial Public Class servServicioPrecio
    Inherits System.Web.UI.Page

    Dim pCompania As Integer

    ' Cliente cuyos precios se estan editando. Se guarda en ViewState porque no hay un control con su id.
    Private Property IdClienteActual As Integer
        Get
            Return If(ViewState("IdClienteActual") Is Nothing, 0, CInt(ViewState("IdClienteActual")))
        End Get
        Set(value As Integer)
            ViewState("IdClienteActual") = value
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

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                ' Solo clientes activos: no tiene sentido asignar precios a uno inactivo.
                rptClientes.DataSource = db.Query(Of dtoLvCliente)("EXEC sp_ServClientes_list @IdCompania, @IdCliente",
                                                                   New With {.IdCompania = pCompania, .IdCliente = 0}) _
                                           .Where(Function(c) c.Estado.Trim() = "A").ToList()
                rptClientes.DataBind()
            End Using

            IdClienteActual = 0
            divListado.Visible = True
            divFormulario.Visible = False
            btnGuardar.Visible = False
            pnlMensaje.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "La lista de clientes no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub CargarPrecios()
        Using db = DbConnectionFactory.CrearConexion()
            rptPrecios.DataSource = db.Query(Of dtoLvPrecio)("EXEC sp_ServClientesServicio_list @IdCliente",
                                                             New With {.IdCliente = IdClienteActual}).ToList()
            rptPrecios.DataBind()
        End Using
    End Sub

    Protected Sub rptClientes_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptClientes.ItemCommand
        If e.CommandName <> "select" Then Return

        Try
            Dim idCliente As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
            Using db = DbConnectionFactory.CrearConexion()
                Dim c = db.QueryFirstOrDefault(Of dtoLvCliente)("EXEC sp_ServClientes_edit @IdCompania, @IdCliente",
                                                                New With {.IdCompania = pCompania, .IdCliente = idCliente})
                If c Is Nothing Then Return

                tbNombre.Text = c.NombreComp
                tbDocumento.Text = ClsFunciones.EditarCedula(c.Documento)
                tbContacto.Text = c.Contacto
                tbTelefono.Text = c.Telefono
                tbCelular.Text = c.Celular
            End Using

            IdClienteActual = idCliente
            CargarPrecios()
            divListado.Visible = False
            divFormulario.Visible = True
            btnGuardar.Visible = True
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If IdClienteActual <= 0 Then Return

        ' Se valida todo antes de guardar para no dejar la lista de precios a medias.
        Dim precios As New List(Of KeyValuePair(Of Integer, Decimal))

        For Each item As RepeaterItem In rptPrecios.Items
            Dim idServicio As Integer = CInt(CType(item.FindControl("lblIdServicio"), Label).Text)
            Dim texto As String = CType(item.FindControl("tbPrecio"), TextBox).Text.Replace(",", "").Trim()
            Dim precio As Decimal = 0

            If texto <> "" AndAlso Not Decimal.TryParse(texto, NumberStyles.Number, CultureInfo.InvariantCulture, precio) Then
                lblMensaje.Text = "El precio '" & texto & "' no es valido."
                Return
            End If
            If precio < 0 Then
                lblMensaje.Text = "El precio no puede ser negativo."
                Return
            End If
            precios.Add(New KeyValuePair(Of Integer, Decimal)(idServicio, precio))
        Next

        Try
            Using db = DbConnectionFactory.CrearConexion()
                For Each p In precios
                    db.Execute("EXEC sp_ServClientesServicio_mant @IdCliente, @IdServicio, @Precio",
                               New With {.IdCliente = IdClienteActual, .IdServicio = p.Key, .Precio = p.Value})
                Next
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al guardar los precios. (" & ex.Message & ")"
            Return
        End Try

        refrescar()
        lblMensaje.Text = "Precios guardados."
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

End Class
