<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_Compras_Partes.aspx.vb" Inherits="wfFacturacion.fc_Compras_Partes" %>

<%@ Register Src="~/UserControl/FC/uc_Suplidores.ascx" TagPrefix="uc1" TagName="uc_Suplidores" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>COMPRAS PARTES</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnActivar" runat="server" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                        <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                        <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-default" Text="CREAR" Visible="true" />
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" Visible="true" />
                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="GUARDAR" />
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
                        <div class="table-responsive">
                            <table class="table datatable">
                                <thead>
                                    <tr>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">NUMERO</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">FECHA</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: left;">SUPLIDOR</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">TELEFONO</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: right;">IMPORTE</th>
                                        <th style="font-size: 12px; font-family: calibri;text-align: center;">ESTADO</th>
                                        <th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rpt_ComprasCab">
                                        <ItemTemplate>
                                            <tr style="font-size: 12px; font-family: calibri;">
                                                <td style="text-align: center;"><%# Eval("NumCompra")%></td>
                                                <td style="text-align: center;"><%# Eval("FecCompra", "{0:dd/MM/yyyy}")%></td>
                                                <td style="text-align: left;"><%# Eval("Suplidor")%></td>
                                                <td style="text-align: center;"><%# Eval("SuplidorTel")%></td>
                                                <td style="text-align: right;"><%# Eval("Importe", "{0:n}")%></td>
                                                <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                                <td>
                                                    <asp:LinkButton runat="server" ID="lnkSelect" CommandName="selectf" CommandArgument='<%# Eval("Id")%>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                    <asp:LinkButton runat="server" ID="lnkActivar" CommandName="activar" CommandArgument='<%# Eval("Id")%>'><i class="btn btn-warning btn-sm">Activar</i></asp:LinkButton>
                                                    <asp:LinkButton runat="server" ID="lnkInactivar" CommandName="inactivar" CommandArgument='<%# Eval("Id")%>'><i class="btn btn-danger btn-sm">Inactivar</i></asp:LinkButton>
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
                    <asp:TextBox CssClass="form-control" ID="tbId" runat="server" Visible="false"></asp:TextBox>

                    <div class="col-md-12">
                        <div class="col-md-6">

                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">COMPRA</label>
                                <div class="col-md-3 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbNumCompra" runat="server" ForeColor="Blue" ReadOnly="true"></asp:TextBox>
                                </div>
                                <div class="col-md-7">
                                    <b>
                                        <asp:Label CssClass="form-control" ID="lblEstado" runat="server" ForeColor="Blue"></asp:Label>
                                    </b>
                                </div>
                            </div>

                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">SUPLIDOR</label>
                                <div class="col-md-10 col-xs-12">
                                    <uc1:uc_Suplidores runat="server" ID="uc_Suplidores" />
                                </div>
                            </div>

                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">&nbsp;</label>
                                <div class="col-md-10 col-xs-12">
                                    <asp:Label ID="lblSuplidorInfo" runat="server" style="display:block; padding-top:5px;"></asp:Label>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="col-md-2 col-xs-12 control-label">FECHA</label>
                                <div class="col-md-4 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbFecCompra" TextMode="Date" runat="server"></asp:TextBox>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-12">
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <th class="col-md-4" style="text-align: left;">ARTICULO</th>
                                        <th class="col-md-2" style="text-align: right;">EXISTENCIA</th>
                                        <th class="col-md-2" style="text-align: right;">PRECIO</th>
                                        <th class="col-md-2" style="text-align: right;">CANTIDAD</th>
                                        <th class="col-md-2" style="text-align: right;">IMPORTE</th>
                                        <th class="col-md-1" style="text-align: center;"></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <td class="col-md-4" style="text-align: left;">
                                            <asp:DropDownList ID="drp_Partes" CssClass="col-md-12 form-control" runat="server" AutoPostBack="True">
                                                <asp:ListItem Value="">PARTES</asp:ListItem>
                                            </asp:DropDownList>
                                        </td>
                                        <td class="col-md-2" style="text-align: right;">
                                            <asp:TextBox CssClass="form-control" ID="tbExistencia" runat="server" ForeColor="Blue" ReadOnly="true" style="text-align: right;"></asp:TextBox>
                                        </td>
                                        <td class="col-md-2" style="text-align: right;">
                                            <asp:TextBox CssClass="form-control" ID="tbPrecio" runat="server" ForeColor="Blue" style="text-align: right;"></asp:TextBox>
                                        </td>
                                        <td class="col-md-2" style="text-align: right;">
                                            <asp:TextBox CssClass="form-control" ID="tbCantidad" runat="server" ForeColor="Blue" AutoPostBack="true" style="text-align: right;"></asp:TextBox>
                                        </td>
                                        <td class="col-md-2" style="text-align: right;">
                                            <asp:TextBox CssClass="form-control" ID="tbMonto" runat="server" ForeColor="Blue" style="text-align: right;"></asp:TextBox>
                                        </td>
                                        <td class="col-md-1" style="text-align: center;">
                                            <asp:Button ID="btnAdd" runat="server" CssClass="btn btn-primary" Text="AGREGAR" />
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>
                    <div class="col-md-12">
                        <div class="panel panel-default">
                            <div class="panel-body">
                                <div class="table-responsive">
                                    <table class="table datatable">
                                        <thead>
                                            <tr>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">IDPARTE</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: left;">ARTICULO</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">CANTIDAD</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: right;">PRECIO</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: right;">IMPORTE</th>
                                                <th style="font-size: 12px; font-family: calibri;text-align: center;">OPCIONES</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater runat="server" ID="rpt_ComprasDet">
                                                <ItemTemplate>
                                                    <tr style="font-size: 12px; font-family: calibri;">
                                                        <td style="text-align: center;">
                                                            <asp:Label ID="lblIdParte" runat="server" Text='<%# Eval("IdParte")%>'></asp:Label></td>
                                                        <td style="text-align: left;">
                                                            <asp:Label ID="lblDescripcion" runat="server" Text='<%# Eval("Descripcion")%>'></asp:Label></td>
                                                        <td style="text-align: center;">
                                                            <asp:Label ID="lblCantidad" runat="server" Text='<%# Eval("Cantidad")%>'></asp:Label></td>
                                                        <td style="text-align: right;">
                                                            <asp:Label ID="lblPrecio" runat="server" Text='<%# Eval("Precio", "{0:c}")%>'></asp:Label></td>
                                                        <td style="text-align: right;">
                                                            <asp:Label ID="lblImporte" runat="server" Text='<%# Eval("Importe", "{0:c}")%>'></asp:Label></td>
                                                        <td style="text-align: center;">
                                                            <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdParte")%>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                            <asp:LinkButton runat="server" ID="lnkDelete" CommandName="delete" CommandArgument='<%# Eval("IdParte")%>' OnClientClick="return confirm('&#191;Eliminar esta linea?');"><i class="btn btn-danger btn-sm">Eliminar</i></asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-12">
                            <div class="col-md-7"></div>
                            <div class="col-md-5">
                                <div class="form-group">
                                    <label class="col-md-2 col-xs-12 control-label">TOTAL</label>
                                    <div class="col-md-4 col-xs-12" style="text-align: right">
                                        <asp:Label CssClass="form-control" ID="tbImporte" runat="server"></asp:Label>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

    </div>

</asp:Content>
