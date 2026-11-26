<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_Choferes.aspx.vb" Inherits="wfFacturacion.fc_Choferes" %>

<%@ Register Src="~/UserControl/FC/uc_Sangres.ascx" TagPrefix="uc1" TagName="uc_Sangres" %>
<%@ Register Src="~/UserControl/FC/uc_LicenciaConducir.ascx" TagPrefix="uc1" TagName="uc_LicenciaConducir" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>REGISTRO DE CHOFERES</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnActivar"   runat="server" CssClass="btn btn-default" Text="ACTIVAR"   Visible="false" />
                        <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                        <asp:Button ID="btnCrear"     runat="server" CssClass="btn btn-default" Text="CREAR"     Visible="true" />
                        <asp:Button ID="btnListar"    runat="server" CssClass="btn btn-default" Text="RETORNAR"  Visible="true" />
                        <asp:Button ID="btnEditar"    runat="server" CssClass="btn btn-default" Text="EDITAR"    Visible="false" />
                        <asp:Button ID="btnGuardar"   runat="server" CssClass="btn btn-primary" Text="GUARDAR"   Visible="false" />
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
                    <div class="form-group">
                        <label class="col-md-1 col-xs-12 control-label">MOSTRAR</label>
                        <div class="col-md-2 col-xs-12">
                            <asp:DropDownList ID="ddlFiltro" runat="server" CssClass="form-control" AutoPostBack="true">
                                <asp:ListItem Value="A" Text="Activos" Selected="True"></asp:ListItem>
                                <asp:ListItem Value="I" Text="Inactivos"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>
                    <div class="table-responsive">
                        <table class="table datatable">
                            <thead>
                                <tr style="font-size: 12px; font-family: calibri;">
                                    <th style="text-align: left;">APODO</th>
                                    <th style="text-align: center;">CEDULA</th>
                                    <th style="text-align: left;">NOMBRE</th>
                                    <th style="text-align: center;">EMISION</th>
                                    <th style="text-align: center;">VENCIMIENTO</th>
                                    <th style="text-align: center;">TELEFONO</th>
                                    <th style="text-align: center;">CELULAR</th>
                                    <th style="text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptChoferes">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: left;"><%#: Eval("Apodo")%></td>
                                            <td style="text-align: center;"><%#: wfFacturacion.ClsFunciones.EditarCedula(Convert.ToString(Eval("Cedula")))%></td>
                                            <td style="text-align: left;"><%#: Eval("Nombre")%></td>
                                            <td style="text-align: center;"><%# FechaTexto(CDate(Eval("Licencia_FE")))%></td>
                                            <td style="text-align: center;"><%# FechaTexto(CDate(Eval("Licencia_FV")))%></td>
                                            <td style="text-align: center;"><%#: Eval("Telefono")%></td>
                                            <td style="text-align: center;"><%#: Eval("Celular")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdChofer").ToString %>'><i class="btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false">
                    <div class="col-md-12">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">IdChofer</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbIdChofer" runat="server" TabIndex="2" ReadOnly="true" ForeColor="Blue"></asp:TextBox>
                                </div>
                                <div class="col-md-6">
                                    <b><asp:Label CssClass="form-control" ID="lblEstado" runat="server" TabIndex="1" ForeColor="Blue"></asp:Label></b>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">APODO</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbApodo" runat="server" MaxLength="40"></asp:TextBox>
                                </div>
                                <label class="col-md-2 col-xs-12 control-label">CEDULA</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control cedula" ID="tbCedula" runat="server" MaxLength="13" placeholder="___-_______-_"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">NOMBRE</label>
                                <div class="col-md-10 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbNombre" runat="server" MaxLength="40"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">SANGRE</label>
                                <div class="col-md-4 col-xs-12">
                                    <uc1:uc_Sangres runat="server" ID="uc_Sangres" />
                                    <asp:TextBox CssClass="form-control" ID="tbIdSangre" runat="server" Visible="false"></asp:TextBox>
                                </div>
                                <label class="col-md-2 col-xs-12 control-label">FECHA.NAC</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbFecNacimiento" runat="server" MaxLength="10" placeholder="dd/mm/aaaa"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-4 col-xs-12 control-label">DATOS LICENCIA</label>
                            </div>
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">TIPO</label>
                                <div class="col-md-9 col-xs-12">
                                    <uc1:uc_LicenciaConducir runat="server" ID="uc_LicenciaConducir" />
                                    <asp:TextBox CssClass="form-control" ID="tbIdCategoria" runat="server" Visible="false"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">EMISION</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbLicencia_FE" runat="server" MaxLength="10" placeholder="dd/mm/aaaa"></asp:TextBox>
                                </div>
                                <label class="col-md-2 col-xs-12 control-label">VENC.</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbLicencia_FV" runat="server" MaxLength="10" placeholder="dd/mm/aaaa"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">PE</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbLicencia_PE" runat="server" MaxLength="10" placeholder="dd/mm/aaaa"></asp:TextBox>
                                </div>
                                <label class="col-md-2 col-xs-12 control-label">RE</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbLicencia_RE" runat="server" MaxLength="50"></asp:TextBox>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">SALUD</label>
                                <div class="col-md-10 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbSalud" runat="server" MaxLength="128"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">DIRECCION</label>
                                <div class="col-md-10 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbDireccion" runat="server" MaxLength="80" TextMode="MultiLine" Height="150px"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">TELEFONO</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbTelefono" runat="server" MaxLength="15"></asp:TextBox>
                                </div>
                                <label class="col-md-2 col-xs-12 control-label">CELULAR</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbCelular" runat="server" MaxLength="15"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">CORREO</label>
                                <div class="col-md-10 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbCorreo" runat="server" MaxLength="50"></asp:TextBox>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

</asp:Content>
