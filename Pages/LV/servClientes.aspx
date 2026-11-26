<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Lavado.master" AutoEventWireup="false" CodeBehind="servClientes.aspx.vb" Inherits="wfFacturacion.servClientes" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>CLIENTES DE LAVADO</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-default" Text="CREAR" Visible="true" />
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" Visible="true" />
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-12">
            <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
                <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
                <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
            </asp:Panel>
        </div>
        <div class="panel panel-primary" style="border: thin solid #008080">
            <div class="panel-body">

                <div id="divListado" runat="server" class="col-md-12">
                    <div class="table-responsive">
                        <table class="table datatable">
                            <thead>
                                <tr style="font-size: 12px; font-family: calibri;">
                                    <th style="text-align: center;">DOCUMENTO</th>
                                    <th style="text-align: left;">CLIENTE</th>
                                    <th style="text-align: left;">CONTACTO</th>
                                    <th style="text-align: center;">TELEFONO</th>
                                    <th style="text-align: center;">CELULAR</th>
                                    <th style="text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptClientes">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%#: wfFacturacion.ClsFunciones.EditarCedula(Convert.ToString(Eval("Documento")))%></td>
                                            <td style="text-align: left;"><%# Eval("NombreComp")%></td>
                                            <td style="text-align: left;"><%# Eval("Contacto")%></td>
                                            <td style="text-align: center;"><%# Eval("Telefono")%></td>
                                            <td style="text-align: center;"><%# Eval("Celular")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdCliente").ToString %>'><i class="btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>

            </div>
        </div>

        <%-- Modal de creacion/edicion del cliente. Se muestra desde el servidor (divFormulario.Visible) y se cierra con CANCELAR o al guardar. --%>
        <div id="divFormulario" runat="server" visible="false">
            <div class="modal" id="modalCliente" tabindex="-1" role="dialog" data-backdrop="static" data-keyboard="false">
                <div class="modal-dialog modal-lg" role="document">
                    <div class="modal-content">
                        <div class="modal-header">
                            <h4 class="modal-title"><b>
                                <asp:Label ID="lblTituloModal" runat="server" Text="CLIENTE"></asp:Label></b></h4>
                        </div>
                        <div class="modal-body">
                            <div class="row">
                                <div class="col-md-6">
                                    <div class="form-horizontal">
                                        <div class="form-group">
                                            <label class="col-sm-3 control-label">CLIENTE</label>
                                            <div class="col-sm-3">
                                                <asp:TextBox CssClass="form-control" ID="tbIdCliente" runat="server" ReadOnly="true" ForeColor="Blue"></asp:TextBox>
                                            </div>
                                            <div class="col-sm-6">
                                                <b>
                                                    <asp:Label CssClass="form-control" ID="lblEstado" runat="server" ForeColor="Blue"></asp:Label></b>
                                            </div>
                                        </div>
                                        <div class="form-group">
                                            <label class="col-sm-3 control-label">DOCUMENTO</label>
                                            <div class="col-sm-5">
                                                <asp:TextBox CssClass="form-control documento" ID="tbDocumento" runat="server" MaxLength="15"></asp:TextBox>
                                            </div>
                                        </div>
                                        <div class="form-group">
                                            <label class="col-sm-3 control-label">NOMBRE</label>
                                            <div class="col-sm-9">
                                                <asp:TextBox CssClass="form-control" ID="tbNombre" runat="server" MaxLength="80"></asp:TextBox>
                                            </div>
                                        </div>
                                        <div class="form-group">
                                            <label class="col-sm-3 control-label">CONTACTO</label>
                                            <div class="col-sm-9">
                                                <asp:TextBox CssClass="form-control" ID="tbContacto" runat="server" MaxLength="80"></asp:TextBox>
                                            </div>
                                        </div>
                                        <div class="form-group">
                                            <label class="col-sm-3 control-label">TELEFONO</label>
                                            <div class="col-sm-4">
                                                <asp:TextBox CssClass="form-control" ID="tbTelefono" runat="server" MaxLength="15"></asp:TextBox>
                                            </div>
                                            <label class="col-sm-2 control-label">CELULAR</label>
                                            <div class="col-sm-3">
                                                <asp:TextBox CssClass="form-control" ID="tbCelular" runat="server" MaxLength="15"></asp:TextBox>
                                            </div>
                                        </div>
                                        <div class="form-group">
                                            <label class="col-sm-3 control-label">CORREO</label>
                                            <div class="col-sm-9">
                                                <asp:TextBox CssClass="form-control" ID="tbCorreo" runat="server" MaxLength="50"></asp:TextBox>
                                            </div>
                                        </div>
                                        <div class="form-group">
                                            <label class="col-sm-3 control-label">DIRECCION</label>
                                            <div class="col-sm-9">
                                                <asp:TextBox CssClass="form-control" ID="tbDireccion" runat="server" MaxLength="128" TextMode="MultiLine" Height="80px"></asp:TextBox>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <div class="col-md-6">
                                    <div class="clearfix" style="margin-bottom: 8px;">
                                        <h4 class="pull-left" style="margin-top: 5px;"><b>VEHICULOS</b></h4>
                                        <asp:Button ID="btnNuevoVehiculo" runat="server" CssClass="btn btn-default pull-right" Text="+ VEHICULO" />
                                    </div>
                                    <asp:Label ID="lblSinVehiculos" runat="server" Visible="false" Text="Guarde el cliente para poder registrarle vehiculos."></asp:Label>
                                    <div class="table-responsive">
                                        <table class="table">
                                            <thead>
                                                <tr style="font-size: 12px; font-family: calibri;">
                                                    <th style="text-align: center;">CODIGO</th>
                                                    <th style="text-align: center;">PLACA</th>
                                                    <th style="text-align: left;">MARCA</th>
                                                    <th style="text-align: left;">MODELO</th>
                                                    <th style="text-align: center;">ANO</th>
                                                    <th style="text-align: center;">ESTADO</th>
                                                    <th></th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <asp:Repeater runat="server" ID="rptVehiculos">
                                                    <ItemTemplate>
                                                        <tr style="font-size: 12px; font-family: calibri;">
                                                            <td style="text-align: center;"><%# Eval("CodVehiculo")%></td>
                                                            <td style="text-align: center;"><%# Eval("Placa")%></td>
                                                            <td style="text-align: left;"><%# Eval("Marca")%></td>
                                                            <td style="text-align: left;"><%# Eval("Modelo")%></td>
                                                            <td style="text-align: center;"><%# Eval("Ano")%></td>
                                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                                            <td>
                                                                <asp:LinkButton runat="server" ID="lnkEditarVeh" CommandName="editar" CommandArgument='<%# Eval("IdVehiculo").ToString %>'><i class="btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                                <asp:LinkButton runat="server" ID="lnkEstadoVeh" CommandName="estado" CommandArgument='<%# Eval("IdVehiculo").ToString + "," + Eval("Estado").ToString.Trim %>'><i class="btn btn-default btn-sm"><%# If(Eval("Estado").ToString.Trim = "A", "Inactivar", "Activar")%></i></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                    </ItemTemplate>
                                                </asp:Repeater>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                            <asp:Label ID="lblMensajeModal" runat="server" ForeColor="Red" EnableViewState="false"></asp:Label>
                        </div>
                        <div class="modal-footer">
                            <asp:Button ID="btnActivar" runat="server" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                            <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                            <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="GUARDAR" Visible="false" />
                            <asp:Button ID="btnCancelar" runat="server" CssClass="btn btn-default" Text="CANCELAR" CausesValidation="false" />
                        </div>
                    </div>
                </div>
            </div>
            <script type="text/javascript">
                window.addEventListener('load', function () {
                    $('#modalCliente').modal('show');
                });
            </script>
        </div>

        <div class="modal fade" id="modalVehiculo" tabindex="-1" role="dialog" aria-labelledby="modalVehiculoLabel" style="z-index: 1060;">
            <div class="modal-dialog" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
                        <h4 class="modal-title" id="modalVehiculoLabel">Vehiculo</h4>
                    </div>
                    <div class="modal-body">
                        <asp:HiddenField ID="hfIdVehiculo" runat="server" Value="0" />
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CODIGO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbVehCodigo" runat="server" MaxLength="20" placeholder="(automatico)"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">PLACA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbVehPlaca" runat="server" MaxLength="10"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">MARCA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbVehMarca" runat="server" MaxLength="30"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">MODELO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbVehModelo" runat="server" MaxLength="30"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">ANO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbVehAno" runat="server" MaxLength="4"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <div class="col-md-12">
                                <asp:Label ID="lblErrorVehiculo" runat="server" ForeColor="Red" EnableViewState="false"></asp:Label>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-default" data-dismiss="modal">Cancelar</button>
                        <asp:Button ID="btnGuardarVehiculo" runat="server" CssClass="btn btn-primary" Text="Guardar" />
                    </div>
                </div>
            </div>
        </div>

        <script type="text/javascript">
            document.addEventListener('DOMContentLoaded', function () {
                var inputs = document.querySelectorAll('#modalVehiculo input[type="text"]');
                for (var i = 0; i < inputs.length; i++) {
                    inputs[i].addEventListener('keydown', function (e) {
                        if (e.key === 'Enter' || e.keyCode === 13) {
                            e.preventDefault();
                            document.getElementById('<%= btnGuardarVehiculo.ClientID %>').click();
                        }
                    });
                }
                // Al cerrar el modal de vehiculo, el de cliente (si sigue abierto) debe conservar el scroll del body.
                $('#modalVehiculo').on('hidden.bs.modal', function () {
                    if ($('#modalCliente').is(':visible')) { $('body').addClass('modal-open'); }
                });
            });
        </script>
    </div>

</asp:Content>
