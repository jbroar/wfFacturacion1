<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_CobroRodajes.aspx.vb" Inherits="wfFacturacion.fc_CobroRodajes" %>

<%@ Register Assembly="Microsoft.ReportViewer.WebForms, Version=15.0.0.0, Culture=neutral, PublicKeyToken=89845dcd8080cc91" Namespace="Microsoft.Reporting.WebForms" TagPrefix="rsweb" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>RODAJES PENDIENTES</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnSalir" runat="server" CssClass="btn btn-default" Text="SALIR" />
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
                <div id="divFichas" runat="server" class="col-md-12">
                    <div class="table-responsive">
                        <table class="table datatable" data-order='[[0,"asc"]]'>
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">FICHA</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: left;">SOCIO</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: right;">FACTURAS</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: right;">IMPORTE</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: right;"></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rpt_Deudas">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("IdFicha")%></td>
                                            <td style="text-align: left;"><%# Eval("Socio")%></td>
                                            <td style="text-align: right;"><%# Eval("Facturas")%></td>
                                            <td style="text-align: right;"><%# Eval("Importe", "{0:c}")%></td>
                                            <td style="text-align: center;">
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdFicha").ToString %>'><i class="btn btn btn-success btn-sm">EDITAR</i></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div id="divSocioFicha" runat="server" class="col-md-12" visible="false">
                    <h3 style="text-align: center">RECIBO DE COBROS</h3>
                    <div class="panel panel-default">
                        <div class="col-md-12">
                            <div class="col-md-6">
                                <div class="form-group">
                                    <label class="col-md-2 col-xs-12 control-label">RECIBO</label>
                                    <div class="col-md-4 col-xs-12">
                                        <asp:TextBox CssClass="form-control" ID="tbRecibo" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                                    </div>
                                    <label class="col-md-2 col-xs-12 control-label">FECHA</label>
                                    <div class="col-md-4 col-xs-12">
                                        <asp:TextBox CssClass="form-control" ID="tbFecha" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label class="col-md-2 col-xs-12 control-label">FICHA</label>
                                    <div class="col-md-4 col-xs-12">
                                        <asp:TextBox CssClass="form-control" ID="tbFicha" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                                    </div>
                                    <label class="col-md-2 col-xs-12 control-label">CHOFER</label>
                                    <div class="col-md-4 col-xs-12">
                                        <asp:TextBox CssClass="form-control" ID="tbChofer" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-6"></div>
                        </div>
                        <div class="col-md-12">
                            <div class="col-md-6">
                                <div class="form-group">
                                    <label class="col-md-2 col-xs-12 control-label">SOCIO</label>
                                    <div class="col-md-10 col-xs-12">
                                        <asp:TextBox CssClass="form-control" ID="tbSocio" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="form-group">
                                    <label class="col-md-2 col-xs-12 control-label">IMPORTE</label>
                                    <div class="col-md-4 col-xs-12">
                                        <asp:TextBox CssClass="form-control text-right" ID="tbImporte" runat="server" ForeColor="Black"></asp:TextBox>
                                    </div>
                                    <div class="col-md-6 col-xs-12 pull-right">
                                        <asp:Button ID="btnRetroceder" runat="Server" CssClass="btn btn-info col-md-6" Text="RETROCEDER" />
                                        <asp:Button ID="btnSeleccionar" runat="Server" CssClass="btn btn-info col-md-6" Text="SELECCIONAR" />
                                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary col-md-6" Text="IMPRIMIR" Visible="false" />
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div id="divFormulario" runat="server" class="col-md-12" visible="false">
                    <div id="divDeudas" runat="server" visible="false">
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">FACTURA</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">TIPO</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">FECHA</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: left;">CHOFER</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: right;">IMPORTE</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: right;">COBRADO</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: right;">PENDIENTE</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: right;">CHK</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rpt_Facturas">
                                        <ItemTemplate>
                                            <tr style="font-size: 12px; font-family: calibri;">
                                                <td style="text-align: center;">
                                                    <asp:Label ID="lblIdFactura" runat="server" Text='<%# Eval("IdFactura", "{0:D6}")%>'></asp:Label></td>
                                                <td style="text-align: center;">
                                                    <asp:HiddenField ID="hfTipFactura" runat="server" Value='<%# Eval("TipFactura")%>' />
                                                    <asp:Label ID="lblTipFactura" runat="server" Text='<%# Eval("DescTipFactura")%>'></asp:Label></td>
                                                <td style="text-align: center;">
                                                    <asp:Label ID="lblFecFactura" runat="server" Text='<%# Eval("FecFactura", "{0:dd/MM/yyyy}")%>'></asp:Label></td>
                                                <td style="text-align: left;">
                                                    <asp:Label ID="lblChofer" runat="server" Text='<%# Eval("Chofer")%>'></asp:Label></td>
                                                <td style="text-align: right;">
                                                    <asp:Label ID="lblImporte" runat="server" Text='<%# Eval("Importe", "{0:c}")%>'></asp:Label></td>
                                                <td style="text-align: right;">
                                                    <asp:Label ID="lblCobrado" runat="server" Text='<%# Eval("Cobrado", "{0:c}")%>'></asp:Label></td>
                                                <td style="text-align: right;">
                                                    <asp:Label ID="lblPendiente" runat="server" Text='<%# Eval("Pendiente", "{0:c}")%>'></asp:Label></td>
                                                <td style="text-align: right;">
                                                    <asp:CheckBox ID="CheckBox1" runat="server" /></td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <div id="divCobros" runat="server" class="col-md-12" visible="false">
                        <div class="col-md-12">
                            <div class="form-group col-md-12 col-xs-12">
                                <div class="table-responsive">
                                    <table class="table">
                                        <thead>
                                            <tr>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">SEC</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">FACTURA</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">TIPO</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">FECHA</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">CHOFER</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: right;">PENDIENTE</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater runat="server" ID="rpt_FacturaCobro">
                                                <ItemTemplate>
                                                    <tr style="font-size: 12px; font-family: calibri;">
                                                        <td style="text-align: center;">
                                                            <asp:Label ID="lblSec" runat="server" Text='<%# Eval("Sec")%>'></asp:Label></td>
                                                        <td style="text-align: center;">
                                                            <asp:Label ID="lblIdFactura" runat="server" Text='<%# Eval("IdFactura", "{0:D6}")%>'></asp:Label></td>
                                                        <td style="text-align: center;">
                                                            <asp:HiddenField ID="hfTipFactura" runat="server" Value='<%# Eval("TipFactura")%>' />
                                                            <asp:Label ID="lblTipFactura" runat="server" Text='<%# Eval("DescTipFactura")%>'></asp:Label></td>
                                                        <td style="text-align: center;">
                                                            <asp:Label ID="lblFecFactura" runat="server" Text='<%# Eval("FecFactura", "{0:dd/MM/yyyy}")%>'></asp:Label></td>
                                                        <td style="text-align: center;">
                                                            <asp:Label ID="lblChofer" runat="server" Text='<%# Eval("Chofer")%>'></asp:Label></td>
                                                        <td style="text-align: right;">
                                                            <asp:Label ID="lblPendiente" runat="server" Text='<%# Eval("Pendiente", "{0:c}")%>'></asp:Label></td>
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
        </div>

        <div id="divImprimir" runat="server" class="col-md-12" visible="false">
            <rsweb:ReportViewer ID="ReportViewer1"
                runat="server"
                Width="100%"
                Height="100%"
                SizeToReportContent="True">
            </rsweb:ReportViewer>
        </div>

    </div>
</asp:Content>

