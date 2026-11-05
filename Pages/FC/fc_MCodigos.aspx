<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_MCodigos.aspx.vb" Inherits="wfFacturacion.fc_MCodigos" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <div class="col-md-12">

            <h2><b>CODIGOS</b></h2>

            <div class="panel panel-primary" style="border: thin solid #008080">

                <div class="panel-body">

                    <div class="col-md-6">
                        <div class="col-md-12">

                            <asp:Panel runat="server" ID="pnlD_Maestros" Visible="false">

                                <div class="form-group">
                                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 control-label">ESTADO</label>
                                    <div class="col-md-10 col-xs-12">
                                        <asp:Label ID="lblMEstado" runat="server" Font-Bold="True"></asp:Label>
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 control-label">CODIGO</label>
                                    <div class="col-md-10 col-xs-12">
                                        <asp:TextBox ID="tbIdMCodigo" runat="server" CssClass="form-control"></asp:TextBox>
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 control-label">DESCRIPCION</label>
                                    <div class="col-md-10 col-xs-12">
                                        <asp:TextBox ID="tbDescMCodigo" runat="server" CssClass="form-control"></asp:TextBox>
                                    </div>
                                </div>

                                <div class="col-md-12">
                                    <div class="btn-group pull-right">
                                        <asp:Button runat="server" ID="btnMActivar" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                                        <asp:Button runat="server" ID="btnMInactivar" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                                        <asp:Button runat="Server" ID="btnMListar" CssClass="btn btn-default" Text="LISTAR" />
                                        <asp:Button runat="server" ID="btnMEditar" CssClass="btn btn-default" Text="EDITAR" Visible="true" />
                                        <asp:Button runat="server" ID="btnMGuardar" CssClass="btn btn-primary" Text="GUARDAR" Visible="false" />
                                    </div>
                                </div>

                            </asp:Panel>

                        </div>
                        <div class="col-md-12">
                            <asp:Panel runat="server" ID="pnlL_Maestros">
                                <div class="col-md-12">
                                    <h4>
                                        <asp:LinkButton runat="server" ID="btnMCrear" ToolTip="Crear nuevo grupo">Crear Codigo</asp:LinkButton>
                                    </h4>
                                </div>
                                <br />
                                <div class="col-md-12">
                                    <div class="table-responsive">
                                        <table class="table datatable">
                                            <thead>
                                                <tr>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">ID</th>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: left;">DESCRIPCION</th>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: left;">ESTADO</th>
                                                    <th style="font-size: 12px; font-family: calibri;text-align: center;">OPCIONES</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <asp:Repeater runat="server" ID="rptMCodigos">
                                                    <ItemTemplate>
                                                        <tr style="font-size: 12px; font-family: calibri;">
                                                            <td style="text-align: center;"><%# Eval("IdMcodigo")%></td>
                                                            <td style="text-align: left;"><%# Eval("DescMcodigo")%></td>
                                                            <td style="text-align: left;"><%# Eval("Estado")%></td>
                                                            <td>
                                                                <asp:LinkButton runat="server" ID="lnkEditar" CommandName="editar" CommandArgument='<%# Eval("IdMcodigo")%>' font-size="9px"><i class="btn btn-success">Editar</i></asp:LinkButton>
                                                                <asp:LinkButton runat="server" ID="lnkDetalle" CommandName="lista" CommandArgument='<%# Eval("IdMcodigo")%>' font-size="9px"><i class="btn btn-warning">Detalle</i></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                    </ItemTemplate>
                                                </asp:Repeater>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </asp:Panel>
                        </div>
                    </div>

                    <div class="col-md-6">
                        <br />
                        <br />
                        <h3><b><asp:Label ID="lblMCodigoDesc" runat="server" Text=""></asp:Label></b></h3>
                        <div class="col-md-12">
                            <asp:Panel runat="server" ID="pnlL_Detalles" Visible="false">
                                <h4>
                                    <asp:LinkButton runat="server" ID="btnDCrear" ToolTip="Crear nuevo concepto">Crear Detalle</asp:LinkButton>
                                </h4>
                                <div class="table-responsive">
                                    <table class="table table-invoice">
                                        <thead>
                                            <tr>
                                                <th style="font-size: 12px; font-family: calibri;visibility: hidden">ID</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: left;">DESCRIPCION</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">ESTADO</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">OPCIONES</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater runat="server" ID="rptCodigos">
                                                <ItemTemplate>
                                                    <tr style="font-size: 12px; font-family: calibri;">
                                                        <td style="visibility: hidden"><%# Eval("IdCodigo")%></td>
                                                        <td style="text-align: left;"><%# Eval("DescCodigo")%></td>
                                                        <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                                        <td>
                                                            <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdCodigo").ToString %>'><i class="btn btn-success">Editar</i></asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                        </tbody>
                                    </table>
                                </div>
                            </asp:Panel>
                        </div>
                        <div class="col-md-12">
                            <asp:Panel runat="server" ID="pnlD_Detalles" Visible="false">

                                <div class="form-group">
                                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 control-label">ESTADO</label>
                                    <div class="col-md-10 col-xs-12">
                                        <asp:Label ID="lblDEstado" runat="server" Font-Bold="True"></asp:Label>
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 control-label">CODIGO</label>
                                    <div class="col-md-10 col-xs-12">
                                        <asp:TextBox ID="tbIdCodigo" runat="server" CssClass="form-control"></asp:TextBox>
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label style="font-size:11px; font-family:Calibri;" class="col-md-2 control-label">DESCRIPCION</label>
                                    <div class="col-md-10 col-xs-12">
                                        <asp:TextBox ID="tbDescCodigo" runat="server" CssClass="form-control"></asp:TextBox>
                                    </div>
                                </div>

                                <div class="col-md-12">
                                    <div class="btn-group pull-right">
                                        <asp:Button runat="server" ID="btnDActivar" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                                        <asp:Button runat="server" ID="btnDInactivar" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                                        <asp:Button runat="Server" ID="btnDListar" CssClass="btn btn-default" Text="LISTAR" />
                                        <asp:Button runat="server" ID="btnDEditar" CssClass="btn btn-default" Text="EDITAR" Visible="true" />
                                        <asp:Button runat="server" ID="btnDGuardar" CssClass="btn btn-primary" Text="GUARDAR" Visible="false" />
                                    </div>
                                </div>
                            </asp:Panel>
                        </div>
                    </div>

                </div>
            </div>

            <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
                <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
                <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
            </asp:Panel>

        </div>

    </div>

</asp:Content>
