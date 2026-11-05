<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="amd_Modulos.aspx.vb" Inherits="wfFacturacion.amd_Modulos" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">
    <div class="row">

        <div class="col-md-12">
            <h2><b>MODULOS Y ACCESO DE USUARIOS</b></h2>
        </div>

        <div class="col-md-12">
            <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
                <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
                <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
            </asp:Panel>
        </div>

        <%-- ===== MODULOS (tabla Aplicaciones) ===== --%>
        <div class="col-md-6">
            <div class="panel panel-primary" style="border: thin solid #008080">
                <div class="panel-heading" style="color: #008080;">
                    <b style="color: #008080;">MODULOS</b>
                    <div class="pull-right" style="margin-top: -4px;">
                        <asp:Button ID="btnNuevoModulo" runat="server" CssClass="btn btn-default btn-sm" Text="+ NUEVO MODULO" />
                    </div>
                </div>
                <div class="panel-body">
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ID</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">MODULO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">OPC</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptModulos">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("Id")%></td>
                                            <td style="text-align: left;"><%# Eval("Aplicacion")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td style="text-align: center;">
                                                <asp:LinkButton runat="server" CommandName="editar" CommandArgument='<%# Eval("Id").ToString %>'><i class="btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                <asp:LinkButton runat="server" CommandName="estado" CommandArgument='<%# Eval("Id").ToString %>'><i class="btn btn-default btn-sm"><%# If(Eval("Estado").ToString().Trim() = "A", "Inactivar", "Activar") %></i></asp:LinkButton>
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

        <%-- ===== MODULOS POR USUARIO (tabla UsuariosApp) ===== --%>
        <div class="col-md-6">
            <div class="panel panel-primary" style="border: thin solid #008080">
                <div class="panel-heading" style="color: #008080;">
                    <b style="color: #008080;">MODULOS POR USUARIO</b>
                    <div class="pull-right" style="margin-top: -4px;">
                        <asp:Button ID="btnAsignarModulo" runat="server" CssClass="btn btn-default btn-sm" Text="+ ASIGNAR MODULO" Enabled="false" />
                    </div>
                </div>
                <div class="panel-body">
                    <div class="form-group">
                        <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">USUARIO</label>
                        <div class="col-md-9 col-xs-12">
                            <asp:DropDownList ID="ddlUsuario" runat="server" CssClass="form-control" AutoPostBack="true"></asp:DropDownList>
                        </div>
                    </div>
                    <div class="table-responsive" style="clear: both;">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ID</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">MODULO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">OPC</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptUsuarioModulos">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("IdAplicacion")%></td>
                                            <td style="text-align: left;"><%# Eval("Aplicacion")%></td>
                                            <td style="text-align: center;"><%# If(Eval("Estado").ToString().Trim() = "A", "Activo", "Inactivo")%></td>
                                            <td style="text-align: center;">
                                                <asp:LinkButton runat="server" CommandName="estado" CommandArgument='<%# Eval("IdAplicacion").ToString %>'><i class="btn btn-default btn-sm"><%# If(Eval("Estado").ToString().Trim() = "A", "Inactivar", "Activar") %></i></asp:LinkButton>
                                                <asp:LinkButton runat="server" CommandName="quitar" CommandArgument='<%# Eval("IdAplicacion").ToString %>' OnClientClick="return confirm('Quitar el modulo a este usuario?');"><i class="btn btn-danger btn-sm">Quitar</i></asp:LinkButton>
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

        <%-- ===== MODAL: registrar / editar modulo ===== --%>
        <div class="modal fade" id="modalModulo" tabindex="-1" role="dialog" aria-labelledby="modalModuloLabel">
            <div class="modal-dialog" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
                        <h4 class="modal-title" id="modalModuloLabel"><asp:Label ID="lblTituloModulo" runat="server" Text="Registrar Modulo"></asp:Label></h4>
                    </div>
                    <div class="modal-body">
                        <asp:HiddenField ID="hfIdModulo" runat="server" Value="0" />
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">MODULO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbModulo" runat="server" MaxLength="60"></asp:TextBox>
                            </div>
                        </div>
                        <div style="clear: both;"></div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-default" data-dismiss="modal">Cancelar</button>
                        <asp:Button ID="btnGuardarModulo" runat="server" CssClass="btn btn-primary" Text="Guardar" />
                    </div>
                </div>
            </div>
        </div>

        <%-- ===== MODAL: asignar modulo al usuario seleccionado ===== --%>
        <div class="modal fade" id="modalAsignar" tabindex="-1" role="dialog" aria-labelledby="modalAsignarLabel">
            <div class="modal-dialog" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
                        <h4 class="modal-title" id="modalAsignarLabel">Asignar Modulo a <asp:Label ID="lblUsuarioAsignar" runat="server"></asp:Label></h4>
                    </div>
                    <div class="modal-body">
                        <div class="form-group">
                            <label style="font-size: 12px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">MODULO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlModuloAsignar" runat="server" CssClass="form-control"></asp:DropDownList>
                            </div>
                        </div>
                        <div style="clear: both;"></div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-default" data-dismiss="modal">Cancelar</button>
                        <asp:Button ID="btnGuardarAsignacion" runat="server" CssClass="btn btn-primary" Text="Asignar" />
                    </div>
                </div>
            </div>
        </div>

    </div>
</asp:Content>
