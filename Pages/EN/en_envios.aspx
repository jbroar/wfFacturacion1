<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Envios.master" AutoEventWireup="false" Inherits="wfFacturacion.en_envios" Codebehind="en_envios.aspx.vb" %>

<%@ Register Src="~/UserControl/FC/uc_FichasAll.ascx" TagPrefix="uc1" TagName="uc_FichasAll" %>
<%@ Register Src="~/UserControl/FC/uc_Choferes.ascx" TagPrefix="uc1" TagName="uc_Choferes" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>TRASLADO DE ENVIOS</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" />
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

                    <div class="panel panel-default tabs">
                        <ul class="nav nav-tabs" role="tablist">
                            <li class="active"><a href="#tab-first" role="tab" data-toggle="tab">ENVIOS PENDIENTE</a></li>
                            <li><a href="#tab-second" role="tab" data-toggle="tab">ENVIOS PROCESADOS</a></li>
                        </ul>
                        <div class="panel-body tab-content">
                            <div class="tab-pane active" id="tab-first">
                                <div class="col-md-12">
                                    <div class="pull-right">
                                        <asp:Button ID="btnSeleccionar" runat="server" CssClass="btn btn-info" Text="SELECCIONAR" />
                                    </div>
                                </div>
                                <div style="clear: both;"></div>
                                <div class="table-responsive">
                                    <table class="table datatable">
                                        <thead>
                                            <tr>
                                                <th style="font-size: 12px; font-family: calibri; text-align: center; width: 80px;">FACTURA</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: left;">ENVIA</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: left;">RECIBE</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: left;">DESTINO</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: right;">IMPORTE</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: center;">PAGADO</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: right;">CHK</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater runat="server" ID="rpt_Pendientes">
                                                <ItemTemplate>
                                                    <tr style="font-size: 12px; font-family: calibri;">
                                                        <td style="text-align: center;">
                                                            <asp:Label ID="lblIdFactura" runat="server" Text='<%# Eval("IdFactura")%>' Visible="false"></asp:Label>
                                                            <asp:Label ID="lblNumFactura" runat="server" Text='<%# Eval("NumFactura", "{0:D6}")%>'></asp:Label></td>
                                                        <td style="text-align: center;">
                                                            <asp:Label ID="lblFecFactura" runat="server" Text='<%# Eval("FecFactura", "{0:dd/MM/yyyy}")%>'></asp:Label></td>
                                                        <td style="text-align: left;">
                                                            <asp:Label ID="lblQuienEnvia" runat="server" Text='<%# Eval("QuienEnvia")%>'></asp:Label></td>
                                                        <td style="text-align: left;">
                                                            <asp:Label ID="lblQuienRecibe" runat="server" Text='<%# Eval("QuienRecibe")%>'></asp:Label></td>
                                                        <td style="text-align: left;">
                                                            <asp:Label ID="lblDescParadaDestino" runat="server" Text='<%# Eval("DescParadaDestino")%>'></asp:Label></td>
                                                        <td style="text-align: right;">
                                                            <asp:Label ID="lblImporte" runat="server" Text='<%# Eval("Importe", "{0:c}")%>'></asp:Label></td>
                                                        <td style="text-align: center;">
                                                            <asp:Label ID="lblPagado" runat="server" Text='<%# Eval("Pagado")%>' Visible="false"></asp:Label>
                                                            <%# IIf(CBool(Eval("Pagado")), "PAGADO", "PENDIENTE")%></td>
                                                        <td style="text-align: right;">
                                                            <asp:CheckBox ID="CheckBox1" runat="server" /></td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                        </tbody>
                                    </table>
                                </div>

                            </div>
                            <div class="tab-pane" id="tab-second">
                                <div class="table-responsive">
                                    <table class="table datatable">
                                        <thead>
                                            <tr>
                                                <th style="font-size: 12px; font-family: calibri; text-align: center; width: 80px;">FACTURA</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: left;">ENVIA</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: left;">RECIBE</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: left;">DESTINO</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: right;">IMPORTE</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: center;">PAGADO</th>
                                                <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO ENVIO</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater runat="server" ID="rpt_Procesados">
                                                <ItemTemplate>
                                                    <tr style="font-size: 12px; font-family: calibri;">
                                                        <td style="text-align: center;"><%# Eval("NumFactura", "{0:D6}")%></td>
                                                        <td style="text-align: center;"><%# Eval("FecFactura", "{0:dd/MM/yyyy}")%></td>
                                                        <td style="text-align: left;"><%# Eval("QuienEnvia")%></td>
                                                        <td style="text-align: left;"><%# Eval("QuienRecibe")%></td>
                                                        <td style="text-align: left;"><%# Eval("DescParadaDestino")%></td>
                                                        <td style="text-align: right;"><%# Eval("Importe", "{0:c}")%></td>
                                                        <td style="text-align: center;"><%# IIf(CBool(Eval("Pagado")), "PAGADO", "PENDIENTE")%></td>
                                                        <td style="text-align: center;"><%# Eval("DescEstadoEnvio")%></td>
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

                <div id="divFormulario" runat="server" class="col-md-12" visible="false">
                    <h3 style="text-align: center">RECIBO DE TRASLADO</h3>
                    <div class="panel panel-default">
                        <div class="col-md-12">
                            <div class="col-md-6">
                                <div class="form-group">
                                    <label class="col-md-2 col-xs-12 control-label">RECIBO</label>
                                    <div class="col-md-4 col-xs-12">
                                        <asp:TextBox CssClass="form-control" ID="tbNumEnvio" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                                    </div>
                                    <label class="col-md-2 col-xs-12 control-label">FECHA</label>
                                    <div class="col-md-4 col-xs-12">
                                        <asp:TextBox CssClass="form-control" ID="tbFecha" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label class="col-md-2 col-xs-12 control-label">FICHA</label>
                                    <div class="col-md-4 col-xs-12">
                                        <uc1:uc_FichasAll runat="server" ID="uc_FichasAll" />
                                    </div>
                                    <label class="col-md-2 col-xs-12 control-label">CHOFER</label>
                                    <div class="col-md-4 col-xs-12">
                                        <uc1:uc_Choferes runat="server" ID="uc_Choferes" />
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="form-group">
                                    <label class="col-md-2 col-xs-12 control-label">IMPORTE</label>
                                    <div class="col-md-4 col-xs-12">
                                        <asp:TextBox CssClass="form-control" ID="tbImporte" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                                    </div>
                                    <label class="col-md-2 col-xs-12 control-label">PAGO CHOFER</label>
                                    <div class="col-md-4 col-xs-12">
                                        <asp:TextBox CssClass="form-control" ID="tbPagoChofer" runat="server"></asp:TextBox>
                                    </div>
                                </div>
                                <div class="form-group">
                                    <div class="col-md-12 col-xs-12 pull-right">
                                        <asp:Button ID="btnRetroceder" runat="Server" CssClass="btn btn-info col-md-6" Text="RETROCEDER" />
                                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary col-md-6" Text="GRABAR" Visible="true" />
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div id="divEnvios" runat="server" class="col-md-12">
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">SEC</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center; width: 80px;">FACTURA</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: left;">RECIBE</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: right;">IMPORTE</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">PEND.</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rpt_EnviosSel">
                                        <ItemTemplate>
                                            <tr style="font-size: 12px; font-family: calibri;">
                                                <td style="text-align: center;">
                                                    <asp:Label ID="lblSec" runat="server" Text='<%# Eval("Sec")%>'></asp:Label></td>
                                                <td style="text-align: center;">
                                                    <asp:Label ID="lblIdFactura" runat="server" Text='<%# Eval("IdFactura")%>' Visible="false"></asp:Label>
                                                    <asp:Label ID="lblNumFactura" runat="server" Text='<%# Eval("NumFactura", "{0:D6}")%>'></asp:Label></td>
                                                <td style="text-align: left;">
                                                    <asp:Label ID="lblQuienRecibe" runat="server" Text='<%# Eval("QuienRecibe")%>'></asp:Label></td>
                                                <td style="text-align: right;">
                                                    <asp:Label ID="lblImporte" runat="server" Text='<%# Eval("Importe", "{0:c}")%>'></asp:Label></td>
                                                <td style="text-align: center;">
                                                    <%# IIf(CBool(Eval("Pagado")), "", "PEND.")%></td>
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
