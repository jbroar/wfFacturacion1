<%@ Page Title="Reporte - Productos Bajo Mínimo" Language="vb" AutoEventWireup="false" CodeBehind="cm_rpt_StockMinimo.aspx.vb" Inherits="wfFacturacion.cm_rpt_StockMinimo" MasterPageFile="~/Site_Compras.master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
<style media="print">
    .no-print { display:none !important; }
    body { font-size:11px }
</style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

<div class="panel panel-default">
    <div class="panel-heading">
        <h4 class="panel-title">Reporte: Productos con Stock Bajo o Crítico</h4>
    </div>
    <div class="panel-body">

        <div class="well well-sm no-print" style="margin-bottom:10px">
            <div class="row">
                <div class="col-xs-4">
                    <asp:CheckBox ID="chkSoloCriticos" runat="server"
                        Text=" Mostrar solo CRÍTICOS (≤ mínimo)" />
                </div>
                <div class="col-xs-4">
                    <asp:Button ID="btnBuscar"   runat="server" Text="Buscar"   CssClass="btn btn-primary btn-sm" />
                    <asp:Button ID="btnImprimir" runat="server" Text="Imprimir" CssClass="btn btn-default btn-sm"
                        OnClientClick="window.print(); return false;" />
                </div>
            </div>
        </div>

        <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-warning no-print">
            <asp:Label ID="lblMensaje" runat="server" />
        </asp:Panel>

        <div id="divResultados" runat="server" visible="false">
            <p><strong>Fecha: </strong><%=Today.ToString("dd/MM/yyyy")%> &nbsp;|&nbsp;
               <strong>Registros: </strong><asp:Label ID="lblTotal" runat="server" /></p>

            <asp:Repeater ID="rptResultados" runat="server">
                <HeaderTemplate>
                    <table class="table table-bordered table-condensed">
                        <thead>
                            <tr class="active">
                                <th>Código</th>
                                <th>Descripción</th>
                                <th>Categoría</th>
                                <th>Marca</th>
                                <th class="text-center">Medida</th>
                                <th class="text-right">Mín.</th>
                                <th class="text-right">Reorden</th>
                                <th class="text-right">Stock Actual</th>
                                <th class="text-center">Alerta</th>
                            </tr>
                        </thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%# Eval("Codigo") %></td>
                        <td><%# Eval("Descripcion") %></td>
                        <td><%# Eval("DescCategoria") %></td>
                        <td><%# Eval("DescMarca") %></td>
                        <td class="text-center"><%# Eval("TipMedida") %></td>
                        <td class="text-right"><%# CDec(Eval("StockMinimo")).ToString("N2") %></td>
                        <td class="text-right"><%# CDec(Eval("StockReorden")).ToString("N2") %></td>
                        <td class="text-right"><strong><%# CDec(Eval("StockActual")).ToString("N2") %></strong></td>
                        <td class="text-center">
                            <%# If(Eval("Alerta").ToString = "SIN STOCK",
                                            "<span class=""label label-default"">SIN STOCK</span>",
                                            If(Eval("Alerta").ToString = "CRITICO",
                                               "<span class=""label label-danger"">CRÍTICO</span>",
                                               "<span class=""label label-warning"">REORDENAR</span>")) %>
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
</div>

</asp:Content>

