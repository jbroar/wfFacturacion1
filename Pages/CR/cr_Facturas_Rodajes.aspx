<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Rodajes.master" AutoEventWireup="false" CodeBehind="cr_Facturas_Rodajes.aspx.vb" Inherits="wfFacturacion.cr_Facturas_Rodajes" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <div class="col-md-6">
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnSalir" runat="server" CssClass="btn btn-default" Text="SALIR" />
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-12">
            <div class="col-md-5">
                <h2><b>ASIGNACION RODAJES</b></h2>
            </div>
            <div class="col-md-7">
                <div class="form-group">
                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">CALIENTE</label>
                    <div class="col-md-3 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbCaliente" runat="server"></asp:TextBox>
                    </div>
                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">EXPRESO</label>
                    <div class="col-md-3 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbExpreso" runat="server"></asp:TextBox>
                    </div>
                    <asp:Button ID="btnListar" runat="server" CssClass="btn btn-success col-md-2" Text="Listar" Visible="true" />
                </div>
            </div>
        </div>
        <div class="col-md-12">
            <div class="col-md-5">
                <div class="form-group">
                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">LAVADO</label>
                    <div class="col-md-3 col-xs-12">
                        <asp:DropDownList ID="drpLavado" runat="server" CssClass="col-md-12 form-control">
                            <asp:ListItem Selected="true" Value="0">Lavado</asp:ListItem>
                            <asp:ListItem Value="S">Si</asp:ListItem>
                            <asp:ListItem Value="N">No</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">PRECIO</label>
                    <div class="col-md-3 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbLavado" runat="server"></asp:TextBox>
                    </div>
                </div>
            </div>
            <div class="col-md-7">
                <div class="form-group">
                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">FEST/DGO</label>
                    <div class="col-md-3 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbFestivo" runat="server"></asp:TextBox>
                    </div>
                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">FECHA</label>
                    <div class="col-md-3 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbFecha" TextMode="Date" runat="server"></asp:TextBox>
                    </div>
                    <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-success col-md-2" Text="Crear" Visible="true" />
                </div>
            </div>
        </div>
        <div id="divListado" runat="server" class="col-md-12">
            <div class="col-md-5">
                <h4><b>FICHAS SIN RODAJE</b></h4>
                <div class="table-responsive">
                    <table class="table datatable_simple">
                        <thead>
                            <tr>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">FICHA</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: left;">SOCIO</th>
                                <th>ACCION</th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater runat="server" ID="rpt_FichasSocio">
                                <ItemTemplate>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <td style="text-align: center;">
                                            <asp:Label ID="lblIdFicha" runat="server" Text='<%# Eval("IdFicha")%>'></asp:Label></td>
                                        <td style="text-align: left;">
                                            <asp:Label ID="lblNombre" runat="server" Text='<%# Eval("Nombre")%>'></asp:Label></td>
                                        <td>
                                            <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdFicha").ToString %>'><i class="fa fa-forward"></i></asp:LinkButton>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
            </div>
            <div class="col-md-7">
                <h4><b>FACTURAS RODAJE</b></h4>
                <div class="table-responsive">
                    <table class="table datatable_simple">
                        <thead>
                            <tr>
                                <th>ACCION</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">FACTURA</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">FECHA</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">FICHA</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: right;">IMPORTE</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: right;">COBRADO</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">ESTADO</th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater runat="server" ID="rpt_FacturasRodaje">
                                <ItemTemplate>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <td>
                                            <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("idFactura").ToString + "," + Eval("FecFactura", "{0:yyyy-MM-dd}") + "," + Eval("IdFicha").ToString %>'><i class="fa fa-backward"></i></asp:LinkButton>
                                        </td>
                                        <td style="text-align: center;">
                                            <asp:Label ID="lblIdFactura" runat="server" Text='<%# Eval("IdFactura", "{0:D6}")%>'></asp:Label></td>
                                        <td style="text-align: center;">
                                            <asp:Label ID="lblFecFactura" runat="server" Text='<%# Eval("FecFactura", "{0:dd/MM/yyyy}")%>'></asp:Label></td>
                                        <td style="text-align: left;">
                                            <asp:Label ID="lblFicha" runat="server" Text='<%# Eval("IdFicha")%>'></asp:Label></td>
                                        <td style="text-align: right;">
                                            <asp:Label ID="lblImporte" runat="server" Text='<%# Eval("Importe", "{0:c}")%>'></asp:Label></td>
                                        <td style="text-align: right;">
                                            <asp:Label ID="lblCobrado" runat="server" Text='<%# Eval("Cobrado", "{0:c}")%>'></asp:Label></td>
                                        <td style="text-align: right;">
                                            <asp:Label ID="lblDescEstado" runat="server" Text='<%# Eval("DescEstado")%>'></asp:Label></td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

    </div>

    <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
        <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
        <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
    </asp:Panel>

</asp:Content>
