<%@ page title="Reporte - Compras por Suplidor" language="vb" autoeventwireup="false" CodeBehind="cm_rpt_ComprasSuplidor.aspx.vb" inherits="wfFacturacion.cm_rpt_ComprasSuplidor" masterpagefile="~/Site_Compras.master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style media="print">
        .no-print {
            display: none !important;
        }

        body {
            font-size: 11px
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="panel panel-default">
        <div class="panel-heading">
            <h4 class="panel-title">Reporte: Compras por Suplidor</h4>
        </div>
        <div class="panel-body">

            <div class="well well-sm no-print" style="margin-bottom: 10px">
                <div class="row">
                    <div class="col-xs-3">
                        <label>Desde <span style="color: red">*</span></label>
                        <asp:TextBox ID="tbFecDesde" runat="server" CssClass="form-control input-sm"
                            placeholder="dd/MM/yyyy" MaxLength="10" />
                    </div>
                    <div class="col-xs-3">
                        <label>Hasta <span style="color: red">*</span></label>
                        <asp:TextBox ID="tbFecHasta" runat="server" CssClass="form-control input-sm"
                            placeholder="dd/MM/yyyy" MaxLength="10" />
                    </div>
                    <div class="col-xs-4">
                        <label>&nbsp;</label><br />
                        <asp:Button ID="btnBuscar" runat="server" Text="Buscar" CssClass="btn btn-primary btn-sm" />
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
                    <strong>Período: </strong>
                    <asp:Label ID="lblPeriodo" runat="server" />
                    &nbsp;|&nbsp;
                <strong>Suplidores: </strong>
                    <asp:Label ID="lblTotalSup" runat="server" />
                </p>

                <asp:Repeater ID="rptResultados" runat="server">
                    <headertemplate>
                        <table class="table table-bordered table-condensed">
                            <thead>
                                <tr class="active">
                                    <th>Suplidor</th>
                                    <th class="text-right">Recepciones</th>
                                    <th class="text-right">SubTotal</th>
                                    <th class="text-right">ITBIS</th>
                                    <th class="text-right"><strong>Total</strong></th>
                                </tr>
                            </thead>
                            <tbody>
                    </headertemplate>
                    <itemtemplate>
                        <tr>
                            <td><%# Eval("Suplidor") %></td>
                            <td class="text-right"><%# Eval("NumRecepciones") %></td>
                            <td class="text-right"><%# CDec(Eval("SubTotal")).ToString("N2") %></td>
                            <td class="text-right"><%# CDec(Eval("TotalITBIS")).ToString("N2") %></td>
                            <td class="text-right"><strong><%# CDec(Eval("Total")).ToString("N2") %></strong></td>
                        </tr>
                    </itemtemplate>
                    <footertemplate>
                        </tbody>
                        <tfoot>
                            <tr class="active">
                                <th colspan="4" class="text-right">TOTAL GENERAL:</th>
                                <th class="text-right">
                                    <asp:Label ID="lblGrandTotal" runat="server" />
                                </th>
                            </tr>
                        </tfoot>
                        </table>
                    </footertemplate>
                </asp:Repeater>
            </div>

        </div>
    </div>

</asp:Content>

