<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_Partes.aspx.vb" Inherits="wfFacturacion.fc_Partes" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">
<a href="fc_Partes.aspx">fc_Partes.aspx</a>
    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>REGISTRO DE PARTES</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnActivar"   runat="server" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                        <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                        <asp:Button ID="btnCrear"     runat="server" CssClass="btn btn-default" Text="CREAR" Visible="true" />
                        <asp:Button ID="btnListar"    runat="server" CssClass="btn btn-default" Text="RETORNAR" Visible="true" />
                        <asp:Button ID="btnEditar"    runat="server" CssClass="btn btn-default" Text="EDITAR" Visible="false" />
                        <asp:Button ID="btnGuardar"   runat="server" CssClass="btn btn-primary" Text="GUARDAR" Visible="false" />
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
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">PARTE</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">DESCRIPCION</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">MEDIDA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">PRECIO.COMPRA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">PRECIO.VENTA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">CANT.MINIMA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">CANT.REORDEN</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">CANT.EXISTENTE</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rpt_Partes">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("IdParte")%></td>
                                            <td style="text-align: left;"><%# Eval("Descripcion")%></td>
                                            <td style="text-align: left;"><%# Eval("DescCodigo")%></td>
                                            <td style="text-align: right;"><%# Eval("PrecioCompra")%></td>
                                            <td style="text-align: right;"><%# Eval("PrecioVenta")%></td>
                                            <td style="text-align: right;"><%# Eval("CantMinima")%></td>
                                            <td style="text-align: right;"><%# Eval("CantReorden")%></td>
                                            <td style="text-align: right;"><%# Eval("CantExistente")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdParte").ToString %>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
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
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">PARTE</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbIdParte" runat="server" ForeColor="Blue"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <b><asp:Label CssClass="form-control" ID="lblEstado" runat="server" ForeColor="Blue"></asp:Label></b>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">DESCRIPCION</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbDescripcion" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">TIPMEDIDA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbTipMedida" runat="server"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">PRECIOCOMPRA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbPrecioCompra" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">PRECIOVENTA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbPrecioVenta" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CANTMINIMA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbCantMinima" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CANTREORDEN</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbCantReorden" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CANTEXISTENTE</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbCantExistente" runat="server"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

    </div>
</asp:Content>
