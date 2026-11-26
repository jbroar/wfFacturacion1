<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Lavado.master" AutoEventWireup="false" CodeBehind="servFacturas.aspx.vb" Inherits="wfFacturacion.servFacturas" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <div class="col-md-4">
                <h2><b>FACTURAS DE LAVADO</b></h2>
            </div>
            <div class="col-md-8">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnAnular" runat="server" CssClass="btn btn-danger" Text="ANULAR" Visible="false" OnClientClick="return confirm('Desea anular esta factura?');" />
                        <asp:Button ID="btnImprimir" runat="server" CssClass="btn btn-default" Text="IMPRIMIR" Visible="false" />
                        <asp:Button ID="btnDia" runat="server" CssClass="btn btn-default" Text="LAVADOS DEL DIA" />
                        <asp:Button ID="btnNueva" runat="server" CssClass="btn btn-default" Text="NUEVA VENTA" />
                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="CONFIRMAR VENTA" />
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

                <%-- Datos de la venta (izquierda) --%>
                <div class="col-md-6">
                    <div class="form-group">
                        <div class="col-md-12">
                            <asp:Label ID="lblModo" runat="server" CssClass="label label-success" Font-Size="Small"></asp:Label>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">FECHA</label>
                        <div class="col-md-4 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbFecha" runat="server" TextMode="Date" AutoPostBack="true"></asp:TextBox>
                        </div>
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">FACTURA</label>
                        <div class="col-md-4 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbNumFactura" runat="server" ReadOnly="true" ForeColor="Blue" style="text-align: right;"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">CLIENTE</label>
                        <div class="col-md-10 col-xs-12">
                            <asp:DropDownList ID="ddlCliente" runat="server" CssClass="form-control" AutoPostBack="true"></asp:DropDownList>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">VEHICULO</label>
                        <div class="col-md-10 col-xs-12">
                            <div class="input-group">
                                <asp:DropDownList ID="ddlVehiculo" runat="server" CssClass="form-control" AutoPostBack="true"></asp:DropDownList>
                                <span class="input-group-btn">
                                    <asp:Button ID="btnNuevoVehiculo" runat="server" CssClass="btn btn-default" Text="+" ToolTip="Registrar un vehiculo nuevo para este cliente" />
                                </span>
                            </div>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">PLACA</label>
                        <div class="col-md-2 col-xs-12">
                            <b><asp:Label ID="lblPlaca" runat="server" Text="-"></asp:Label></b>
                        </div>
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">MARCA</label>
                        <div class="col-md-2 col-xs-12">
                            <b><asp:Label ID="lblMarca" runat="server" Text="-"></asp:Label></b>
                        </div>
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">MODELO</label>
                        <div class="col-md-2 col-xs-12">
                            <b><asp:Label ID="lblModelo" runat="server" Text="-"></asp:Label></b>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">CHOFER</label>
                        <div class="col-md-10 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbChofer" runat="server" MaxLength="80" placeholder="Nombre del chofer"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">PAGO</label>
                        <div class="col-md-4 col-xs-12">
                            <asp:DropDownList ID="ddlCondicion" runat="server" CssClass="form-control">
                                <asp:ListItem Value="1" Selected="True">Efectivo</asp:ListItem>
                                <asp:ListItem Value="2">Credito</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="col-md-6 col-xs-12">
                            <asp:CheckBox ID="chkNcf" runat="server" Text=" Requiere NCF" AutoPostBack="true" />
                        </div>
                    </div>

                    <div id="divNcf" runat="server" visible="false">
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">COMPROBANTE</label>
                            <div class="col-md-10 col-xs-12">
                                <asp:DropDownList ID="ddlTipoComprobante" runat="server" CssClass="form-control"></asp:DropDownList>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">CLIENTE FISCAL</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:DropDownList ID="ddlFiscalTipo" runat="server" CssClass="form-control">
                                    <asp:ListItem Value="RNC" Selected="True">RNC</asp:ListItem>
                                    <asp:ListItem Value="CEDULA">CEDULA</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="col-md-7 col-xs-12">
                                <asp:TextBox CssClass="form-control documento" ID="tbFiscalDocumento" runat="server" MaxLength="20" placeholder="Documento"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">RAZON SOCIAL</label>
                            <div class="col-md-10 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbFiscalNombre" runat="server" MaxLength="200"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <div class="col-md-12">
                                <b><asp:Label ID="lblNcf" runat="server" ForeColor="Blue"></asp:Label></b>
                            </div>
                        </div>
                    </div>

                    <div class="form-group">
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">COMENTARIO</label>
                        <div class="col-md-10 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbComentario" runat="server" TextMode="MultiLine" Height="70px"></asp:TextBox>
                        </div>
                    </div>
                </div>

                <%-- Servicios con check (derecha) --%>
                <div class="col-md-6">
                    <h4><b>SERVICIOS</b></h4>
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr style="font-size: 12px; font-family: calibri;">
                                    <th style="text-align: center; width: 60px;">CHK</th>
                                    <th style="text-align: left;">SERVICIO</th>
                                    <th style="text-align: right; width: 140px;">PRECIO</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptServicios">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;">
                                                <asp:CheckBox ID="chkServicio" runat="server" AutoPostBack="true" OnCheckedChanged="chkServicio_CheckedChanged" />
                                                <asp:HiddenField ID="hfIdServicio" runat="server" Value='<%# Eval("IdServicio")%>' />
                                                <asp:HiddenField ID="hfPrecio" runat="server" Value='<%# Convert.ToDecimal(Eval("Precio")).ToString(System.Globalization.CultureInfo.InvariantCulture)%>' />
                                            </td>
                                            <td style="text-align: left;"><%# Eval("Descripcion")%></td>
                                            <td style="text-align: right;">
                                                <asp:Label ID="lblPrecio" runat="server" Text='<%# Eval("Precio", "{0:N2}")%>'></asp:Label>
                                                <asp:Label ID="lblSinPrecio" runat="server" ForeColor="Red" Visible="false" Text=" (sin precio)"></asp:Label>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                    <asp:Label ID="lblSinServicios" runat="server" Text="Seleccione un cliente para ver sus servicios y precios." Visible="true"></asp:Label>
                    <h3 class="pull-right">TOTAL: <b><asp:Label ID="lblTotal" runat="server" Text="0.00"></asp:Label></b></h3>
                </div>

            </div>
        </div>

        <%-- Ventana adicional: lavados del dia --%>
        <div class="modal fade" id="modalDia" tabindex="-1" role="dialog" aria-labelledby="modalDiaLabel">
            <div class="modal-dialog modal-lg" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
                        <h4 class="modal-title" id="modalDiaLabel">Lavados del dia</h4>
                    </div>
                    <div class="modal-body">
                        <asp:Label ID="lblSinFacturas" runat="server" Visible="false" Text="No hay facturas para la fecha seleccionada."></asp:Label>
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <th style="text-align: center;">FACTURA</th>
                                        <th style="text-align: left;">CLIENTE</th>
                                        <th style="text-align: center;">PLACA</th>
                                        <th style="text-align: left;">CHOFER</th>
                                        <th style="text-align: center;">PAGO</th>
                                        <th style="text-align: right;">IMPORTE</th>
                                        <th style="text-align: right;">COBRADO</th>
                                        <th style="text-align: center;">ESTADO</th>
                                        <th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rptFacturasDia">
                                        <ItemTemplate>
                                            <tr style="font-size: 12px; font-family: calibri;">
                                                <td style="text-align: center;"><%# Eval("NumFactura")%></td>
                                                <td style="text-align: left;"><%# Eval("NombreComp")%></td>
                                                <td style="text-align: center;"><%# Eval("Placa")%></td>
                                                <td style="text-align: left;"><%# Eval("Chofer")%></td>
                                                <td style="text-align: center;"><%# Eval("Venta")%></td>
                                                <td style="text-align: right;"><%# Eval("Importe", "{0:N2}")%></td>
                                                <td style="text-align: right;"><%# Eval("Cobrado", "{0:N2}")%></td>
                                                <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                                <td>
                                                    <asp:LinkButton runat="server" ID="lnkVer" CommandName="ver" CommandArgument='<%# Eval("IdFactura").ToString %>'><i class="btn btn-success btn-sm">Ver</i></asp:LinkButton>
                                                </td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-default" data-dismiss="modal">Cerrar</button>
                    </div>
                </div>
            </div>
        </div>

        <%-- Ventana adicional: nuevo vehiculo (mismo modal que servClientes.aspx) --%>
        <div class="modal fade" id="modalVehiculo" tabindex="-1" role="dialog" aria-labelledby="modalVehiculoLabel">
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
            });
        </script>
    </div>

</asp:Content>
