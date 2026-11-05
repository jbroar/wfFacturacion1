<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_Fichas.aspx.vb" Inherits="wfFacturacion.fc_Fichas" %>

<%@ Register Src="~/UserControl/FC/uc_Socios.ascx" TagPrefix="uc1" TagName="uc_Socios" %>
<%@ Register Src="~/UserControl/FC/uc_TipFichas.ascx" TagPrefix="uc1" TagName="uc_TipFichas" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>REGISTRO DE FICHAS</b></h2>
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
                <div id="divListado" runat="server" class="col-md-12">
                    <div class="panel panel-default">
                        <div class="panel-body">
                            <div class="table-responsive">
                                <table class="table datatable">
                                    <thead>
                                        <tr>
                                            <th style="font-size: 12px; font-family: calibri;text-align: center;">FICHA</th>
                                            <th style="font-size: 12px; font-family: calibri;text-align: left;">SOCIO</th>
                                            <th style="font-size: 12px; font-family: calibri;text-align: center;">PLACA</th>
                                            <th style="font-size: 12px; font-family: calibri;text-align: left;">MARCA</th>
                                            <th style="font-size: 12px; font-family: calibri;text-align: left;">MODELO</th>
                                            <th style="font-size: 12px; font-family: calibri;text-align: left;">ANO</th>
                                            <th style="font-size: 12px; font-family: calibri;text-align: center;">ESTADO</th>
                                            <th></th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <asp:Repeater runat="server" ID="rptfichas">
                                            <ItemTemplate>
                                                <tr style="font-size: 12px; font-family: calibri;">
                                                    <td style="text-align: center;"><%# Eval("IdFicha")%></td>
                                                    <td style="text-align: left;"><%# Eval("Nombre")%></td>
                                                    <td style="text-align: center;"><%# Eval("Placa")%></td>
                                                    <td style="text-align: left;"><%# Eval("Marca")%></td>
                                                    <td style="text-align: left;"><%# Eval("Modelo")%></td>
                                                    <td style="text-align: left;"><%# Eval("Ano")%></td>
                                                    <td style="text-align: center;"><%# Eval("descEstado")%></td>
                                                    <td>
                                                        <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("idficha").ToString %>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                    </td>
                                                </tr>
                                            </ItemTemplate>
                                        </asp:Repeater>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">FICHA</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbIdFicha" runat="server" TabIndex="2" ForeColor="Blue"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <b>
                                    <asp:TextBox CssClass="form-control" ID="tbEstado" runat="server" Visible="false"></asp:TextBox>
                                    <asp:Label CssClass="form-control" ID="lblEstado" runat="server" TabIndex="1" ForeColor="Blue"></asp:Label>
                                </b>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">TIPO FICHA</label>
                            <div class="col-md-9 col-xs-12">
                                <uc1:uc_TipFichas runat="server" ID="uc_TipFichas" />
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">SOCIO</label>
                            <div class="col-md-9 col-xs-12">
                                <uc1:uc_Socios runat="server" ID="uc_Socios" />
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">PLACA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbPlaca" runat="server"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">MARCA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbMarca" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">MODELO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbModelo" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">AÑO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbAno" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">RODAJE</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbRodaje" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">LIMITE CREDITO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbLimiteCredito" runat="server"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

    </div>
</asp:Content>
