<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Compras.master" AutoEventWireup="false" CodeBehind="cm_OrdenesCompra.aspx.vb" Inherits="wfFacturacion.cm_OrdenesCompra" %>

<%@ Register Src="~/UserControl/FC/uc_Suplidores.ascx" TagPrefix="uc1" TagName="uc_Suplidores" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <%-- CABECERA DE BOTONES --%>
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>ORDENES DE COMPRA</b></h2>
            </div>
            <div class="col-md-6">
                <div id="divBotones" runat="server" class="col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnAprobar"  runat="server" CssClass="btn btn-success"  Text="APROBAR"   Visible="false" />
                        <asp:Button ID="btnAnular"   runat="server" CssClass="btn btn-danger"   Text="ANULAR"    Visible="false" />
                        <asp:Button ID="btnCrear"    runat="server" CssClass="btn btn-default"  Text="CREAR"     Visible="true" />
                        <asp:Button ID="btnListar"   runat="server" CssClass="btn btn-default"  Text="RETORNAR"  Visible="true" />
                        <asp:Button ID="btnGuardar"  runat="server" CssClass="btn btn-primary"  Text="GUARDAR"   Visible="false" />
                    </div>
                </div>
            </div>
        </div>

        <%-- MENSAJES --%>
        <div class="col-md-12">
            <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
                <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
                <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
            </asp:Panel>
        </div>

        <div class="panel panel-primary" style="border: thin solid #008080">
            <div class="panel-body">

                <%-- LISTADO --%>
                <div id="divListado" runat="server" class="col-md-12">
                    <div class="table-responsive">
                        <table class="table datatable">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">N.ORDEN</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">SUPLIDOR</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">VENCIMIENTO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">SUBTOTAL</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">ITBIS</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">TOTAL</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptOrdenes">
                                    <ItemTemplate>
                                        <tr style="font-size: 11px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("NumOrden")%></td>
                                            <td style="text-align: center;"><%# Eval("FecOrden", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: left;"><%# Eval("Suplidor")%></td>
                                            <td style="text-align: center;"><%# If(Eval("FecVencimiento") Is Nothing OrElse Eval("FecVencimiento").ToString = "", "-", CDate(Eval("FecVencimiento")).ToString("dd/MM/yyyy"))%></td>
                                            <td style="text-align: right;"><%# Eval("SubTotal", "{0:N2}")%></td>
                                            <td style="text-align: right;"><%# Eval("TotalITBIS", "{0:N2}")%></td>
                                            <td style="text-align: right;"><b><%# Eval("Total", "{0:N2}")%></b></td>
                                            <td style="text-align: center;">
                                                <span class='<%# If(Eval("Estado").ToString = "BORRADOR", "label label-warning", If(Eval("Estado").ToString = "APROBADA", "label label-success", "label label-danger"))%>'>
                                                    <%# Eval("Estado")%>
                                                </span>
                                            </td>
                                            <td style="white-space:nowrap;">
                                                <asp:LinkButton runat="server" ID="lnkEditar" CommandName="editar" CommandArgument='<%# Eval("IdOrden")%>'><i class="btn btn-success btn-xs">Ver</i></asp:LinkButton>
                                                <asp:LinkButton runat="server" ID="lnkAprobar" CommandName="aprobar" CommandArgument='<%# Eval("IdOrden")%>' Visible='<%# Eval("Estado").ToString = "BORRADOR"%>'><i class="btn btn-primary btn-xs">Aprobar</i></asp:LinkButton>
                                                <asp:LinkButton runat="server" ID="lnkAnular" CommandName="anular" CommandArgument='<%# Eval("IdOrden")%>' Visible='<%# Eval("Estado").ToString <> "ANULADA"%>' OnClientClick="return confirm('Â¿Anular esta orden?');"><i class="btn btn-danger btn-xs">Anular</i></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>

                <%-- FORMULARIO MAESTRO-DETALLE --%>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false">

                    <%-- ENCABEZADO --%>
                    <div class="col-md-12">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label" style="font-size:12px;font-family:Calibri;">N.ORDEN</label>
                                <div class="col-md-3 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbIdOrden" runat="server" ForeColor="Blue" ReadOnly="true"></asp:TextBox>
                                </div>
                                <div class="col-md-6">
                                    <b><asp:Label CssClass="form-control" ID="lblEstado" runat="server" ForeColor="Blue"></asp:Label></b>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label" style="font-size:12px;font-family:Calibri;">SUPLIDOR</label>
                                <div class="col-md-9 col-xs-12">
                                    <uc1:uc_Suplidores runat="server" ID="uc_Suplidores" />
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label" style="font-size:12px;font-family:Calibri;">OBSERVACION</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbObservacion" runat="server" MaxLength="500" Rows="2" TextMode="MultiLine"></asp:TextBox>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label" style="font-size:12px;font-family:Calibri;">FECHA</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbFecOrden" runat="server" placeholder="dd/MM/yyyy"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label" style="font-size:12px;font-family:Calibri;">VENCIMIENTO</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbFecVencimiento" runat="server" placeholder="dd/MM/yyyy (opcional)"></asp:TextBox>
                                </div>
                            </div>
                        </div>
                    </div>

                    <%-- FILA DE AGREGAR PRODUCTO --%>
                    <div id="divAgregar" runat="server" class="col-md-12" visible="false">
                        <div class="panel panel-default">
                            <div class="panel-heading" style="font-size:12px;font-family:Calibri;"><b>AGREGAR PRODUCTO</b></div>
                            <div class="panel-body">
                                <div class="table-responsive">
                                    <table class="table" style="margin-bottom:0;">
                                        <thead>
                                            <tr style="font-size:12px;font-family:calibri;">
                                                <th style="width:40%;text-align:left;">PRODUCTO</th>
                                                <th style="width:12%;text-align:right;">CANTIDAD</th>
                                                <th style="width:12%;text-align:right;">PRECIO UNIT.</th>
                                                <th style="width:10%;text-align:right;">ITBIS %</th>
                                                <th style="width:12%;text-align:right;">SUBTOTAL</th>
                                                <th style="width:14%;text-align:center;"></th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <tr style="font-size:12px;font-family:calibri;">
                                                <td>
                                                    <asp:DropDownList ID="drpProductos" CssClass="form-control" runat="server" AutoPostBack="true">
                                                        <asp:ListItem Value="0">-- Seleccione producto --</asp:ListItem>
                                                    </asp:DropDownList>
                                                </td>
                                                <td>
                                                    <asp:TextBox CssClass="form-control text-right" ID="tbAddCantidad" runat="server" AutoPostBack="true" Text="1"></asp:TextBox>
                                                </td>
                                                <td>
                                                    <asp:TextBox CssClass="form-control text-right" ID="tbAddPrecio" runat="server" AutoPostBack="true" Text="0.00"></asp:TextBox>
                                                </td>
                                                <td>
                                                    <asp:TextBox CssClass="form-control text-right" ID="tbAddITBIS" runat="server" AutoPostBack="true" Text="18.00"></asp:TextBox>
                                                </td>
                                                <td>
                                                    <asp:TextBox CssClass="form-control text-right" ID="tbAddSubtotal" runat="server" ReadOnly="true" BackColor="LightYellow" Text="0.00"></asp:TextBox>
                                                </td>
                                                <td style="text-align:center;">
                                                    <asp:Button ID="btnAdd" runat="server" CssClass="btn btn-primary btn-sm" Text="AGREGAR" />
                                                </td>
                                            </tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>

                    <%-- DETALLE --%>
                    <div class="col-md-12">
                        <div class="table-responsive">
                            <table class="table table-bordered table-condensed">
                                <thead>
                                    <tr style="font-size:12px;font-family:calibri;background-color:#f5f5f5;">
                                        <th style="text-align:left;">PRODUCTO</th>
                                        <th style="text-align:center;width:80px;">CANTIDAD</th>
                                        <th style="text-align:right;width:100px;">PRECIO UNIT.</th>
                                        <th style="text-align:right;width:80px;">ITBIS %</th>
                                        <th style="text-align:right;width:100px;">MONTO ITBIS</th>
                                        <th style="text-align:right;width:110px;">SUBTOTAL</th>
                                        <th id="thOpc" runat="server" style="width:60px;"></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rptDetalle">
                                        <ItemTemplate>
                                            <tr style="font-size:12px;font-family:calibri;">
                                                <td>
                                                    <asp:Label ID="lblIdProducto" runat="server" Text='<%# Eval("IdProducto")%>' Visible="false"></asp:Label>
                                                    <%# Eval("Codigo")%> - <%# Eval("Descripcion")%>
                                                </td>
                                                <td style="text-align:center;"><%# Eval("Cantidad", "{0:N2}")%></td>
                                                <td style="text-align:right;"><%# Eval("PrecioUnit", "{0:N2}")%></td>
                                                <td style="text-align:right;"><%# Eval("PorcITBIS", "{0:N2}")%></td>
                                                <td style="text-align:right;"><%# Eval("MontoITBIS", "{0:N2}")%></td>
                                                <td style="text-align:right;"><b><%# Eval("Subtotal", "{0:N2}")%></b></td>
                                                <td runat="server" visible='<%# MostrarOpc %>' style="text-align:center;">
                                                    <asp:LinkButton runat="server" ID="lnkEliminar" CommandName="eliminar" CommandArgument='<%# Eval("IdProducto")%>'
                                                        OnClientClick="return confirm('Â¿Eliminar este producto?');"><i class="btn btn-danger btn-xs">X</i></asp:LinkButton>
                                                </td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <%-- TOTALES --%>
                    <div class="col-md-12">
                        <div class="col-md-7"></div>
                        <div class="col-md-5">
                            <div class="form-group">
                                <label class="col-md-5 col-xs-12 control-label" style="font-size:12px;font-family:Calibri;">SUBTOTAL</label>
                                <div class="col-md-7 col-xs-12">
                                    <asp:TextBox CssClass="form-control text-right" ID="tbSubTotal" runat="server" ReadOnly="true" BackColor="LightYellow" Text="0.00"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-5 col-xs-12 control-label" style="font-size:12px;font-family:Calibri;">ITBIS</label>
                                <div class="col-md-7 col-xs-12">
                                    <asp:TextBox CssClass="form-control text-right" ID="tbTotalITBIS" runat="server" ReadOnly="true" BackColor="LightYellow" Text="0.00"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-5 col-xs-12 control-label" style="font-size:12px;font-family:Calibri;"><b>TOTAL</b></label>
                                <div class="col-md-7 col-xs-12">
                                    <asp:TextBox CssClass="form-control text-right" ID="tbTotal" runat="server" ReadOnly="true" BackColor="LightYellow" Text="0.00" Font-Bold="true"></asp:TextBox>
                                </div>
                            </div>
                        </div>
                    </div>

                </div>
                <%-- FIN FORMULARIO --%>

            </div>
        </div>

    </div>

    <%-- Campos ocultos auxiliares --%>
    <asp:TextBox ID="tbNumOrden" runat="server" Visible="false"></asp:TextBox>

</asp:Content>

