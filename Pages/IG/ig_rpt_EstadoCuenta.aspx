<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_rpt_EstadoCuenta.aspx.vb" Inherits="wfFacturacion.ig_rpt_EstadoCuenta" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <br />
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>ESTADO DE CUENTA BANCARIA</b></h2>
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
                    <div class="col-md-5">
                        <label style="font-size: 11px; font-family: Calibri;">CUENTA</label>
                        <asp:DropDownList ID="ddlCuenta" runat="server" CssClass="form-control"></asp:DropDownList>
                    </div>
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
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">TIPO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">REFERENCIA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">CONCEPTO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">ENTRADAS</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">SALIDAS</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">SALDO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">CONC.</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptMov">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;<%# If(CInt(Eval("Orden")) = 0, " font-weight: bold; background-color: #eef6f6;", "") %>">
                                            <td style="text-align: center;"><%# Eval("Fecha", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: center;"><%# Eval("DescTipo")%></td>
                                            <td style="text-align: center;"><%# Eval("NumeroReferencia")%></td>
                                            <td style="text-align: left;"><%# Eval("Concepto")%></td>
                                            <td style="text-align: right;"><%# If(CDec(Eval("Entrada")) = 0, "", CDec(Eval("Entrada")).ToString("N2"))%></td>
                                            <td style="text-align: right;"><%# If(CDec(Eval("Salida")) = 0, "", CDec(Eval("Salida")).ToString("N2"))%></td>
                                            <td style="text-align: right;"><%# Eval("Saldo", "{0:N2}")%></td>
                                            <td style="text-align: center;"><%# If(CBool(Eval("Conciliado")), "Si", "")%></td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                                <tr style="font-size: 12px; font-family: calibri; font-weight: bold; border-top: 2px solid #008080;">
                                    <td colspan="4" style="text-align: right;">TOTALES / SALDO FINAL</td>
                                    <td style="text-align: right;"><asp:Label ID="lblEntradas" runat="server"></asp:Label></td>
                                    <td style="text-align: right;"><asp:Label ID="lblSalidas" runat="server"></asp:Label></td>
                                    <td style="text-align: right;"><asp:Label ID="lblSaldoFinal" runat="server"></asp:Label></td>
                                    <td></td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>

</asp:Content>
