<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_rpt_Balanza.aspx.vb" Inherits="wfFacturacion.ig_rpt_Balanza" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <br />
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>BALANZA DE COMPROBACION</b></h2>
            </div>
            <div class="pull-right col-md-6">
                <div class="pull-right">
                    <asp:Button ID="btnExportar" runat="server" CssClass="btn btn-default" Text="EXPORTAR CSV" />
                    <button type="button" class="btn btn-default" onclick="window.print();">IMPRIMIR</button>
                    <asp:Button ID="btnSalir" runat="server" CssClass="btn btn-default" Text="SALIR" />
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
                <div class="col-md-12" style="margin-bottom: 10px;">
                    <div class="col-md-2">
                        <label style="font-size: 11px; font-family: Calibri;">DESDE</label>
                        <asp:TextBox CssClass="form-control" ID="tbDesde" runat="server" TextMode="Date"></asp:TextBox>
                    </div>
                    <div class="col-md-2">
                        <label style="font-size: 11px; font-family: Calibri;">HASTA</label>
                        <asp:TextBox CssClass="form-control" ID="tbHasta" runat="server" TextMode="Date"></asp:TextBox>
                    </div>
                    <div class="col-md-2">
                        <label style="font-size: 11px; font-family: Calibri;">&nbsp;</label><br />
                        <asp:Button ID="btnBuscar" runat="server" CssClass="btn btn-primary" Text="GENERAR" />
                    </div>
                </div>

                <div id="divResultado" runat="server" class="col-md-12" visible="false">
                    <h4><b><asp:Label ID="lblTitulo" runat="server"></asp:Label></b></h4>
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">CODIGO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">CUENTA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">TIPO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">SALDO ANTERIOR</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">DEBITOS</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">CREDITOS</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">SALDO FINAL</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptBalanza">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("Codigo")%></td>
                                            <td style="text-align: left;"><%# Eval("Nombre")%></td>
                                            <td style="text-align: center;"><%# Eval("TipoCuenta")%></td>
                                            <td style="text-align: right;"><%# Eval("SaldoAnterior", "{0:N2}")%></td>
                                            <td style="text-align: right;"><%# Eval("Debitos", "{0:N2}")%></td>
                                            <td style="text-align: right;"><%# Eval("Creditos", "{0:N2}")%></td>
                                            <td style="text-align: right;"><%# Eval("SaldoFinal", "{0:N2}")%></td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                                <tr style="font-size: 12px; font-family: calibri; font-weight: bold; border-top: 2px solid #008080;">
                                    <td colspan="4" style="text-align: right;">TOTALES DEL PERIODO</td>
                                    <td style="text-align: right;"><asp:Label ID="lblDebitos" runat="server"></asp:Label></td>
                                    <td style="text-align: right;"><asp:Label ID="lblCreditos" runat="server"></asp:Label></td>
                                    <td></td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                    <p style="font-size: 12px;"><asp:Label ID="lblCuadre" runat="server"></asp:Label></p>
                    <p style="font-size: 10px; color: #666;">
                        Naturaleza de saldos: Activo y Gasto = debitos - creditos; Pasivo, Capital e Ingreso = creditos - debitos.
                        Solo comprobantes vigentes. Los saldos iniciales de bancos y cajas no generan comprobante.
                    </p>
                </div>
            </div>
        </div>
    </div>

</asp:Content>
