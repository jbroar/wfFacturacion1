<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Lavado.master" AutoEventWireup="false" CodeBehind="servRecibos.aspx.vb" Inherits="wfFacturacion.servRecibos" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>COBRO DE LAVADOS</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" Visible="false" />
                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="IMPRIMIR" Visible="false" />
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

                <%-- Paso 1: facturas pendientes al contado --%>
                <div id="divPendientes" runat="server" class="col-md-12">
                    <h4><b>FACTURAS PENDIENTES AL CONTADO</b></h4>
                    <asp:Label ID="lblSinPendientes" runat="server" Visible="false" Text="No hay facturas pendientes de cobro."></asp:Label>
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr style="font-size: 12px; font-family: calibri;">
                                    <th style="text-align: center;">FACTURA</th>
                                    <th style="text-align: center;">FECHA</th>
                                    <th style="text-align: left;">CLIENTE</th>
                                    <th style="text-align: center;">PLACA</th>
                                    <th style="text-align: left;">CHOFER</th>
                                    <th style="text-align: right;">IMPORTE</th>
                                    <th style="text-align: right;">COBRADO</th>
                                    <th style="text-align: right;">PENDIENTE</th>
                                    <th style="text-align: center;">CHK</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptPendientes">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("NumFactura")%></td>
                                            <td style="text-align: center;"><%# Eval("FecFactura", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: left;"><%# Eval("NombreComp")%></td>
                                            <td style="text-align: center;"><%# Eval("Placa")%></td>
                                            <td style="text-align: left;"><%# Eval("Chofer")%></td>
                                            <td style="text-align: right;"><%# Eval("Importe", "{0:N2}")%></td>
                                            <td style="text-align: right;"><%# Eval("Cobrado", "{0:N2}")%></td>
                                            <td style="text-align: right;"><%# Eval("Pendiente", "{0:N2}")%></td>
                                            <td style="text-align: center;">
                                                <asp:CheckBox ID="chkSel" runat="server" />
                                                <asp:HiddenField ID="hfIdFactura" runat="server" Value='<%# Eval("IdFactura")%>' />
                                                <asp:HiddenField ID="hfIdCliente" runat="server" Value='<%# Eval("IdCliente")%>' />
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                    <div class="pull-right">
                        <asp:Button ID="btnSeleccionar" runat="server" CssClass="btn btn-info" Text="SELECCIONAR" />
                    </div>
                </div>

                <%-- Paso 2: recibo de cobro --%>
                <div id="divRecibo" runat="server" class="col-md-12" visible="false">
                    <h3 style="text-align: center">RECIBO DE COBRO</h3>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">RECIBO</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbRecibo" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                            </div>
                            <label class="col-md-3 col-xs-12 control-label">FECHA</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbFecha" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">CLIENTE</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbCliente" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">IMPORTE</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbImporte" runat="server" ReadOnly="true" ForeColor="Black" style="text-align: right;"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">COMENTARIO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbComentario" runat="server" MaxLength="200"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-12">
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <th style="text-align: center;">SEC</th>
                                        <th style="text-align: center;">FACTURA</th>
                                        <th style="text-align: center;">FECHA</th>
                                        <th style="text-align: center;">PLACA</th>
                                        <th style="text-align: left;">CHOFER</th>
                                        <th style="text-align: right;">A COBRAR</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rptCobro">
                                        <ItemTemplate>
                                            <tr style="font-size: 12px; font-family: calibri;">
                                                <td style="text-align: center;"><%# Container.ItemIndex + 1%></td>
                                                <td style="text-align: center;"><%# Eval("NumFactura")%></td>
                                                <td style="text-align: center;"><%# Eval("FecFactura", "{0:dd/MM/yyyy}")%></td>
                                                <td style="text-align: center;"><%# Eval("Placa")%></td>
                                                <td style="text-align: left;"><%# Eval("Chofer")%></td>
                                                <td style="text-align: right;"><%# Eval("Pendiente", "{0:N2}")%></td>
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
    </div>

</asp:Content>
