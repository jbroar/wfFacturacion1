<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_Socios.aspx.vb" Inherits="wfFacturacion.fc_Socios" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">
    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>REGISTRO SOCIOS</b></h2>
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
                                            <th style="font-size: 12px; font-family: calibri; text-align: left;   ">NOMBRE</th>
                                            <th style="font-size: 12px; font-family: calibri; text-align: center; ">CEDULA</th>
                                            <th style="font-size: 12px; font-family: calibri; text-align: center; ">TELEFONO</th>
                                            <th style="font-size: 12px; font-family: calibri; text-align: center; ">CELULAR</th>
                                            <th style="font-size: 12px; font-family: calibri; text-align: center; ">ESTADO</th>
                                            <th style="font-size: 12px; font-family: calibri; text-align: center; ">OPC</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <asp:Repeater runat="server" ID="rptSocios">
                                            <ItemTemplate>
                                                <tr style="font-size: 12px; font-family: calibri;">
                                                    <td style="text-align: left;   "><%# Eval("Nombre")%></td>
                                                    <td style="text-align: center; "><%#: wfFacturacion.ClsFunciones.EditarCedula(Convert.ToString(Eval("Cedula")))%></td>
                                                    <td style="text-align: center; "><%# Eval("Telefono")%></td>
                                                    <td style="text-align: center; "><%# Eval("Celular")%></td>
                                                    <td style="text-align: center; "><%# Eval("DescEstado")%></td>
                                                    <td>
                                                        <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdSocio").ToString %>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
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
        <div class="col-md-12">
            <div class="col-md-6">
                <div class="form-group">
                    <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">SOCIO</label>
                    <div class="col-md-3 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbIdSocio" runat="server" TabIndex="2" ForeColor="Blue"></asp:TextBox>
                    </div>
                    <div class="col-md-6">
                        <b>
                            <asp:Label CssClass="form-control" ID="lblEstado" runat="server" TabIndex="1" ForeColor="Blue"></asp:Label></b>
                    </div>
                </div>
                <div class="form-group">
                    <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">NOMBRE</label>
                    <div class="col-md-9 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbNombre" runat="server"></asp:TextBox>
                    </div>
                </div>
                <div class="form-group">
                    <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CEDULA</label>
                    <div class="col-md-9 col-xs-12">
                        <asp:TextBox CssClass="form-control cedula" ID="tbCedula" runat="server" MaxLength="13" placeholder="___-_______-_"></asp:TextBox>
                    </div>
                </div>
                <div class="form-group">
                    <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">DIRECCION</label>
                    <div class="col-md-9 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbDireccion" runat="server" TextMode="MultiLine" Height="100px"></asp:TextBox>
                    </div>
                </div>
            </div>
            <div class="col-md-6">
                <div class="form-group">
                    <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">TELEFONO</label>
                    <div class="col-md-9 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbTelefono" runat="server"></asp:TextBox>
                    </div>
                </div>
                <div class="form-group">
                    <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CELULAR</label>
                    <div class="col-md-9 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbCelular" runat="server"></asp:TextBox>
                    </div>
                </div>
                <div class="form-group">
                    <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CORREO 1</label>
                    <div class="col-md-9 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbCorreo1" runat="server"></asp:TextBox>
                    </div>
                </div>
                <div class="form-group">
                    <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CORREO 2</label>
                    <div class="col-md-9 col-xs-12">
                        <asp:TextBox CssClass="form-control" ID="tbCorreo2" runat="server"></asp:TextBox>
                    </div>
                </div>
            </div>
        </div>
                </div>
            </div>
        </div>

    </div>
</asp:Content>
