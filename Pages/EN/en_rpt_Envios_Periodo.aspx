<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Envios.master" AutoEventWireup="false" Inherits="wfFacturacion.en_rpt_Envios_Periodo" Codebehind="en_rpt_Envios_Periodo.aspx.vb" %>
<%@ Register Src="~/UserControl/fc/uc_Agencias.ascx" TagPrefix="uc1" TagName="uc_Agencias" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <h3><b>ENVIOS POR PERIODO</b></h3>
        </div>

        <div class="col-md-12">
            <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
                <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
                <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
            </asp:Panel>
        </div>

        <div id="divFormulario" runat="server" class="col-md-12">
            <div class="form-group">
                <label style="font-size: 11px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">AGENCIA</label>
                <div class="col-md-3 col-xs-12">
                    <uc1:uc_Agencias runat="server" ID="uc_Agencias" />
                </div>
            </div>
            <div class="form-group">
                <label style="font-size: 11px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">FECHA INICIO</label>
                <div class="col-md-3 col-xs-12">
                    <asp:TextBox ID="tbFecIni" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                </div>
            </div>
            <div class="form-group">
                <label style="font-size: 11px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">FECHA FINAL</label>
                <div class="col-md-3 col-xs-12">
                    <asp:TextBox ID="tbFecFin" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                </div>
            </div>
            <div class="form-group">
                <div class="col-md-12">
                    <asp:Button ID="btnProcesar" runat="server" CssClass="btn btn-primary" Text="Procesar" />
                </div>
            </div>
        </div>

        <div id="divReporte" runat="server" class="col-md-12" visible="false">
            <div style="background-color: #FFFFFF; padding: 10px;">
                <h4 style="text-align: center;">
                    <asp:Label ID="lblCabecera" runat="server"></asp:Label></h4>

                <h4>OFICINA ORIGEN - ENVIOS REGISTRADOS</h4>
                <div class="table-responsive">
                    <table class="table" style="white-space: nowrap;">
                        <thead>
                            <tr>
                                <th style="font-size: 12px; font-family: calibri; text-align: center; width: 80px;">FACTURA</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: left;">ENVIA</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: left;">RECIBE</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: right;">IMPORTE</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: right;">COBRADO</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: right;">PENDIENTE</th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater runat="server" ID="rpt_Origen">
                                <ItemTemplate>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <td style="text-align: center;"><%# Eval("NumFactura")%></td>
                                        <td style="text-align: center;"><%# Eval("Fecha", "{0:dd/MM/yyyy}")%></td>
                                        <td style="text-align: left;"><%# Eval("QuienEnvia")%></td>
                                        <td style="text-align: left;"><%# Eval("QuienRecibe")%></td>
                                        <td style="text-align: right;"><%# Eval("Importe", "{0:n2}")%></td>
                                        <td style="text-align: right;"><%# Eval("Cobrado", "{0:n2}")%></td>
                                        <td style="text-align: right;"><%# Eval("Pendiente", "{0:n2}")%></td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                            <tr style="font-size: 12px; font-family: calibri; font-weight: bold; border-top: 2px solid #222;">
                                <td colspan="4" style="text-align: right;">TOTAL ORIGEN</td>
                                <td style="text-align: right;">
                                    <asp:Label ID="lblOrigenImporte" runat="server"></asp:Label></td>
                                <td style="text-align: right;">
                                    <asp:Label ID="lblOrigenCobrado" runat="server"></asp:Label></td>
                                <td style="text-align: right;">
                                    <asp:Label ID="lblOrigenPendiente" runat="server"></asp:Label></td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <h4>OFICINA DESTINO - ENTREGAS Y PENDIENTES DE COBRO</h4>
                <div class="table-responsive">
                    <table class="table" style="white-space: nowrap;">
                        <thead>
                            <tr>
                                <th style="font-size: 12px; font-family: calibri; text-align: left;">CONCEPTO</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: center; width: 80px;">FACTURA</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: left;">ENVIA</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: left;">RECIBE</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: right;">IMPORTE</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: right;">COBRADO</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: right;">PENDIENTE</th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater runat="server" ID="rpt_Destino">
                                <ItemTemplate>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <td style="text-align: left;"><%# Eval("Concepto")%></td>
                                        <td style="text-align: center;"><%# Eval("NumFactura")%></td>
                                        <td style="text-align: center;"><%# Eval("Fecha", "{0:dd/MM/yyyy}")%></td>
                                        <td style="text-align: left;"><%# Eval("QuienEnvia")%></td>
                                        <td style="text-align: left;"><%# Eval("QuienRecibe")%></td>
                                        <td style="text-align: right;"><%# Eval("Importe", "{0:n2}")%></td>
                                        <td style="text-align: right;"><%# Eval("Cobrado", "{0:n2}")%></td>
                                        <td style="text-align: right;"><%# Eval("Pendiente", "{0:n2}")%></td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                            <tr style="font-size: 12px; font-family: calibri; font-weight: bold; border-top: 2px solid #222;">
                                <td colspan="5" style="text-align: right;">TOTAL DESTINO</td>
                                <td style="text-align: right;">
                                    <asp:Label ID="lblDestinoImporte" runat="server"></asp:Label></td>
                                <td style="text-align: right;">
                                    <asp:Label ID="lblDestinoCobrado" runat="server"></asp:Label></td>
                                <td style="text-align: right;">
                                    <asp:Label ID="lblDestinoPendiente" runat="server"></asp:Label></td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <h4 style="text-align: right;">TOTAL COBRADO:
                    <asp:Label ID="lblTotalCobrado" runat="server"></asp:Label>
                    &nbsp;&nbsp; TOTAL PENDIENTE:
                    <asp:Label ID="lblTotalPendiente" runat="server"></asp:Label></h4>
            </div>
            <div class="form-group">
                <div class="col-md-12">
                    <asp:Button ID="btnRegresar" runat="server" CssClass="btn btn-default" Text="Regresar" CausesValidation="false" />
                    <button type="button" class="btn btn-info" onclick="window.print();">Imprimir</button>
                </div>
            </div>
        </div>
    </div>

</asp:Content>
