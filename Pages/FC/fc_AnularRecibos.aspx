<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_AnularRecibos.aspx.vb" Inherits="wfFacturacion.fc_AnularRecibos" %>


<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <br />
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>ANULACION DE RECIBO</b></h2>
            </div>
            <div class="col-md-6">
                <div class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" Visible="true" />
                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="ANULAR" Visible="true" />
                    </div>
                </div>
            </div>
        </div>

        <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
            <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
            <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
        </asp:Panel>

        <div class="panel panel-primary" style="border: thin solid #008080">
            <div class="panel-body">
                <div id="divListado" runat="server" class="col-md-12">
                    <div class="panel panel-default">
                        <table class="table datatable">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri;text-align: left;">SOCIO</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">FICHA</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">RECIBO</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">FECHA</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: right;">IMPORTE</th>
                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rpt_Recibos">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: left;"><%# Eval("Nombre")%></td>
                                            <td style="text-align: center;"><%# Eval("IdFicha")%></td>
                                            <td style="text-align: center;"><%# Eval("IdRecibo")%></td>
                                            <td style="text-align: center;"><%# Eval("FecRecibo", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: right;"><%# Eval("Importe", "{0:c}")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdRecibo").ToString + "," + Eval("FecRecibo").ToString %>'><i class="btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div id="divFormulario" runat="server" style="font-size: 12px; font-family: Calibri;" class="col-md-12" visible="false">
                    <div class="col-md-12">
                        <div class="col-md-6">

                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">RECIBO</label>
                                <div class="col-md-3 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbIdRecibo" runat="server" ForeColor="Blue"></asp:TextBox>
                                </div>
                                <label class="col-md-2 col-xs-12 control-label">FECHA</label>
                                <div class="col-md-3 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbFecRecibo" runat="server"></asp:TextBox>
                                </div>
                                <div class="col-md-2">
                                    <b><asp:Label CssClass="form-control" ID="lblEstado" runat="server" ForeColor="Blue"></asp:Label></b>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">FICHA</label>
                                <div class="col-md-3 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbIdFicha" runat="server"></asp:TextBox>
                                </div>
                                <label class="col-md-2 col-xs-12 control-label">SOCIO</label>
                                <div class="col-md-5 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbNombre" runat="server"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">IMPORTE</label>
                                <div class="col-md-3 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbImporte" runat="server"></asp:TextBox>
                                </div>
                            </div>

                            <div class="form-group">
                                <div class="panel-body">
                                    <div class="table-responsive">
                                        <table class="table">
                                            <thead>
                                                <tr>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">SEQ</th>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">FACTURA</th>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">FECHA</th>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">TIPO FACT</th>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">IMPORTE</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <asp:Repeater runat="server" ID="rpt_RecibosDetalle">
                                                    <ItemTemplate>
                                                        <tr style="font-size: 12px; font-family: calibri;">
                                                            <td style="text-align: center;"><%# Eval("Seq")%></td>
                                                            <td style="text-align: center;"><%# Eval("IdFactura")%></td>
                                                            <td style="text-align: center;"><%# Eval("FecFactura", "{0:dd/MM/yyyy}")%></td>
                                                            <td style="text-align: center;"><%# Eval("Descripcion")%></td>
                                                            <td style="text-align: center;"><%# Eval("Cobrado", "{0:c}")%></td>
                                                        </tr>
                                                    </ItemTemplate>
                                                </asp:Repeater>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">MOTIVO</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbComentario" runat="server" TextMode="MultiLine" Height="200px"></asp:TextBox>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

            </div>
        </div>


    </div>

</asp:Content>

