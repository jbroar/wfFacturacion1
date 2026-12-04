<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_Transferencias.aspx.vb" Inherits="wfFacturacion.fc_Transferencias" %>

<%@ Register Src="~/UserControl/FC/uc_Fichas.ascx" TagPrefix="uc1" TagName="uc_Fichas" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <div class="col-md-12">
            <div class="col-md-7">
                <h3><b>TRANSFERENCIAS</b></h3>
            </div>
            <div class="col-md-5">
                <div class="form-group pull-right">
                    <label style="font-size:11px; font-family:Calibri;" class="col-md-4 col-xs-12 control-label">FECHA</label>
                    <div class="col-md-8 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbFecha" TextMode="Date" runat="server"></asp:TextBox>
                    </div>
                </div>
            </div>
        </div>
        <div id="divListado" runat="server" class="col-md-12">
            <div class="col-md-6">
                <h3><b>ORIGEN</b></h3>
                <div class="form-group">
                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">FICHA</label>
                    <div class="col-md-8 col-xs-12">
                        <uc1:uc_Fichas runat="server" ID="uc_Fichas" />
                    </div>
                    <asp:Button ID="btnSocioOrigen" runat="server" CssClass="col-md-2 col-xs-12 btn btn-success" Text="Buscar..." />
                </div>
                <div class="form-group">
                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">COMENTARIO</label>
                    <div class="col-md-10 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbComentario" runat="server" TextMode="MultiLine" Height="50px"></asp:TextBox>
                    </div>
                </div>
            </div>
            <div class="col-md-6">
                <h3><b>DESTINO</b></h3>
                <div class="form-group">
                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">FICHA</label>
                    <div class="col-md-8 col-xs-12">
                        <uc1:uc_Fichas runat="server" ID="uc_Fichas1" />
                    </div>
                    <asp:Button ID="btnSocioDestino" runat="server" CssClass="col-md-2 col-xs-12 btn btn-success" Text="Buscar..." />
                </div>
            </div>
        </div>
        <div id="divTablas" runat="server" class="col-md-12">
            <div class="col-md-6">
                <div class="panel panel-primary" style="border: thin solid #008080">
                    <div class="panel-body">
                        <table class="table datatable">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">FACTURA</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">FECHA</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: left;">CHOFER</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">ORIGEN</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">IMPORTE</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">TRANSF</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptOrigen">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("IdFactura")%></td>
                                            <td style="text-align: center;"><%# Eval("FecFactura", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: left;"><%# Eval("Chofer")%></td>
                                            <td style="text-align: center;"><%# Eval("IdFichaOrigen")%></td>
                                            <td style="text-align: center;"><%# Eval("Importe")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("idFactura").ToString + "," + Eval("FecFactura").ToString %>'><i class="fa fa-forward"></i></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
            <div class="col-md-6">
                <div class="panel panel-primary" style="border: thin solid #008080">
                    <div class="panel-body">
                        <table class="table datatable">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">FACTURA</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">FECHA</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: left;">CHOFER</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">ORIGEN</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">IMPORTE</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptDestino">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("IdFactura")%></td>
                                            <td style="text-align: center;"><%# Eval("FecFactura", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: left;"><%# Eval("Chofer")%></td>
                                            <td style="text-align: center;"><%# Eval("IdFichaOrigen")%></td>
                                            <td style="text-align: center;"><%# Eval("Importe")%></td>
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

    <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
        <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
        <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
    </asp:Panel>

</asp:Content>
