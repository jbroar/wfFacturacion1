<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Lavado.master" AutoEventWireup="false" CodeBehind="servServicioPrecio.aspx.vb" Inherits="wfFacturacion.servServicioPrecio" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>PRECIOS POR CLIENTE</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" />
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

                <%-- Ventana 1: clientes --%>
                <div id="divListado" runat="server" class="col-md-12">
                    <div class="table-responsive">
                        <table class="table datatable">
                            <thead>
                                <tr style="font-size: 12px; font-family: calibri;">
                                    <th style="text-align: center;">DOCUMENTO</th>
                                    <th style="text-align: left;">CLIENTE</th>
                                    <th style="text-align: left;">CONTACTO</th>
                                    <th style="text-align: center;">TELEFONO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptClientes">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%#: wfFacturacion.ClsFunciones.EditarCedula(Convert.ToString(Eval("Documento")))%></td>
                                            <td style="text-align: left;"><%# Eval("NombreComp")%></td>
                                            <td style="text-align: left;"><%# Eval("Contacto")%></td>
                                            <td style="text-align: center;"><%# Eval("Telefono")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdCliente").ToString %>'><i class="btn btn-success btn-sm">PRECIOS</i></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>

                <%-- Ventana 2: datos del cliente a la izquierda, servicios y precios a la derecha --%>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false">
                    <div class="col-md-5">
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">CLIENTE</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbNombre" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">DOCUMENTO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbDocumento" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">CONTACTO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbContacto" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-3 col-xs-12 control-label">TELEFONO</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbTelefono" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                            </div>
                            <label class="col-md-2 col-xs-12 control-label">CELULAR</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbCelular" runat="server" ReadOnly="true" ForeColor="Black"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="col-md-7">
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <th style="text-align: center;">CODIGO</th>
                                        <th style="text-align: left;">SERVICIO</th>
                                        <th style="text-align: right; width: 160px;">PRECIO</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rptPrecios">
                                        <ItemTemplate>
                                            <tr style="font-size: 12px; font-family: calibri;">
                                                <td style="text-align: center;">
                                                    <asp:Label ID="lblIdServicio" runat="server" Text='<%# Eval("IdServicio")%>'></asp:Label></td>
                                                <td style="text-align: left;"><%# Eval("Descripcion")%></td>
                                                <td style="text-align: right;">
                                                    <asp:TextBox CssClass="form-control" ID="tbPrecio" runat="server" Text='<%# Eval("Precio", "{0:N2}")%>' style="text-align: right;"></asp:TextBox></td>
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
    </div>

</asp:Content>
