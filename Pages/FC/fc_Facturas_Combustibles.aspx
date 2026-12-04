<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_Facturas_Combustibles.aspx.vb" Inherits="wfFacturacion.fc_Facturas_Combustibles" %>

<%@ Register Src="~/UserControl/FC/uc_FichasAll.ascx" TagPrefix="uc1" TagName="uc_FichasAll" %>
<%@ Register Src="~/UserControl/FC/uc_Choferes.ascx" TagPrefix="uc1" TagName="uc_Choferes" %>
<%@ Register Src="~/UserControl/FC/uc_Autoriza.ascx" TagPrefix="uc1" TagName="uc_Autoriza" %>


<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>REGISTRO FACTURAS</b></h2>
            </div>
            <div class="col-md-2">
                <div class="form-group">
                    <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">FECHA</label>
                    <div class="col-md-9 col-xs-12">
                        <asp:TextBox CssClass="form-control" TextMode="Date" ID="tbFecFactura" runat="server" AutoPostBack="true"></asp:TextBox>
                    </div>
                </div>
            </div>
            <div class="col-md-4">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnActivar" runat="server" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                        <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                        <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-default" Text="CREAR" Visible="true" />
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" Visible="true" />
                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="GUARDAR" Visible="true" />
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
                <div id="divFormulario" runat="server" class="col-md-12">

                    <div class="col-md-5">
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">FACTURA</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbidFactura" runat="server" ForeColor="Blue"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <b>
                                    <asp:Label CssClass="form-control" ID="lblEstado" runat="server" ForeColor="Blue"></asp:Label></b>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">FICHA</label>
                            <div class="col-md-10 col-xs-12">
                                <uc1:uc_FichasAll runat="server" ID="uc_FichasAll" />
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">CHOFER</label>
                            <div class="col-md-9 col-xs-10">
                                <uc1:uc_Choferes runat="server" ID="uc_Choferes" />
                            </div>
                            <div class="col-md-1 col-xs-2">
                                <button type="button" class="btn btn-default" title="Agregar chofer nuevo" data-toggle="modal" data-target="#modalNuevoChofer">+</button>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">CONDICION</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:DropDownList ID="DrpCondicion" runat="server" CssClass="col-md-12 form-control" AutoPostBack="true">
                                    <asp:ListItem Value="0" Selected="True">Condicion</asp:ListItem>
                                    <asp:ListItem Value="1">Contado</asp:ListItem>
                                    <asp:ListItem Value="2">Credito</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div id="divAutoriza" runat="server" class="col-md-6 col-xs-12" visible="false">
                                <label style="font-size: 12px; font-family: Calibri;" class="col-md-4 col-xs-12 control-label">AUTORIZA</label>
                                <div class="col-md-8 col-xs-12">
                                     <uc1:uc_Autoriza runat="server" ID="uc_Autoriza" />
                                </div>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">LECTURA</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbLecturaBomba" runat="server" style="text-align: right;"></asp:TextBox>
                            </div>
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">CANTIDAD</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbCantidad" runat="server" AutoPostBack="true" style="text-align: right;"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">PRECIO</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbPrecio" runat="server" AutoPostBack="true" style="text-align: right;"></asp:TextBox>
                            </div>
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">IMPORTE</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbImporte" runat="server" style="text-align: right;"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">COMENTARIO</label>
                            <div class="col-md-10 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbComentario" runat="server" TextMode="MultiLine" Height="150px"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="col-md-7">
                        <div class="table-responsive">
                            <table class="table datatable">
                                <thead>
                                    <tr>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">ACCION</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">FACTURA</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">FICHA</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: left;">CHOFER</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: right;">IMPORTE</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: right;">COBRADO</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rpt_facturas">
                                        <ItemTemplate>
                                            <tr style="font-size: 12px; font-family: calibri;">
                                                <td>
                                                    <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("idFactura").ToString + "," + Eval("FecFactura").ToString + "," + Eval("IdFicha").ToString %>'><i class="btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                </td>
                                                <td style="text-align: center;"><%# Eval("IdFactura")%></td>
                                                <td style="text-align: center;"><%# Eval("FecFactura", "{0:dd/MM/yyyy}")%></td>
                                                <td style="text-align: center;"><%# Eval("IdFicha")%></td>
                                                <td style="text-align: left;"><%# Eval("Apodo")%></td>
                                                <td style="text-align: right;"><%# Eval("Importe", "{0:c}")%></td>
                                                <td style="text-align: right;"><%# Eval("Cobrado", "{0:c}")%></td>
                                                <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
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

