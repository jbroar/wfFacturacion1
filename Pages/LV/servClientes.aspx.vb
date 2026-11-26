Imports Dapper

Partial Public Class servClientes
    Inherits System.Web.UI.Page

    Dim pCompania As Integer
    Dim mostrarModalVehiculo As Boolean = False

    ' Cliente que se esta editando (0 = nuevo). Se guarda en ViewState porque tbIdCliente es de solo lectura.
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
            ' El primer cliente (Asodumiha) se crea solo: agrupa los vehiculos que no son de otra compania.
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_ServClientes_Asodumiha_asegurar @IdCompania", New With {.IdCompania = pCompania})
            End Using
            refrescar()
        End If
    End Sub

    Private Sub refrescar()
        Try
            Using db = DbConnectionFactory.CrearConexion()
                rptClientes.DataSource = db.Query(Of dtoLvCliente)("EXEC sp_ServClientes_list @IdCompania, @IdCliente",
                                                                   New With {.IdCompania = pCompania, .IdCliente = 0}).ToList()
                rptClientes.DataBind()
            End Using

            mLimpiarCampos()
            divListado.Visible = True
            divFormulario.Visible = False
            pnlMensaje.Visible = False
            btnCrear.Enabled = True
            btnListar.Enabled = True
            btnGuardar.Visible = False
            btnActivar.Visible = False
            btnInactivar.Visible = False
        Catch ex As Exception
            lblMensaje.Text = "La lista de clientes no puede ser presentada. (" & ex.Message & ")"
        End Try
    End Sub

    Private Sub CargarVehiculos()
        If IdClienteActual <= 0 Then
            rptVehiculos.DataSource = Nothing
            rptVehiculos.DataBind()
            lblSinVehiculos.Visible = True
            btnNuevoVehiculo.Visible = False
            Return
        End If

        Using db = DbConnectionFactory.CrearConexion()
            rptVehiculos.DataSource = db.Query(Of dtoLvVehiculo)("EXEC sp_ServVehiculosClientes_list @IdCompania, @IdCliente",
                                                                 New With {.IdCompania = pCompania, .IdCliente = IdClienteActual}).ToList()
            rptVehiculos.DataBind()
        End Using
        lblSinVehiculos.Visible = False
        btnNuevoVehiculo.Visible = True
    End Sub

    Private Function mSelecciona(ByVal pIdCliente As Integer) As Boolean
        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim dat = db.QueryFirstOrDefault(Of dtoLvCliente)("EXEC sp_ServClientes_edit @IdCompania, @IdCliente",
                                                                  New With {.IdCompania = pCompania, .IdCliente = pIdCliente})
                If dat Is Nothing Then Return False

                IdClienteActual = pIdCliente
                tbIdCliente.Text = pIdCliente.ToString()
                tbDocumento.Text = ClsFunciones.EditarCedula(dat.Documento)
                tbNombre.Text = dat.NombreComp
                tbContacto.Text = dat.Contacto
                tbTelefono.Text = dat.Telefono
                tbCelular.Text = dat.Celular
                tbCorreo.Text = dat.Correo
                tbDireccion.Text = dat.Direccion
                lblEstado.Text = dat.DescEstado
                lblTituloModal.Text = "EDITAR CLIENTE"

                Dim esBase As Boolean = (dat.NombreComp IsNot Nothing AndAlso dat.NombreComp.Trim().ToUpper() = "ASODUMIHA")

                If dat.Estado.Trim() <> "A" Then
                    lblEstado.ForeColor = Drawing.Color.Red
                    btnActivar.Visible = True
                    btnInactivar.Visible = False
                    btnGuardar.Visible = False
                    Bloquear(True)
                Else
                    lblEstado.ForeColor = Drawing.Color.Blue
                    btnActivar.Visible = False
                    ' El cliente base no se inactiva: los vehiculos sin compania dependen de el.
                    btnInactivar.Visible = Not esBase
                    btnGuardar.Visible = True
                    Bloquear(False)
                End If
            End Using

            CargarVehiculos()
        Catch ex As Exception
            lblMensaje.Text = ex.Message
            Return False
        End Try
        Return True
    End Function

    Protected Sub rptClientes_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptClientes.ItemCommand
        If e.CommandName = "select" Then
            If mSelecciona(ClsFunciones.ValidarNumero(e.CommandArgument)) Then
                divFormulario.Visible = True
                btnCrear.Enabled = True
                btnListar.Enabled = True
            End If
        End If
    End Sub

    Private Sub CambiarEstado(ByVal pEstado As String)
        Using db = DbConnectionFactory.CrearConexion()
            db.Execute("EXEC sp_ServClientes_est @IdCompania, @IdCliente, @Estado",
                       New With {.IdCompania = pCompania, .IdCliente = IdClienteActual, .Estado = pEstado})
        End Using
        refrescar()
    End Sub

    Private Sub btnActivar_Click(sender As Object, e As EventArgs) Handles btnActivar.Click
        CambiarEstado("A")
    End Sub

    Private Sub btnInactivar_Click(sender As Object, e As EventArgs) Handles btnInactivar.Click
        CambiarEstado("I")
    End Sub

    Private Sub mLimpiarCampos()
        IdClienteActual = 0
        tbIdCliente.Text = Nothing
        tbDocumento.Text = Nothing
        tbNombre.Text = Nothing
        tbContacto.Text = Nothing
        tbTelefono.Text = Nothing
        tbCelular.Text = Nothing
        tbCorreo.Text = Nothing
        tbDireccion.Text = Nothing
    End Sub

    Private Sub Bloquear(ByVal pBloquear As Boolean)
        tbDocumento.Enabled = Not pBloquear
        tbNombre.Enabled = Not pBloquear
        tbContacto.Enabled = Not pBloquear
        tbTelefono.Enabled = Not pBloquear
        tbCelular.Enabled = Not pBloquear
        tbCorreo.Enabled = Not pBloquear
        tbDireccion.Enabled = Not pBloquear
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If tbNombre.Text.Trim() = "" Then
            lblMensaje.Text = "Debe indicar el nombre del cliente."
            Return
        End If

        Dim esNuevo As Boolean = (IdClienteActual <= 0)
        Dim idGuardado As Integer = IdClienteActual

        Try
            Using db = DbConnectionFactory.CrearConexion()
                Dim res = db.ExecuteScalar(
                    "EXEC sp_ServClientes_mant @IdCliente, @IdCompania, @Documento, @NombreComp, @Direccion, @Contacto, @Telefono, @Celular, @Correo, @Estado",
                    New With {.IdCliente = IdClienteActual,
                              .IdCompania = pCompania,
                              .Documento = ClsFunciones.LimpiarDocumento(tbDocumento.Text),
                              .NombreComp = tbNombre.Text.Trim(),
                              .Direccion = tbDireccion.Text.Trim(),
                              .Contacto = tbContacto.Text.Trim(),
                              .Telefono = tbTelefono.Text.Trim(),
                              .Celular = tbCelular.Text.Trim(),
                              .Correo = tbCorreo.Text.Trim(),
                              .Estado = "A"})
                If esNuevo AndAlso res IsNot Nothing AndAlso Not IsDBNull(res) Then
                    idGuardado = Convert.ToInt32(res)
                End If
            End Using
        Catch ex As Exception
            lblMensaje.Text = "Error al guardar el cliente. (" & ex.Message & ")"
            Return
        End Try

        If esNuevo AndAlso idGuardado > 0 Then
            ' Se queda en el formulario para poder registrar los vehiculos del cliente nuevo.
            mSelecciona(idGuardado)
            lblMensaje.Text = "Cliente guardado. Ya puede registrarle vehiculos."
        Else
            refrescar()
            lblMensaje.Text = "Cliente guardado."
        End If
    End Sub

    Protected Sub btnCancelar_Click(sender As Object, e As EventArgs) Handles btnCancelar.Click
        refrescar()
    End Sub

    Protected Sub btnListar_Click(sender As Object, e As EventArgs) Handles btnListar.Click
        refrescar()
    End Sub

    Protected Sub btnCrear_Click(sender As Object, e As EventArgs) Handles btnCrear.Click
        Bloquear(False)
        mLimpiarCampos()
        divFormulario.Visible = True
        tbIdCliente.Text = "0"
        lblEstado.Text = "(NUEVO)"
        lblTituloModal.Text = "NUEVO CLIENTE"
        lblEstado.ForeColor = Drawing.Color.Blue
        btnCrear.Enabled = False
        btnListar.Enabled = True
        btnGuardar.Visible = True
        btnActivar.Visible = False
        btnInactivar.Visible = False
        CargarVehiculos()
        tbNombre.Focus()
    End Sub

    ' ---------------------------------------------------------------- vehiculos

    Private Sub LimpiarModalVehiculo()
        hfIdVehiculo.Value = "0"
        tbVehCodigo.Text = Nothing
        tbVehPlaca.Text = Nothing
        tbVehMarca.Text = Nothing
        tbVehModelo.Text = Nothing
        tbVehAno.Text = Nothing
        lblErrorVehiculo.Text = Nothing
    End Sub

    Protected Sub btnNuevoVehiculo_Click(sender As Object, e As EventArgs) Handles btnNuevoVehiculo.Click
        LimpiarModalVehiculo()
        mostrarModalVehiculo = True
    End Sub

    Protected Sub rptVehiculos_ItemCommand(ByVal source As Object, ByVal e As RepeaterCommandEventArgs) Handles rptVehiculos.ItemCommand
        Try
            If e.CommandName = "editar" Then
                Dim idVeh As Integer = ClsFunciones.ValidarNumero(e.CommandArgument)
                Using db = DbConnectionFactory.CrearConexion()
                    Dim v = db.QueryFirstOrDefault(Of dtoLvVehiculo)("EXEC sp_ServVehiculos_edit @IdVehiculo", New With {.IdVehiculo = idVeh})
                    If v IsNot Nothing Then
                        LimpiarModalVehiculo()
                        hfIdVehiculo.Value = v.IdVehiculo.ToString()
                        tbVehCodigo.Text = v.CodVehiculo
                        tbVehPlaca.Text = v.Placa
                        tbVehMarca.Text = v.Marca
                        tbVehModelo.Text = v.Modelo
                        tbVehAno.Text = v.Ano
                        mostrarModalVehiculo = True
                    End If
                End Using

            ElseIf e.CommandName = "estado" Then
                Dim partes() As String = e.CommandArgument.ToString().Split(","c)
                Dim nuevo As String = If(partes(1) = "A", "I", "A")
                Using db = DbConnectionFactory.CrearConexion()
                    db.Execute("EXEC sp_ServVehiculos_est @IdCliente, @IdVehiculo, @Estado",
                               New With {.IdCliente = IdClienteActual, .IdVehiculo = CInt(partes(0)), .Estado = nuevo})
                End Using
                CargarVehiculos()
            End If
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Protected Sub btnGuardarVehiculo_Click(sender As Object, e As EventArgs) Handles btnGuardarVehiculo.Click
        Try
            Using db = DbConnectionFactory.CrearConexion()
                db.Execute("EXEC sp_ServVehiculos_Lavado_mant @IdCompania, @IdVehiculo, @IdCliente, @CodVehiculo, @Placa, @Marca, @Modelo, @Ano, @Estado",
                           New With {.IdCompania = pCompania,
                                     .IdVehiculo = CInt(hfIdVehiculo.Value),
                                     .IdCliente = IdClienteActual,
                                     .CodVehiculo = tbVehCodigo.Text.Trim(),
                                     .Placa = tbVehPlaca.Text.Trim(),
                                     .Marca = tbVehMarca.Text.Trim(),
                                     .Modelo = tbVehModelo.Text.Trim(),
                                     .Ano = tbVehAno.Text.Trim(),
                                     .Estado = "A"})
            End Using
            LimpiarModalVehiculo()
            CargarVehiculos()
            lblMensaje.Text = "Vehiculo guardado."
        Catch ex As Exception
            ' El modal se mantiene abierto para corregir el dato.
            lblErrorVehiculo.Text = ex.Message
            mostrarModalVehiculo = True
        End Try
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        ' Con el modal abierto el mensaje se muestra dentro del modal (la alerta de la pagina queda tapada por el fondo).
        If divFormulario.Visible AndAlso lblMensaje.Text <> Nothing Then
            lblMensajeModal.Text = lblMensaje.Text
            lblMensaje.Text = Nothing
        End If
        pnlMensaje.Visible = lblMensaje.Text <> Nothing

        If mostrarModalVehiculo Then
            ' jQuery se carga al final de la master, por eso se espera a DOMContentLoaded.
            ClientScript.RegisterStartupScript(Me.GetType(), "abrirModalVehiculo",
                "document.addEventListener('DOMContentLoaded', function () { $('#modalVehiculo').modal('show'); });", True)
        End If
    End Sub

End Class
