<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_Medidas.aspx.vb" Inherits="wfFacturacion.fc_Medidas" %>

<%@ Register Src="~/UserControl/FC/uc_TipCombustibles.ascx" TagPrefix="uc1" TagName="uc_TipCombustibles" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>REGISTRO MEDIDAS</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnActivar" runat="server" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                        <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                        <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-default" Text="CREAR" Visible="true" />
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" Visible="true" />
                        <asp:Button ID="btnEditar" runat="server" CssClass="btn btn-default" Text="EDITAR" Visible="false" />
                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="GUARDAR" Visible="false" />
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
                <div id="divListado" class="panel panel-default col-md-12" runat="server">
                    <table class="table datatable">
                        <thead>
                            <tr>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">MEDIDA</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">NO. TANQUE</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">MEDIDA TANQUE</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">FECHA</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">COMBUSTIBLE</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">BOMBA INI</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">BOMBA FIN</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">TANQUE INI</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">TANQUE FIN</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">PRECIO</th>
                                <th style="font-size: 12px; font-family: calibri;text-align: center;">ESTADO</th>
                                <th></th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater runat="server" ID="rpt_Medidas">
                                <ItemTemplate>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <td style="text-align: center;"><%# Eval("IdMedida")%></td>
                                        <td style="text-align: center;"><%# Eval("NoTanque")%></td>
                                        <td style="text-align: center;"><%# Eval("MedidaTanque")%></td>
                                        <td style="text-align: center;"><%# Eval("FecMedida", "{0:dd/MM/yyyy}")%></td>
                                        <td style="text-align: center;"><%# Eval("Combustible")%></td>
                                        <td style="text-align: center;"><%# Eval("BombaIni")%></td>
                                        <td style="text-align: center;"><%# Eval("BombaFin")%></td>
                                        <td style="text-align: center;"><%# Eval("TanqueIni")%></td>
                                        <td style="text-align: center;"><%# Eval("TanqueFin")%></td>
                                        <td style="text-align: center;"><%# Eval("Precio")%></td>
                                        <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                        <td>
                                            <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdMedida").ToString %>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false">

                    <div class="col-md-6">

                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">MEDIDA</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbIdMedida" runat="server" ForeColor="Blue"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <b><asp:Label CssClass="form-control" ID="lblEstado" runat="server" ForeColor="Blue"></asp:Label></b>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">No. TANQUE</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbNoTanque" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">MEDIDA TANQUE</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbMedidaTanque" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">TIPO COMBUSTIBLE</label>
                            <div class="col-md-9 col-xs-12">
                                <uc1:uc_TipCombustibles runat="server" ID="uc_TipCombustibles" />
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">FECHA MEDIDA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" TextMode="Date" ID="tbFecMedida" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">BOMBA INICIO</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbBombaIni" runat="server"></asp:TextBox>
                            </div>
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">FINAL</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbBombaFin" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">TANQUE INICIO</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbTanqueIni" runat="server"></asp:TextBox>
                            </div>
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">FINAL</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbTanqueFin" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">PRECIO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbPrecio" runat="server"></asp:TextBox>
                            </div>
                        </div>

                    </div>

                    <div class="col-md-6">
                    </div>

                </div>
            </div>
        </div>

    </div>

</asp:Content>
