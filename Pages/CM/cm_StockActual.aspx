<%@ Page Title="Stock Actual" Language="vb" AutoEventWireup="false" CodeBehind="cm_StockActual.aspx.vb" Inherits="wfFacturacion.cm_StockActual" MasterPageFile="~/Site_Compras.master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
<style>
    .row-critico { background-color: #ffcccc !important; }
    .row-bajo    { background-color: #fff3cc !important; }
</style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

<div class="panel panel-default">
    <div class="panel-heading">
        <h4 class="panel-title">Stock Actual de Productos</h4>
    </div>
    <div class="panel-body">

        <%-- Leyenda --%>
        <p style="margin-bottom:8px">
            <span class="label" style="background:#ff9999">&#9632; Stock crítico</span>&nbsp;
            <span class="label" style="background:#ffd966">&#9632; Stock bajo (reordenar)</span>&nbsp;
            <span class="label label-success">&#9632; Stock OK</span>
        </p>

        <%-- Filtros --%>
        <div class="well well-sm" style="margin-bottom:10px">
            <div class="row">
                <div class="col-xs-3">
                    <label>Categoría</label>
                    <asp:DropDownList ID="drpCategoria" runat="server" CssClass="form-control input-sm" />
                </div>
                <div class="col-xs-3">
                    <label>Marca</label>
                    <asp:DropDownList ID="drpMarca" runat="server" CssClass="form-control input-sm" />
                </div>
                <div class="col-xs-3">
                    <label>Buscar</label>
                    <asp:TextBox ID="tbBuscar" runat="server" CssClass="form-control input-sm"
                        placeholder="Código o descripción..." />
                </div>
                <div class="col-xs-3">
                    <label>&nbsp;</label><br />
                    <asp:CheckBox ID="chkSoloBajos" runat="server" Text=" Solo con alerta" />
                    &nbsp;
                    <asp:Button ID="btnBuscar" runat="server" Text="Actualizar" CssClass="btn btn-primary btn-sm" />
                </div>
            </div>
        </div>

        <%-- Mensaje --%>
        <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-warning">
            <asp:Label ID="lblMensaje" runat="server" />
        </asp:Panel>

        <%-- Resumen rápido --%>
        <asp:Panel ID="pnlResumen" runat="server" CssClass="row" style="margin-bottom:8px">
            <div class="col-xs-4">
                <div class="panel panel-danger" style="margin:0">
                    <div class="panel-body text-center" style="padding:6px">
                        <strong>CRÍTICOS: </strong>
                        <asp:Label ID="lblCriticos" runat="server" Text="0" style="font-size:16px;font-weight:bold" />
                    </div>
                </div>
            </div>
            <div class="col-xs-4">
                <div class="panel panel-warning" style="margin:0">
                    <div class="panel-body text-center" style="padding:6px">
                        <strong>REORDENAR: </strong>
                        <asp:Label ID="lblBajos" runat="server" Text="0" style="font-size:16px;font-weight:bold" />
                    </div>
                </div>
            </div>
            <div class="col-xs-4">
                <div class="panel panel-success" style="margin:0">
                    <div class="panel-body text-center" style="padding:6px">
                        <strong>OK: </strong>
                        <asp:Label ID="lblOK" runat="server" Text="0" style="font-size:16px;font-weight:bold" />
                    </div>
                </div>
            </div>
        </asp:Panel>

        <%-- Tabla --%>
        <asp:Repeater ID="rptStock" runat="server">
            <HeaderTemplate>
                <table class="table table-bordered table-condensed">
                    <thead>
                        <tr class="active">
                            <th>Código</th>
                            <th>Descripción</th>
                            <th>Categoría</th>
                            <th>Marca</th>
                            <th class="text-center">Medida</th>
                            <th class="text-right">Precio Venta</th>
                            <th class="text-right">Mín.</th>
                            <th class="text-right">Reorden</th>
                            <th class="text-right"><strong>Stock Actual</strong></th>
                            <th class="text-center">Estado</th>
                        </tr>
                    </thead>
                    <tbody>
            </HeaderTemplate>
            <ItemTemplate>
                <tr class='<%# If(Eval("Alerta").ToString="CRITICO","row-critico",If(Eval("Alerta").ToString="BAJO","row-bajo","")) %>'>
                    <td><%# Eval("Codigo") %></td>
                    <td><%# Eval("Descripcion") %></td>
                    <td><%# Eval("DescCategoria") %></td>
                    <td><%# Eval("DescMarca") %></td>
                    <td class="text-center"><%# Eval("TipMedida") %></td>
                    <td class="text-right"><%# CDec(Eval("PrecioVenta")).ToString("N2") %></td>
                    <td class="text-right"><%# CDec(Eval("StockMinimo")).ToString("N2") %></td>
                    <td class="text-right"><%# CDec(Eval("StockReorden")).ToString("N2") %></td>
                    <td class="text-right"><strong><%# CDec(Eval("StockActual")).ToString("N2") %></strong></td>
                    <td class="text-center">
                        <%# If(Eval("Alerta").ToString="CRITICO",
                            "<span class=""label label-danger"">CRÍTICO</span>",
                            If(Eval("Alerta").ToString="BAJO",
                               "<span class=""label label-warning"">REORDENAR</span>",
                               "<span class=""label label-success"">OK</span>")) %>
                    </td>
                </tr>
            </ItemTemplate>
            <FooterTemplate>
                    </tbody>
                </table>
            </FooterTemplate>
        </asp:Repeater>

    </div>
</div>

</asp:Content>

