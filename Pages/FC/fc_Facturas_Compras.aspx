<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_Facturas_Compras.aspx.vb" Inherits="wfFacturacion.fc_Facturas_Compras" %>


<%@ Register Src="~/UserControl/FC/uc_FichasAll.ascx" TagPrefix="uc1" TagName="uc_FichasAll" %>
<%@ Register Src="~/UserControl/FC/uc_Choferes.ascx" TagPrefix="uc2" TagName="uc_Choferes" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>COMPRAS</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnActivar" runat="server" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                        <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                        <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-default" Text="CREAR" Visible="true" />
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" Visible="true" />
                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="GUARDAR" />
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
                    <div class="panel panel-default">
                        <div class="table-responsive">
                            <table class="table datatable">
                                <thead>
                                    <tr>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">NUMERO</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">FECHA</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">SUPLIDOR</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">TELEFONO</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">IMPORTE</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">ESTADO</th>
                                        <th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rptComprasCab">
                                        <ItemTemplate>
                                            <tr style="font-size: 11px; font-family: calibri;">
                                                <td style="text-align: center;"><%# Eval("NumCompra")%></td>
                                                <td style="text-align: center;"><%# Eval("FecCompra", "{0:dd/MM/yyyy}")%></td>
                                                <td style="text-align: center;"><%# Eval("Suplidor")%></td>
                                                <td style="text-align: center;"><%# Eval("SuplidorTel")%></td>
                                                <td style="text-align: center;"><%# Eval("Importe")%></td>
                                                <td style="text-align: center;"><%# Eval("Estado")%></td>
                                                <td>
                                                    <asp:LinkButton runat="server" ID="lnkSelect" CommandName="selectf" CommandArgument='<%# Eval("IdCompra").ToString + "," + Eval("FecCompra").ToString + "," + Eval("IdFicha").ToString %>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                    <asp:LinkButton runat="server" ID="lnkActivar" CommandName="activar" CommandArgument='<%# Eval("IdCompra").ToString + "," + Eval("FecCompra").ToString + "," + Eval("IdFicha").ToString %>'><i class="btn btn-warning btn-sm">Activar</i></asp:LinkButton>
                                                    <asp:LinkButton runat="server" ID="lnkInactivar" CommandName="inactivar" CommandArgument='<%# Eval("IdCompra").ToString + "," + Eval("FecCompra").ToString + "," + Eval("IdFicha").ToString %>'><i class="btn btn-danger btn-sm">Inactivar</i></asp:LinkButton>
                                                </td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false">
                    <div class="col-md-12">
                        <div class="col-md-6">

                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">COMPRAS</label>
                                <div class="col-md-3 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbIdCompra" runat="server" ForeColor="Blue"></asp:TextBox>
                                </div>
                                <div class="col-md-7">
                                    <b>
                                        <asp:Label CssClass="form-control" ID="lblEstado" runat="server" ForeColor="Blue"></asp:Label>
                                    </b>
                                </div>
                            </div>

                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">FICHA</label>
                                <div class="col-md-10 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbIdFicha" runat="server" Visible="false"></asp:TextBox>
                                    <uc1:uc_FichasAll runat="server" ID="uc_FichasAll" />
                                </div>
                            </div>

                            <div class="form-group">
                                <asp:TextBox CssClass="form-control" ID="tbTipCompra" runat="server" Visible="false"></asp:TextBox>
                                <asp:TextBox CssClass="form-control" ID="tbFecPago" runat="server" Visible="false"></asp:TextBox>
                                <asp:TextBox CssClass="form-control" ID="tbCondicion" runat="server" Visible="false"></asp:TextBox>
                                <asp:TextBox CssClass="form-control" ID="tbMora" runat="server" Visible="false"></asp:TextBox>
                                <asp:TextBox CssClass="form-control" ID="tbComentario" runat="server" Visible="false"></asp:TextBox>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">FECHA</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control" TextMode="Date" ID="tbFecCompra" runat="server"></asp:TextBox>
                                </div>
                                <label class="col-md-2 col-xs-12 control-label">CHOFER</label>
                                <div class="col-md-3 col-xs-10">
                                    <uc2:uc_Choferes runat="server" ID="uc_Choferes" />
                                </div>
                                <div class="col-md-1 col-xs-2">
                                    <button type="button" class="btn btn-default" title="Agregar chofer nuevo" data-toggle="modal" data-target="#modalNuevoChofer">+</button>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-12">
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <th class="col-md-4" style="text-align: left;">ARTICULO</th>
                                        <th class="col-md-2" style="text-align: right;">CANTIDAD</th>
                                        <th class="col-md-2" style="text-align: right;">PRECIO</th>
                                        <th class="col-md-2" style="text-align: right;">IMPORTE</th>
                                        <th class="col-md-1" style="text-align: center;"></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <td class="col-md-5" style="text-align: left;">
                                            <asp:DropDownList ID="drp_Partes" CssClass="col-md-12 form-control" runat="server" AutoPostBack="True">
                                                <asp:ListItem Value="">PARTES</asp:ListItem>
                                            </asp:DropDownList>
                                        </td>
                                        <td class="col-md-2" style="text-align: right;">
                                            <asp:TextBox CssClass="form-control" ID="tbCantidad" runat="server" ForeColor="Blue" AutoPostBack="true"></asp:TextBox>
                                        </td>
                                        <td class="col-md-2" style="text-align: right;">
                                            <asp:TextBox CssClass="form-control" ID="tbPrecio" runat="server" ForeColor="Blue"></asp:TextBox>
                                        </td>
                                        <td class="col-md-2" style="text-align: right;">
                                            <asp:TextBox CssClass="form-control" ID="tbMonto" runat="server" ForeColor="Blue"></asp:TextBox>
                                        </td>
                                        <td class="col-md-1" style="text-align: center;">
                                            <asp:Button ID="btnAdd" runat="server" CssClass="btn btn-primary" Text="AGREGAR" />
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>
                    <div class="col-md-12">
                        <div class="panel panel-default">
                            <div class="panel-body">
                                <div class="table-responsive">
                                    <table class="table datatable">
                                        <thead>
                                            <tr>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">IDPARTE</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: left;">ARTICULO</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">CANTIDAD</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: right;">PRECIO</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: right;">IMPORTE</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">OPCIONES</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater runat="server" ID="rptComprasDet">
                                                <ItemTemplate>
                                                    <tr style="font-size: 12px; font-family: calibri;">
                                                        <td style="text-align: center;">
                                                            <asp:Label ID="lblIdParte" runat="server" Text='<%# Eval("IdParte")%>'></asp:Label></td>
                                                        <td style="text-align: left;">
                                                            <asp:Label ID="lblDescripcion" runat="server" Text='<%# Eval("Descripcion")%>'></asp:Label></td>
                                                        <td style="text-align: center;">
                                                            <asp:Label ID="lblCantidad" runat="server" Text='<%# Eval("Cantidad")%>'></asp:Label></td>
                                                        <td style="text-align: right;">
                                                            <asp:Label ID="lblPrecio" runat="server" Text='<%# Eval("Precio", "{0:c}")%>'></asp:Label></td>
                                                        <td style="text-align: right;">
                                                            <asp:Label ID="lblImporte" runat="server" Text='<%# Eval("Importe", "{0:c}")%>'></asp:Label></td>
                                                        <td style="text-align: center;">
                                                            <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdParte").ToString%>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-12">
                            <div class="col-md-7"></div>
                            <div class="col-md-5">
                                <div class="form-group">
                                    <label class="col-md-2 col-xs-12 control-label">TOTAL</label>
                                    <div class="col-md-4 col-xs-12" style="text-align: right">
                                        <asp:Label CssClass="form-control" ID="tbImporte" runat="server"></asp:Label>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

    </div>
    <asp:CheckBox ID="chk" runat="server" Visible="false" />
    <asp:TextBox ID="tbSeq" runat="server" Visible="false">0</asp:TextBox>

    <div class="modal fade" id="modalNuevoChofer" tabindex="-1" role="dialog" aria-labelledby="modalNuevoChoferLabel">
        <div class="modal-dialog" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
                    <h4 class="modal-title" id="modalNuevoChoferLabel">Agregar Chofer</h4>
                </div>
                <div class="modal-body">
                    <div class="form-group">
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">APODO</label>
                        <div class="col-md-9 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbNuevoChoferApodo" runat="server" MaxLength="40"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">NOMBRE</label>
                        <div class="col-md-9 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbNuevoChoferNombre" runat="server" MaxLength="40"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CEDULA</label>
                        <div class="col-md-9 col-xs-12">
                            <asp:TextBox CssClass="form-control cedula" ID="tbNuevoChoferCedula" runat="server" MaxLength="13" placeholder="___-_______-_"></asp:TextBox>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-default" data-dismiss="modal">Cancelar</button>
                    <asp:Button ID="btnGuardarChoferNuevo" runat="server" CssClass="btn btn-primary" Text="Guardar" />
                </div>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        document.addEventListener('DOMContentLoaded', function () {
            var modalInputs = document.querySelectorAll('#modalNuevoChofer input[type="text"]');
            for (var i = 0; i < modalInputs.length; i++) {
                modalInputs[i].addEventListener('keydown', function (e) {
                    if (e.key === 'Enter' || e.keyCode === 13) {
                        e.preventDefault();
                        document.getElementById('<%= btnGuardarChoferNuevo.ClientID %>').click();
                    }
                });
            }
        });
    </script>

    <asp:Panel ID="pnlAbrirModalChofer" runat="server" Visible="false">
        <script type="text/javascript">
            document.addEventListener('DOMContentLoaded', function () { $('#modalNuevoChofer').modal('show'); });
        </script>
    </asp:Panel>

</asp:Content>

