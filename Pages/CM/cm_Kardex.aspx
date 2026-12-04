<%@ Page Title="Kardex de Inventario" Language="vb" AutoEventWireup="false" CodeBehind="cm_Kardex.aspx.vb" Inherits="wfFacturacion.cm_Kardex" MasterPageFile="~/Site_Compras.master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
<style media="print">
    .no-print { display:none !important; }
    .panel-heading { background:#ddd !important; }
</style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

<div class="panel panel-default">
    <div class="panel-heading">
        <h4 class="panel-title">Kardex de Inventario</h4>
    </div>
    <div class="panel-body">

        <%-- Filtros --%>
        <div class="well well-sm no-print" style="margin-bottom:10px">
            <div class="row">
                <div class="col-xs-5">
                    <label>Producto <span style="color:red">*</span></label>
                    <asp:DropDownList ID="drpProducto" runat="server" CssClass="form-control input-sm" />
                </div>
                <div class="col-xs-2">
                    <label>Desde</label>
                    <asp:TextBox ID="tbFecDesde" TextMode="Date" runat="server" CssClass="form-control input-sm"
                        placeholder="dd/MM/yyyy" MaxLength="10" />
                </div>
                <div class="col-xs-2">
                    <label>Hasta</label>
                    <asp:TextBox ID="tbFecHasta" TextMode="Date" runat="server" CssClass="form-control input-sm"
                        placeholder="dd/MM/yyyy" MaxLength="10" />
                </div>
                <div class="col-xs-3">
                    <label>&nbsp;</label><br />
                    <asp:Button ID="btnBuscar"   runat="server" Text="Buscar"   CssClass="btn btn-primary btn-sm" />
                    <asp:Button ID="btnImprimir" runat="server" Text="Imprimir" CssClass="btn btn-default btn-sm no-print"
                        OnClientClick="window.print(); return false;" />
                </div>
            </div>
        </div>

        <%-- Mensaje --%>
        <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-warning no-print">
            <asp:Label ID="lblMensaje" runat="server" />
        </asp:Panel>

        <%-- Resultados --%>
        <div id="divResultados" runat="server" visible="false">

            <%-- Cabecera del producto --%>
            <div class="row" style="margin-bottom:10px">
                <div class="col-xs-4">
                    <strong>Producto:</strong>
                    <asp:Label ID="lblProducto" runat="server" />
                </div>
                <div class="col-xs-2">
                    <strong>Stock Actual:</strong>
                    <asp:Label ID="lblStockActual" runat="server" style="font-size:14px;font-weight:bold" />
                </div>
                <div class="col-xs-3">
                    <strong>Período:</strong>
                    <asp:Label ID="lblPeriodo" runat="server" />
                </div>
                <div class="col-xs-3 text-right">
                    <strong>Movimientos:</strong>
                    <asp:Label ID="lblTotalMovimientos" runat="server" />
                </div>
            </div>

            <asp:Repeater ID="rptKardex" runat="server">
                <HeaderTemplate>
                    <table class="table table-bordered table-condensed">
                        <thead>
                            <tr class="active">
                                <th>Fecha</th>
                                <th>Tipo</th>
                                <th>Referencia</th>
                                <th>Comentario</th>
                                <th class="text-right" style="width:90px">Entrada</th>
                                <th class="text-right" style="width:90px">Salida</th>
                                <th class="text-right" style="width:90px"><strong>Saldo</strong></th>
                                <th>Usuario</th>
                            </tr>
                        </thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%# Eval("FecMovimiento", "{0:dd/MM/yyyy}")%></td>
                        <td>
                            <%# If(Eval("Tipo").ToString="ENTRADA",
                                "<span class=""label label-success"">ENTRADA</span>",
                                "<span class=""label label-danger"">SALIDA</span>") %>
                        </td>
                        <td><%# Eval("RefTipo") %></td>
                        <td><%# Eval("Comentario") %></td>
                        <td class="text-right" style="color:green">
                            <%# If(CDec(Eval("Entrada")) > 0, CDec(Eval("Entrada")).ToString("N2"), "") %>
                        </td>
                        <td class="text-right" style="color:red">
                            <%# If(CDec(Eval("Salida")) > 0, CDec(Eval("Salida")).ToString("N2"), "") %>
                        </td>
                        <td class="text-right"><strong><%# CDec(Eval("Saldo")).ToString("N2") %></strong></td>
                        <td><%# Eval("Usuario") %></td>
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
