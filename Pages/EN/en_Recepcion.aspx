<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Envios.master" AutoEventWireup="false" Inherits="wfFacturacion.en_Recepcion" Codebehind="en_Recepcion.aspx.vb" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>RECEPCION DE ENVIOS</b></h2>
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
                    <h4>ENVIOS EN TRANSITO</h4>
                    <div class="table-responsive">
                        <table class="table datatable">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center; width: 80px;">RECIBO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">ORIGEN</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">FICHA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">CHOFER</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ENVIOS</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">IMPORTE</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;"></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rpt_Transito">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("NumEnvio")%></td>
                                            <td style="text-align: center;"><%# Eval("Fecha", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: left;"><%# Eval("DescAgenciaOrigen")%></td>
                                            <td style="text-align: left;"><%# Eval("IdFicha")%></td>
                                            <td style="text-align: left;"><%# Eval("Apodo")%></td>
                                            <td style="text-align: center;"><%# Eval("Cantidad")%></td>
                                            <td style="text-align: right;"><%# Eval("Importe", "{0:c}")%></td>
                                            <td style="text-align: right;">
                                                <asp:LinkButton ID="btnVer" runat="server" CssClass="btn btn-info btn-xs"
                                                    CommandName="Ver" CommandArgument='<%# Eval("IdEnvio")%>' Text="SELECCIONAR"></asp:LinkButton></td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div id="divFormulario" runat="server" class="col-md-12" visible="false">
                    <h3 style="text-align: center">DETALLE DEL ENVIO</h3>
                    <asp:HiddenField ID="hfIdEnvio" runat="server" />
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
                                    <label class="col-md-2 col-xs-12 control-label">ORIGEN</label>
                                    <div class="col-md-4 col-xs-12">
                                        <asp:TextBox CssClass="form-control" ID="tbOrigen" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                                    </div>
                                    <label class="col-md-2 col-xs-12 control-label">IMPORTE</label>
                                    <div class="col-md-4 col-xs-12">
                                        <asp:TextBox CssClass="form-control" ID="tbImporte" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="form-group">
                                    <div class="col-md-12 col-xs-12 pull-right">
                                        <asp:Button ID="btnRetroceder" runat="Server" CssClass="btn btn-info col-md-6" Text="RETROCEDER" />
                                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary col-md-6" Text="GRABAR" />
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
                                        <th style="font-size: 12px; font-family: calibri; text-align: center; width: 80px;">FACTURA</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: left;">ENVIA</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: left;">RECIBE</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: right;">IMPORTE</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">PAGADO</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rpt_Detalle">
                                        <ItemTemplate>
                                            <tr style="font-size: 12px; font-family: calibri;">
                                                <td style="text-align: center;"><%# Eval("NumFactura", "{0:D6}")%></td>
                                                <td style="text-align: center;"><%# Eval("FecFactura", "{0:dd/MM/yyyy}")%></td>
                                                <td style="text-align: left;"><%# Eval("QuienEnvia")%></td>
                                                <td style="text-align: left;"><%# Eval("QuienRecibe")%></td>
                                                <td style="text-align: right;"><%# Eval("Importe", "{0:c}")%></td>
                                                <td style="text-align: center;"><%# IIf(CBool(Eval("Pagado")), "PAGADO", "PENDIENTE")%></td>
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
