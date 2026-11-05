<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="amd_Usuarios.aspx.vb" Inherits="wfFacturacion.amd_Usuarios" %>
<%@ Register Src="~/UserControl/FC/uc_Agencias.ascx" TagPrefix="uc1" TagName="uc_Agencias" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">
    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>REGISTRO USUARIOS</b></h2>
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
                <div id="divListado" runat="server" class="col-md-12 panel panel-default">
                    <div class="panel-body">
                        <div class="table-responsive">
                            <table class="table datatable">
                                <thead>
                                    <tr>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">ID</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: left;">NOMBRE</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">EMAIL</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">EMAIL NOR</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">OPC</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rptUsuarios">
                                        <ItemTemplate>
                                            <tr style="font-size: 12px; font-family: calibri;">
                                                <td style="text-align: center;"><%# Eval("IdUsuario")%></td>
                                                <td style="text-align: left;"><%# Eval("NombreUsr")%></td>
                                                <td style="text-align: center;"><%# Eval("Email")%></td>
                                                <td style="text-align: center;"><%# Eval("EmailNormalizado")%></td>
                                                <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                                <td>
                                                    <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdUsuario").ToString %>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                </td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false">
                    <div class="col-md-12">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">USUARIO</label>
                                <div class="col-md-3 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbIdUsuario" runat="server" TabIndex="2" ForeColor="Blue"></asp:TextBox>
                                </div>
                                <div class="col-md-6">
                                    <b>
                                        <asp:Label CssClass="form-control" ID="lblEstado" runat="server" TabIndex="1" ForeColor="Blue"></asp:Label></b>
                                </div>
                            </div>
                            <div class="form-group">
                                <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">NOMBRE</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbNombreUsr" runat="server"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">AGENCIA</label>
                                <div class="col-md-9 col-xs-12">
                                    <uc1:uc_Agencias runat="server" ID="ucAgencia" />
                                </div>
                            </div>
                            <div class="form-group">
                                <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CLAVE</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:Label CssClass="form-control" ID="lblClave" runat="server" ForeColor="Blue"></asp:Label>
                                </div>
                            </div>
                            <div class="form-group">
                                <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">EMAIL</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbEmail" runat="server"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">EMAIL NOR</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbEmailNormalizado" runat="server"></asp:TextBox>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="table-responsive">
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th style="font-size: 12px; font-family: calibri; text-align: right;"></th>
                                            <th style="font-size: 12px; font-family: calibri; text-align: left;">APLICACION</th>
                                            <th style="font-size: 12px; font-family: calibri; text-align: right;">CHK</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <asp:Repeater runat="server" ID="rpt_Facturas">
                                            <ItemTemplate>
                                                <tr style="font-size: 12px; font-family: calibri;">
                                                    <td style="text-align: right;">
                                                        <asp:HiddenField runat="server" ID="hidIdAplicacion" Value='<%# Eval("Id") %>' Visible="false" />
                                                        <td style="text-align: left;">
                                                            <%# Eval("Aplicacion") %>
                                                    <td style="text-align: right;">
                                                        <asp:CheckBox ID="chkAplicacion" runat="server" /></td>
                                                </tr>
                                            </ItemTemplate>
                                        </asp:Repeater>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <button type="button" class="btn btn-default btn-sm" data-toggle="modal" data-target="#modalAplicacion">APLICACIONES</button>
                        </div>
                    </div>

                    <%-- ===== MODAL: mantenimiento de la tabla Aplicaciones ===== --%>
                    <div class="modal fade" id="modalAplicacion" tabindex="-1" role="dialog" aria-labelledby="modalAplicacionLabel">
                        <div class="modal-dialog" role="document">
                            <div class="modal-content">
                                <div class="modal-header">
                                    <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
                                    <h4 class="modal-title" id="modalAplicacionLabel">
                                        <asp:Label ID="lblTituloApp" runat="server" Text="Registrar Aplicacion"></asp:Label></h4>
                                </div>
                                <div class="modal-body">
                                    <asp:HiddenField ID="hfIdApp" runat="server" Value="0" />
                                    <asp:HiddenField ID="hfEstadoApp" runat="server" Value="A" />
                                    <asp:Label ID="lblMensajeApp" runat="server" ForeColor="Red" EnableViewState="false"></asp:Label>
                                    <div class="form-group">
                                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">APLICACION</label>
                                        <div class="col-md-6 col-xs-12">
                                            <asp:TextBox CssClass="form-control" ID="tbAplicacion" runat="server" MaxLength="60"></asp:TextBox>
                                        </div>
                                        <div class="col-md-3 col-xs-12">
                                            <asp:Button ID="btnGuardarApp" runat="server" CssClass="btn btn-primary" Text="Guardar" />
                                            <asp:Button ID="btnNuevaApp" runat="server" CssClass="btn btn-default" Text="Nueva" CausesValidation="false" />
                                        </div>
                                    </div>
                                    <div style="clear: both;"></div>
                                    <div class="table-responsive">
                                        <table class="table">
                                            <thead>
                                                <tr>
                                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ID</th>
                                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">APLICACION</th>
                                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">OPC</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <asp:Repeater runat="server" ID="rptAppsMant">
                                                    <ItemTemplate>
                                                        <tr style="font-size: 12px; font-family: calibri;">
                                                            <td style="text-align: center;"><%# Eval("Id")%></td>
                                                            <td style="text-align: left;"><%# Eval("Aplicacion")%></td>
                                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                                            <td style="text-align: center;">
                                                                <asp:LinkButton runat="server" ID="lnkEditarApp" CommandName="editar" CommandArgument='<%# Eval("Id").ToString %>' CausesValidation="false"><i class="btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                                <asp:LinkButton runat="server" ID="lnkEstadoApp" CommandName="estado" CommandArgument='<%# Eval("Id").ToString & "|" & If(Eval("Estado").ToString.Trim = "A", "I", "A") %>' CausesValidation="false"><i class="btn btn-default btn-sm"><%# If(Eval("Estado").ToString.Trim = "A", "Inactivar", "Activar")%></i></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                    </ItemTemplate>
                                                </asp:Repeater>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                                <div class="modal-footer">
                                    <button type="button" class="btn btn-default" data-dismiss="modal">Cerrar</button>
                                </div>
                            </div>
                        </div>
                    </div>

                </div>
            </div>
        </div>

    </div>
</asp:Content>
