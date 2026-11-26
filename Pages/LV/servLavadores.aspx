<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Lavado.master" AutoEventWireup="false" CodeBehind="servLavadores.aspx.vb" Inherits="wfFacturacion.servLavadores" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>LAVADORES</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-default" Text="CREAR" />
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" />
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
                    <div class="table-responsive">
                        <table class="table datatable">
                            <thead>
                                <tr style="font-size: 12px; font-family: calibri;">
                                    <th style="text-align: center;">CODIGO</th>
                                    <th style="text-align: left;">NOMBRE</th>
                                    <th style="text-align: center;">CEDULA</th>
                                    <th style="text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptLavadores">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("Id")%></td>
                                            <td style="text-align: left;"><%#: Eval("Nombre")%></td>
                                            <td style="text-align: center;"><%#: Eval("DocumentoEditado")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("Id").ToString %>'><i class="btn btn-success btn-sm">Editar</i></asp:LinkButton>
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
    </div>

    <%-- Modal de creacion/edicion. Se muestra desde el servidor (divFormulario.Visible) y se cierra con CANCELAR o GUARDAR. --%>
    <div id="divFormulario" runat="server" visible="false">
        <div class="modal fade" id="modalLavador" tabindex="-1" role="dialog" data-backdrop="static" data-keyboard="false">
            <div class="modal-dialog" role="document">
                <%-- DefaultButton: la tecla Enter dentro del modal guarda --%>
                <asp:Panel runat="server" ID="pnlModal" CssClass="modal-content" DefaultButton="btnGuardar">
                    <div class="modal-header">
                        <h4 class="modal-title"><b>
                            <asp:Label ID="lblTituloModal" runat="server" Text="LAVADOR"></asp:Label></b></h4>
                    </div>
                    <div class="modal-body">
                        <div class="form-horizontal">
                            <div class="form-group">
                                <label class="col-sm-3 control-label">CODIGO</label>
                                <div class="col-sm-3">
                                    <asp:TextBox CssClass="form-control" ID="tbId" runat="server" ReadOnly="true" ForeColor="Blue"></asp:TextBox>
                                </div>
                                <div class="col-sm-6">
                                    <b>
                                        <asp:Label CssClass="form-control" ID="lblEstado" runat="server" ForeColor="Blue"></asp:Label></b>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-sm-3 control-label">NOMBRE</label>
                                <div class="col-sm-9">
                                    <asp:TextBox CssClass="form-control" ID="tbNombre" runat="server" MaxLength="80"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-sm-3 control-label">CEDULA</label>
                                <div class="col-sm-9">
                                    <asp:TextBox CssClass="form-control cedula" ID="tbDocumento" runat="server" MaxLength="13" placeholder="___-_______-_"></asp:TextBox>
                                </div>
                            </div>
                        </div>
                        <asp:Label ID="lblMensajeModal" runat="server" ForeColor="Red" EnableViewState="false"></asp:Label>
                    </div>
                    <div class="modal-footer">
                        <asp:Button ID="btnActivar" runat="server" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                        <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="GUARDAR" Visible="false" />
                        <asp:Button ID="btnCancelar" runat="server" CssClass="btn btn-default" Text="CANCELAR" CausesValidation="false" />
                    </div>
                </asp:Panel>
            </div>
        </div>
        <script type="text/javascript">
            window.addEventListener('load', function () {
                $('#modalLavador').on('shown.bs.modal', function () {
                    $('#<%= tbNombre.ClientID %>').focus();
                }).modal('show');
            });
        </script>
    </div>

</asp:Content>
