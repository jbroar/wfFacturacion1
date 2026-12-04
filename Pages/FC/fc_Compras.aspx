<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_Compras.aspx.vb" Inherits="wfFacturacion.fc_Compras" %>

<%@ Register Src="~/UserControl/FC/uc_Partes.ascx" TagPrefix="uc1" TagName="uc_Partes" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>REGISTRO COMPRAS</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnActivar" runat="server" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                        <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                        <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-default" Text="CREAR" Visible="true" />
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" Visible="true" />
                        <asp:Button ID="btnEditar" runat="server" CssClass="btn btn-default" Text="EDITAR" Visible="false" />
                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="GUARDAR" Visible="false" />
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
                    <div class="table-responsive">
                        <table class="table datatable">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">COMPRA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">FACTURA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA FACT</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">SUPLIDOR</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">PARTE</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">CANTIDAD</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">PRECIO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">IMPORTE</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">OPC</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rpt_Compras">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("IdCompra")%></td>
                                            <td style="text-align: center;"><%# Eval("FecCompra", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: center;"><%# Eval("IdFactura")%></td>
                                            <td style="text-align: center;"><%# Eval("FecFactura", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: center;"><%# Eval("Suplidor")%></td>
                                            <td style="text-align: center;"><%# Eval("Descripcion")%></td>
                                            <td style="text-align: center;"><%# Eval("Cantidad")%></td>
                                            <td style="text-align: center;"><%# Eval("PrecioCompra")%></td>
                                            <td style="text-align: center;"><%# Eval("Importe")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdCompra").ToString + "," + Eval("FecCompra").ToString%>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false">

                    <div class="col-md-6">

                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">IdCompra</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbIdCompra" runat="server" ForeColor="Blue"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <b><asp:Label CssClass="form-control" ID="lblEstado" runat="server" ForeColor="Blue"></asp:Label></b>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">FECHA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbFecCompra" TextMode="Date" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">FACTURA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbIdFactura" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">FECHA FACT</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbFecFactura" TextMode="Date" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">SUPLIDOR</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbSuplidor" runat="server"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">PARTE</label>
                            <div class="col-md-9 col-xs-12">
                                <uc1:uc_Partes runat="server" ID="uc_Partes" />
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">CANTIDAD</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbCantidad" AutoPostBack="true" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">PRECIO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbPrecioCompra" AutoPostBack="true" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">IMPORTE</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbImporte" runat="server"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                </div>
            </div>
        </div>

    </div>

</asp:Content>
