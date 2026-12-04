<%@ Page Title="Venta de Productos" Language="vb" AutoEventWireup="false" CodeBehind="cm_VentaProductos.aspx.vb" Inherits="wfFacturacion.cm_VentaProductos" MasterPageFile="~/Site_Compras.master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

<div class="panel panel-default">
    <div class="panel-heading">
        <h4 class="panel-title">Venta de Productos</h4>
    </div>
    <div class="panel-body">

        <%-- Botones --%>
        <div id="divBotones" runat="server" class="btn-toolbar" style="margin-bottom:10px">
            <asp:Button ID="btnCrear"      runat="server" Text="+ Nueva Venta"    CssClass="btn btn-primary" />
            <asp:Button ID="btnListar"     runat="server" Text="&#8592; Listado"  CssClass="btn btn-default" />
            <asp:Button ID="btnGuardar"    runat="server" Text="Guardar"           CssClass="btn btn-success" Visible="false" />
            <asp:Button ID="btnConfirmar"  runat="server" Text="&#10003; Confirmar Venta" CssClass="btn btn-info"
                OnClientClick="return confirm('¿Confirmar esta venta? Se descontará del inventario y no podrá revertirse.');" Visible="false" />
            <asp:Button ID="btnAnular"     runat="server" Text="Anular"            CssClass="btn btn-danger"
                OnClientClick="return confirm('¿Seguro que desea anular esta venta?');" Visible="false" />
        </div>

        <%-- Mensajes --%>
        <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-warning" style="margin-bottom:8px">
            <asp:Label ID="lblMensaje" runat="server" />
        </asp:Panel>

        <%-- LISTADO --%>
        <div id="divListado" runat="server">
            <asp:Repeater ID="rptVentas" runat="server">
                <HeaderTemplate>
                    <table class="table table-bordered table-condensed table-hover table-striped">
                        <thead>
                            <tr class="active">
                                <th>N° Venta</th>
                                <th>Fecha</th>
                                <th>Cliente</th>
                                <th class="text-right">Total</th>
                                <th class="text-center">Estado</th>
                                <th class="text-center">Opciones</th>
                            </tr>
                        </thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%# Eval("NumVenta") %></td>
                        <td><%# Eval("FecVenta", "{0:dd/MM/yyyy}")%></td>
                        <td><%# Eval("Cliente") %></td>
                        <td class="text-right"><%# CDec(Eval("Total")).ToString("N2") %></td>
                        <td class="text-center">
                            <%# If(Eval("Estado").ToString = "CONFIRMADA",
                                            "<span class=""label label-success"">CONFIRMADA</span>",
                                            If(Eval("Estado").ToString = "PENDIENTE",
                                               "<span class=""label label-warning"">PENDIENTE</span>",
                                               "<span class=""label label-danger"">ANULADA</span>")) %>
                        </td>
                        <td class="text-center" nowrap="nowrap">
                            <asp:LinkButton ID="lnkEditar" runat="server"
                                CommandName="editar"
                                CommandArgument='<%# Eval("IdVenta") %>'
                                CssClass="btn btn-xs btn-default">Ver</asp:LinkButton>
                            <asp:LinkButton ID="lnkConfirmar" runat="server"
                                CommandName="confirmar"
                                CommandArgument='<%# Eval("IdVenta") %>'
                                CssClass="btn btn-xs btn-info"
                                Visible='<%# Eval("Estado").ToString = "PENDIENTE" %>'
                                OnClientClick="return confirm('¿Confirmar venta? Se descontará el inventario.');">Confirmar</asp:LinkButton>
                            <asp:LinkButton ID="lnkAnular" runat="server"
                                CommandName="anular"
                                CommandArgument='<%# Eval("IdVenta") %>'
                                CssClass="btn btn-xs btn-danger"
                                Visible='<%# Eval("Estado").ToString = "PENDIENTE" %>'
                                OnClientClick="return confirm('¿Anular esta venta?');">Anular</asp:LinkButton>
                        </td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate>
                        </tbody>
                    </table>
                </FooterTemplate>
            </asp:Repeater>
        </div>

        <%-- FORMULARIO --%>
        <div id="divFormulario" runat="server" visible="false">

            <asp:TextBox ID="tbIdVenta" runat="server" style="display:none" Text="0" />

            <div class="row" style="margin-bottom:6px">
                <div class="col-xs-3">
                    <label>N° Venta</label>
                    <asp:TextBox ID="tbNumVenta" runat="server" CssClass="form-control input-sm"
                        ReadOnly="true" BackColor="LightYellow" />
                </div>
                <div class="col-xs-2">
                    <label>Estado</label><br />
                    <asp:Label ID="lblEstado" runat="server" style="font-size:14px;font-weight:bold" />
                </div>
                <div class="col-xs-3">
                    <label>Fecha <span style="color:red">*</span></label>
                    <asp:TextBox ID="tbFecVenta" runat="server" TextMode="Date" CssClass="form-control input-sm"
                        placeholder="dd/MM/yyyy" MaxLength="10" />
                </div>
            </div>

            <div class="row" style="margin-bottom:6px">
                <div class="col-xs-6">
                    <label>Cliente <span style="color:red">*</span></label>
                    <asp:TextBox ID="tbCliente" runat="server" CssClass="form-control input-sm"
                        MaxLength="150" placeholder="Nombre del cliente..." />
                </div>
                <div class="col-xs-6">
                    <label>Observación</label>
                    <asp:TextBox ID="tbObservacion" runat="server" CssClass="form-control input-sm" MaxLength="500" />
                </div>
            </div>

            <%-- Fila de agregar producto --%>
            <div id="divAgregar" runat="server" class="well well-sm" style="margin-bottom:8px">
                <div class="row">
                    <div class="col-xs-4">
                        <label>Producto</label>
                        <asp:DropDownList ID="drpProductos" runat="server" CssClass="form-control input-sm"
                            AutoPostBack="true" />
                    </div>
                    <div class="col-xs-1">
                        <label>Cantidad</label>
                        <asp:TextBox ID="tbAddCantidad" runat="server" CssClass="form-control input-sm"
                            Text="1" AutoPostBack="true" />
                    </div>
                    <div class="col-xs-2">
                        <label>Precio Unit.</label>
                        <asp:TextBox ID="tbAddPrecio" runat="server" CssClass="form-control input-sm"
                            Text="0.00" AutoPostBack="true" />
                    </div>
                    <div class="col-xs-1">
                        <label>% ITBIS</label>
                        <asp:TextBox ID="tbAddITBIS" runat="server" CssClass="form-control input-sm"
                            Text="18.00" AutoPostBack="true" />
                    </div>
                    <div class="col-xs-2">
                        <label>Subtotal</label>
                        <asp:TextBox ID="tbAddSubtotal" runat="server" CssClass="form-control input-sm"
                            Text="0.00" ReadOnly="true" BackColor="LightYellow" />
                    </div>
                    <div class="col-xs-2">
                        <label>Stock disp.</label>
                        <asp:Label ID="lblStockDisp" runat="server" CssClass="form-control input-sm"
                            style="background:#f5f5f5;display:block;padding:5px 8px;border:1px solid #ccc;border-radius:4px" />
                        <asp:Button ID="btnAdd" runat="server" Text="+ Agregar" CssClass="btn btn-success btn-sm btn-block"
                            style="margin-top:4px" />
                    </div>
                </div>
            </div>

            <%-- Detalle --%>
            <asp:Repeater ID="rptDetalle" runat="server">
                <HeaderTemplate>
                    <table class="table table-bordered table-condensed">
                        <thead>
                            <tr class="info">
                                <th>Producto</th>
                                <th class="text-right" style="width:90px">Cantidad</th>
                                <th class="text-right" style="width:100px">Precio</th>
                                <th class="text-right" style="width:80px">% ITBIS</th>
                                <th class="text-right" style="width:100px">ITBIS</th>
                                <th class="text-right" style="width:110px">Subtotal</th>
                                <th runat="server" visible='<%# MostrarOpc %>' class="text-center" style="width:70px">Opc.</th>
                            </tr>
                        </thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%# Eval("Codigo") & " - " & Eval("Descripcion") %></td>
                        <td class="text-right"><%# CDec(Eval("Cantidad")).ToString("N2") %></td>
                        <td class="text-right"><%# CDec(Eval("PrecioUnit")).ToString("N2") %></td>
                        <td class="text-right"><%# CDec(Eval("PorcITBIS")).ToString("N2") %>%</td>
                        <td class="text-right"><%# CDec(Eval("MontoITBIS")).ToString("N2") %></td>
                        <td class="text-right"><%# CDec(Eval("Subtotal")).ToString("N2") %></td>
                        <td runat="server" visible='<%# MostrarOpc %>' class="text-center">
                            <asp:LinkButton ID="lnkEliminar" runat="server"
                                CommandName="eliminar"
                                CommandArgument='<%# Eval("IdProducto") %>'
                                CssClass="btn btn-xs btn-danger"
                                OnClientClick="return confirm('¿Eliminar este producto?');">X</asp:LinkButton>
                        </td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate>
                        </tbody>
                    </table>
                </FooterTemplate>
            </asp:Repeater>

            <%-- Totales --%>
            <div class="row">
                <div class="col-xs-4 col-xs-offset-8">
                    <table class="table table-condensed table-bordered">
                        <tr>
                            <th class="text-right">SubTotal:</th>
                            <td><asp:TextBox ID="tbSubTotal"   runat="server" CssClass="form-control input-sm text-right"
                                    ReadOnly="true" BackColor="LightYellow" Text="0.00" /></td>
                        </tr>
                        <tr>
                            <th class="text-right">ITBIS:</th>
                            <td><asp:TextBox ID="tbTotalITBIS" runat="server" CssClass="form-control input-sm text-right"
                                    ReadOnly="true" BackColor="LightYellow" Text="0.00" /></td>
                        </tr>
                        <tr>
                            <th class="text-right"><strong>Total:</strong></th>
                            <td><asp:TextBox ID="tbTotal"      runat="server" CssClass="form-control input-sm text-right"
                                    ReadOnly="true" BackColor="LightYellow" Text="0.00" style="font-weight:bold" /></td>
                        </tr>
                    </table>
                </div>
            </div>

        </div><%-- fin divFormulario --%>
    </div>
</div>

</asp:Content>

