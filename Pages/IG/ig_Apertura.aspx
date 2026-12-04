<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_Apertura.aspx.vb" Inherits="wfFacturacion.ig_Apertura" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <br />
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>ASIENTO DE APERTURA</b></h2>
            </div>
            <div class="pull-right col-md-6">
                <div class="pull-right">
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
                <div class="col-md-12">
                    <p style="font-size: 12px;">
                        Lleva a libros los <b>saldos iniciales</b> de las cuentas bancarias y cajas que tienen cuenta contable:
                        debita cada una por su saldo inicial y acredita la cuenta de capital elegida. Se genera un comprobante por moneda.
                    </p>
                </div>
                <div class="col-md-12" style="margin-bottom: 10px;">
                    <div class="col-md-2">
                        <label style="font-size: 11px; font-family: Calibri;">MONEDA</label>
                        <asp:DropDownList ID="ddlMoneda" runat="server" CssClass="form-control" AutoPostBack="true">
                            <asp:ListItem Value="DOP" Text="DOP"></asp:ListItem>
                            <asp:ListItem Value="USD" Text="USD"></asp:ListItem>
                            <asp:ListItem Value="EUR" Text="EUR"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="col-md-2">
                        <label style="font-size: 11px; font-family: Calibri;">FECHA DEL ASIENTO</label>
                        <asp:TextBox CssClass="form-control" ID="tbFecha" runat="server" TextMode="Date"></asp:TextBox>
                    </div>
                    <div class="col-md-5">
                        <label style="font-size: 11px; font-family: Calibri;">CUENTA DE CAPITAL (CONTRAPARTIDA)</label>
                        <asp:DropDownList ID="ddlCapital" runat="server" CssClass="form-control"></asp:DropDownList>
                    </div>
                    <div class="col-md-3">
                        <label style="font-size: 11px; font-family: Calibri;">&nbsp;</label><br />
                        <asp:Button ID="btnGenerar" runat="server" CssClass="btn btn-primary" Text="GENERAR ASIENTO" OnClientClick="return confirm('Generar el asiento de apertura con los saldos pendientes de esta moneda?');" />
                    </div>
                </div>

                <div class="col-md-12">
                    <h4><b>Saldos iniciales pendientes</b></h4>
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ORIGEN</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">DESCRIPCION</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">CUENTA CONTABLE</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">SALDO INICIAL</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptPendientes">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;<%# If(CBool(Eval("Incluible")), "", " color: #c0392b;") %>">
                                            <td style="text-align: center;"><%# Eval("Origen")%></td>
                                            <td style="text-align: left;"><%# Eval("Descripcion")%></td>
                                            <td style="text-align: left;"><%# If(CBool(Eval("Incluible")), Eval("CuentaContable"), "SIN CUENTA CONTABLE (no se incluye)")%></td>
                                            <td style="text-align: right;"><%# Eval("SaldoInicial", "{0:N2}")%></td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                                <tr style="font-size: 12px; font-family: calibri; font-weight: bold; border-top: 2px solid #008080;">
                                    <td colspan="3" style="text-align: right;">TOTAL A LLEVAR AL ASIENTO</td>
                                    <td style="text-align: right;"><asp:Label ID="lblTotal" runat="server"></asp:Label></td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                    <p style="font-size: 10px; color: #666;">
                        El comprobante no maneja moneda: genere un asiento por cada moneda y tenga presente que la contabilidad suma los importes tal cual (sin conversion).
                    </p>
                </div>

                <div class="col-md-12">
                    <h4><b>Asientos de apertura generados</b></h4>
                    <div class="col-md-6" style="margin-bottom: 10px;">
                        <asp:TextBox CssClass="form-control" ID="tbMotivo" runat="server" MaxLength="500" placeholder="Motivo (obligatorio para anular un asiento)"></asp:TextBox>
                    </div>
                    <div class="table-responsive" style="clear: both;">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">COMPROB.</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">CONCEPTO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">TOTAL</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptHistorial">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("Numero")%></td>
                                            <td style="text-align: center;"><%# Eval("Fecha", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: left;"><%# Eval("Concepto")%></td>
                                            <td style="text-align: right;"><%# Eval("TotalDebito", "{0:N2}")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkAnular" CommandName="anular" CommandArgument='<%# Eval("IdComprobante").ToString %>' Visible='<%# Eval("Estado").ToString().Trim() = "A" %>' OnClientClick="return confirm('Anular este asiento de apertura? Los saldos iniciales quedaran pendientes de nuevo.');"><i class="btn btn-danger btn-sm">ANULAR</i></asp:LinkButton>
                                            </td>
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

</asp:Content>
