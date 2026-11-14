<%@ Page Title="" Language="VB" EnableEventValidation="false" MasterPageFile="~/Site_Compras.master"        AutoEventWireup="false" CodeBehind="cm_Productos.aspx.vb" Inherits="wfFacturacion.cm_Productos" %>

<%@ Register Src="~/UserControl/FC/uc_CatProductos.ascx"    TagPrefix="uc1" TagName="uc_CatProductos" %>
<%@ Register Src="~/UserControl/FC/uc_MarcasProductos.ascx" TagPrefix="uc1" TagName="uc_MarcasProductos" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>REGISTRO DE PRODUCTOS</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnActivar"   runat="server" CssClass="btn btn-default" Text="ACTIVAR"   Visible="false" />
                        <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                        <asp:Button ID="btnCrear"     runat="server" CssClass="btn btn-default" Text="CREAR"     Visible="true" />
                        <asp:Button ID="btnListar"    runat="server" CssClass="btn btn-default" Text="RETORNAR"  Visible="true" />
                        <asp:Button ID="btnEditar"    runat="server" CssClass="btn btn-default" Text="EDITAR"    Visible="false" />
                        <asp:Button ID="btnGuardar"   runat="server" CssClass="btn btn-primary" Text="GUARDAR"   Visible="false" />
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

                <%-- LISTADO --%>
                <div id="divListado" runat="server" class="col-md-12">
                    <div class="table-responsive">
                        <table class="table datatable">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center; width: 40px;">ID</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left; width: 90px; white-space: nowrap;">CODIGO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">DESCRIPCION</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left; width: 170px; white-space: nowrap;">CATEGORIA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">MARCA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">MEDIDA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">P.COMPRA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">P.VENTA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">STOCK</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptProductos">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center; width: 40px;"><%# Eval("IdProducto")%></td>
                                            <td style="text-align: left; white-space: nowrap;"><%# Eval("Codigo")%></td>
                                            <td style="text-align: left;"><%# Eval("Descripcion")%></td>
                                            <td style="text-align: left; white-space: nowrap;"><%# Eval("DescCategoria")%></td>
                                            <td style="text-align: left;"><%# Eval("DescMarca")%></td>
                                            <td style="text-align: center;"><%# Eval("TipMedida")%></td>
                                            <td style="text-align: right;"><%# Eval("PrecioCompra", "{0:N2}")%></td>
                                            <td style="text-align: right;"><%# Eval("PrecioVenta", "{0:N2}")%></td>
                                            <td style="text-align: right; color: <%# If(CDbl(Eval("StockActual")) <= CDbl(Eval("StockMinimo")), "red", "inherit") %>;">
                                                <%# Eval("StockActual", "{0:N2}")%>
                                            </td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdProducto").ToString%>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>

                <%-- FORMULARIO --%>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false">

                    <div class="col-md-6">
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">ID</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbIdProducto" runat="server" ForeColor="Blue"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <b><asp:Label CssClass="form-control" ID="lblEstado" runat="server" ForeColor="Blue"></asp:Label></b>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CODIGO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbCodigo" runat="server" MaxLength="30"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">DESCRIPCION</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbDescripcion" runat="server" MaxLength="150"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CATEGORIA</label>
                            <div class="col-md-9 col-xs-12">
                                <uc1:uc_CatProductos runat="server" ID="uc_CatProductos" />
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">MARCA</label>
                            <div class="col-md-9 col-xs-12">
                                <uc1:uc_MarcasProductos runat="server" ID="uc_MarcasProductos" />
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">MEDIDA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbTipMedida" runat="server" MaxLength="10" placeholder="Ej: L, GL, UN, PAR"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="col-md-6">
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-4 col-xs-12 control-label">P.COMPRA</label>
                            <div class="col-md-8 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbPrecioCompra" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-4 col-xs-12 control-label">P.VENTA</label>
                            <div class="col-md-8 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbPrecioVenta" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-4 col-xs-12 control-label">ITBIS %</label>
                            <div class="col-md-8 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbITBIS" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-4 col-xs-12 control-label">STOCK MIN.</label>
                            <div class="col-md-8 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbStockMinimo" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-4 col-xs-12 control-label">STOCK REORD.</label>
                            <div class="col-md-8 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbStockReorden" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-4 col-xs-12 control-label">STOCK ACTUAL</label>
                            <div class="col-md-8 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbStockActual" runat="server" ReadOnly="true" BackColor="LightYellow"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                </div>

            </div>
        </div>

    </div>

</asp:Content>

