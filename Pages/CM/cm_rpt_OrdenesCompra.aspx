<%@ Page Title="Reporte - Órdenes de Compra" Language="vb" AutoEventWireup="false" CodeBehind="cm_rpt_OrdenesCompra.aspx.vb" Inherits="wfFacturacion.cm_rpt_OrdenesCompra" MasterPageFile="~/Site_Compras.master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
<style media="print">
    .no-print { display:none !important; }
    body { font-size:11px }
</style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

<div class="panel panel-default">
    <div class="panel-heading">
        <h4 class="panel-title">Reporte: Órdenes de Compra</h4>
    </div>
    <div class="panel-body">

        <div class="well well-sm no-print" style="margin-bottom:10px">
            <div class="row">
                <div class="col-xs-2">
                    <label>Desde <span style="color:red">*</span></label>
                    <asp:TextBox ID="tbFecDesde" runat="server" CssClass="form-control input-sm"
                        placeholder="dd/MM/yyyy" MaxLength="10" />
                </div>
                <div class="col-xs-2">
                    <label>Hasta <span style="color:red">*</span></label>
                    <asp:TextBox ID="tbFecHasta" TextMode="Date" runat="server" CssClass="form-control input-sm"
                        placeholder="dd/MM/yyyy" MaxLength="10" />
                </div>
                <div class="col-xs-3">
                    <label>Estado</label>
                    <asp:DropDownList ID="drpEstado" runat="server" CssClass="form-control input-sm">
                        <asp:ListItem Text="-- Todos --"  Value="" />
                        <asp:ListItem Text="BORRADOR"     Value="BORRADOR" />
                        <asp:ListItem Text="APROBADA"     Value="APROBADA" />
                        <asp:ListItem Text="ANULADA"      Value="ANULADA" />
                    </asp:DropDownList>
                </div>
                <div class="col-xs-4">
                    <label>&nbsp;</label><br />
                    <asp:Button ID="btnBuscar"   runat="server" Text="Buscar"   CssClass="btn btn-primary btn-sm" />
                    <asp:Button ID="btnImprimir" runat="server" Text="Imprimir" CssClass="btn btn-default btn-sm no-print"
                        OnClientClick="window.print(); return false;" />
                </div>
            </div>
        </div>

        <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-warning no-print">
            <asp:Label ID="lblMensaje" runat="server" />
        </asp:Panel>

        <div id="divResultados" runat="server" visible="false">
            <p>
                <strong>Período: </strong><asp:Label ID="lblPeriodo" runat="server" /> &nbsp;|&nbsp;
                <strong>Total órdenes: </strong><asp:Label ID="lblTotalOrdenes" runat="server" />
            </p>

            <asp:Repeater ID="rptResultados" runat="server">
                <HeaderTemplate>
                    <table class="table table-bordered table-condensed">
                        <thead>
                            <tr class="active">
                                <th>N° Orden</th>
                                <th>Fecha</th>
                                <th>Vencimiento</th>
                                <th>Suplidor</th>
                                <th class="text-right">SubTotal</th>
                                <th class="text-right">ITBIS</th>
                                <th class="text-right"><strong>Total</strong></th>
                                <th class="text-center">Estado</th>
                            </tr>
                        </thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%# Eval("NumOrden") %></td>
                        <td><%# Eval("FecOrden", "{0:dd/MM/yyyy}")%></td>
                        <td><%# Eval("FecVencimiento", "{0:dd/MM/yyyy}")%></td>
                        <td><%# Eval("Suplidor") %></td>
                        <td class="text-right"><%# CDec(Eval("SubTotal")).ToString("N2") %></td>
                        <td class="text-right"><%# CDec(Eval("TotalITBIS")).ToString("N2") %></td>
                        <td class="text-right"><strong><%# CDec(Eval("Total")).ToString("N2") %></strong></td>
                        <td class="text-center">
                            <%# If(Eval("Estado").ToString="APROBADA",
                                "<span class=""label label-success"">APROBADA</span>",
                                If(Eval("Estado").ToString="BORRADOR",
                                   "<span class=""label label-warning"">BORRADOR</span>",
                                   "<span class=""label label-danger"">ANULADA</span>")) %>
                        </td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate>
                        </tbody>
                        <tfoot>
                            <tr class="active">
                                <th colspan="6" class="text-right">TOTAL GENERAL:</th>
                                <th class="text-right">
                                    <asp:Label ID="lblGrandTotal" runat="server" /></th>
                                <th></th>
                            </tr>
                        </tfoot>
                    </table>
                </FooterTemplate>
            </asp:Repeater>
        </div>

    </div>
</div>

</asp:Content>

