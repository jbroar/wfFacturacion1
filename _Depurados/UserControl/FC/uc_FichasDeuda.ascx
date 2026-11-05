<%@ Control Language="VB" AutoEventWireup="false" CodeBehind="uc_FichasDeuda.ascx.vb" Inherits="wfFacturacion.uc_FichasDeuda" %>
<div class="table-responsive">
    <table class="table datatable">
        <thead>
            <tr>
                <th style="font-size:12px;text-align:center;font-family:calibri;">FICHA</th>
                <th style="font-size:12px;text-align:left;font-family:calibri;">SOCIO</th>
                <th style="font-size:12px;text-align:right;font-family:calibri;">FACTURAS</th>
                <th style="font-size:12px;text-align:right;font-family:calibri;">IMPORTE</th>
                <th></th>
            </tr>
        </thead>
        <tbody>
            <asp:Repeater runat="server" ID="rpt_Deudas">
                <ItemTemplate>
                    <tr>
                        <td style="font-size:12px;text-align:center;font-family:calibri;"><%# Eval("Ficha")%></td>
                        <td style="font-size:12px;text-align:left;font-family:calibri;"><%# Eval("Socio")%></td>
                        <td style="font-size:12px;text-align:right;font-family:calibri;"><%# Eval("Facturas")%></td>
                        <td style="font-size:12px;text-align:right;font-family:calibri;"><%# Eval("Importe", "{0:c}")%></td>
                        <td>
                            <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select"
                                CommandArgument='<%# Eval("IdFicha").ToString %>'>
                                <i class="btn btn btn-success btn-sm">Editar</i>
                            </asp:LinkButton>
                        </td>
                    </tr>
                </ItemTemplate>
            </asp:Repeater>
        </tbody>
    </table>
</div>
