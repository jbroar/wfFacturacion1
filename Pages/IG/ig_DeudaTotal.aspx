<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_DeudaTotal.aspx.vb" Inherits="wfFacturacion.ig_DeudaTotal" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">
    <div class="row">
        <div class="col-md-12">
            <div class="col-md-12">
                <div class="col-md-6">
                    <h2><b>DEUDAS CLIENTE</b></h2>
                </div>
                <div id="divBotones" runat="server" class="pull-right col-md-6">
                    <div class="pull-right">
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="LISTAR" />
                        <asp:Button ID="btnSalir" runat="server" CssClass="btn btn-default" Text="SALIR" />
                    </div>
                </div>
            </div>
            <div class="panel panel-primary" style="border: thin solid #008080">
                <div class="panel-body">
                    <div class="col-md-6">
                        <div class="col-md-12">
                            <asp:Panel runat="server" ID="pnlL_Maestros">
                                <br /><br />
                                <div class="col-md-12">
                                    <div class="table-responsive">
                                        <table class="table datatable">
                                            <thead>
                                                <tr>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">ID</th>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: left;">CLIENTE</th>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: left;">IMPORTE</th>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">OPCIONES</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <asp:Repeater runat="server" ID="rptDeudaTotal">
                                                    <ItemTemplate>
                                                        <tr style="font-size: 12px; font-family: calibri;">
                                                            <td style="text-align: center;"><%# Eval("id")%></td>
                                                            <td style="text-align: left;"><%# Eval("cliente")%></td>
                                                            <td style="text-align: right;"><%# Eval("importe", "{0:c}")%></td>
                                                            <td>
                                                                <asp:LinkButton runat="server" ID="lnkDetalle" CommandName="lista" CommandArgument='<%# Eval("Id").ToString + "," + Eval("cliente").ToString %>'><i class="btn btn-warning">Detalle</i></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                    </ItemTemplate>
                                                </asp:Repeater>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </asp:Panel>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <br /><br />
                        <h2><b><asp:Label ID="lblcliente" runat="server" Text=""></asp:Label></b></h2>
                        <br />
                        <div class="col-md-12">
                            <asp:Panel runat="server" ID="pnlL_Detalles" Visible="false">
                                <div class="table-responsive">
                                    <table class="table datatable">
                                        <thead>
                                            <tr>
                                                <th style="font-size: 12px; font-family: calibri;text-align: right;">FICHA</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">APLIACION</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: left;">ORIGEN</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: right;">IMPORTE</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater runat="server" ID="rptDeudaDetallda">
                                                <ItemTemplate>
                                                    <tr style="font-size: 12px; font-family: calibri;">
                                                        <td style="text-align: right;"><%# Eval("ficha")%></td>
                                                        <td style="text-align: center;"><%# Eval("aplicacion")%></td>
                                                        <td style="text-align: left;"><%# Eval("origen")%></td>
                                                        <td style="text-align: right;"><%# Eval("importe", "{0:c}")%></td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                        </tbody>
                                    </table>
                                </div>
                            </asp:Panel>
                        </div>
                    </div>
                </div>
            </div>
            <div>
                <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
                    <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
                    <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
                </asp:Panel>
            </div>
        </div>
    </div>
</asp:Content>
