<%@ Page Title="Recepciones de Mercancía" Language="vb" AutoEventWireup="false" CodeBehind="cm_Recepciones.aspx.vb" Inherits="wfFacturacion.cm_Recepciones" MasterPageFile="~/Site_Compras.master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

<div class="panel panel-default">
    <div class="panel-heading">
        <h4 class="panel-title">Recepciones de Mercancía</h4>
    </div>
    <div class="panel-body">

        <%-- Botones de navegacion --%>
        <div id="divBotones" runat="server" class="btn-toolbar" style="margin-bottom:10px">
            <asp:Button ID="btnCrear"      runat="server" Text="+ Nueva Recepción" CssClass="btn btn-primary" />
            <asp:Button ID="btnListar"     runat="server" Text="&#8592; Listado"    CssClass="btn btn-default" />
            <asp:Button ID="btnGuardar"    runat="server" Text="Guardar"             CssClass="btn btn-success" Visible="false" />
            <asp:Button ID="btnConfirmar"  runat="server" Text="&#10003; Confirmar" CssClass="btn btn-info"
                OnClientClick="return confirm('¿Confirmar esta recepción? Se actualizará el inventario y no podrá revertirse.');" Visible="false" />
            <asp:Button ID="btnAnular"     runat="server" Text="Anular"              CssClass="btn btn-danger"
                OnClientClick="return confirm('¿Seguro que desea anular esta recepción?');" Visible="false" />
        </div>

        <%-- Panel de mensajes --%>
        <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-warning" style="margin-bottom:8px">
            <asp:Label ID="lblMensaje" runat="server" />
        </asp:Panel>

        <%-- ============================================================
             LISTADO
        ============================================================ --%>
        <div id="divListado" runat="server">
            <asp:Repeater ID="rptRecepciones" runat="server">
                <HeaderTemplate>
                    <table class="table table-bordered table-condensed table-hover table-striped">
                        <thead>
                            <tr class="active">
                                <th>N° Recepción</th>
                                <th>Fecha</th>
                                <th>Orden</th>
                                <th>Suplidor</th>
                                <th class="text-right">Total</th>
                                <th class="text-center">Estado</th>
                                <th class="text-center">Opciones</th>
                            </tr>
                        </thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%# Eval("NumRecepcion") %></td>
                        <td><%# If(Eval("FecRecepcion") IsNot Nothing AndAlso Eval("FecRecepcion").ToString <> "", CDate(Eval("FecRecepcion")).ToString("dd/MM/yyyy"), "") %></td>
                        <td><%# Eval("NumOrden") %></td>
                        <td><%# Eval("Suplidor") %></td>
                        <td class="text-right"><%# CDec(Eval("Total")).ToString("N2") %></td>
                        <td class="text-center">
                            <%# If(Eval("Estado").ToString = "CONFIRMADA",
                                "<span class=""label label-success"">CONFIRMADA</span>",
                                If(Eval("Estado").ToString = "PENDIENTE",
                                   "<span class=""label label-warning"">PENDIENTE</span>",
                                   "<span class=""label label-danger"">ANULADA</span>")) %>
                        </td>
                        <td class="text-center" nowrap="nowrap">
                            <asp:LinkButton ID="lnkEditar" runat="server"
                                CommandName="editar"
                                CommandArgument='<%# Eval("IdRecepcion") %>'
                                CssClass="btn btn-xs btn-default">Ver</asp:LinkButton>
                            <asp:LinkButton ID="lnkConfirmar" runat="server"
                                CommandName="confirmar"
                                CommandArgument='<%# Eval("IdRecepcion") %>'
                                CssClass="btn btn-xs btn-info"
                                Visible='<%# Eval("Estado").ToString = "PENDIENTE" %>'
                                OnClientClick="return confirm('¿Confirmar recepción? Se actualizará el inventario.');">Confirmar</asp:LinkButton>
                            <asp:LinkButton ID="lnkAnular" runat="server"
                                CommandName="anular"
                                CommandArgument='<%# Eval("IdRecepcion") %>'
                                CssClass="btn btn-xs btn-danger"
                                Visible='<%# Eval("Estado").ToString = "PENDIENTE" %>'
                                OnClientClick="return confirm('¿Anular esta recepción?');">Anular</asp:LinkButton>
                        </td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate>
                        </tbody>
                    </table>
                </FooterTemplate>
            </asp:Repeater>
        </div>

        <%-- ============================================================
             FORMULARIO
        ============================================================ --%>
        <div id="divFormulario" runat="server" visible="false">

            <div class="row" style="margin-bottom:6px">
                <div class="col-xs-3">
                    <label>N° Recepción</label>
                    <asp:TextBox ID="tbNumRecepcion" runat="server" CssClass="form-control input-sm"
                        ReadOnly="true" BackColor="LightYellow" />
                    <asp:TextBox ID="tbIdRecepcion" runat="server" style="display:none" Text="0" />
                    <asp:TextBox ID="tbIdOrden"     runat="server" style="display:none" Text="0" />
                    <asp:TextBox ID="tbIdSuplidor"  runat="server" style="display:none" Text="0" />
                </div>
                <div class="col-xs-2">
                    <label>Estado</label><br />
                    <asp:Label ID="lblEstado" runat="server" style="font-size:14px; font-weight:bold" />
                </div>
                <div class="col-xs-3">
                    <label>Fecha Recepción <span style="color:red">*</span></label>
                    <asp:TextBox ID="tbFecRecepcion" runat="server" CssClass="form-control input-sm"
                        placeholder="dd/MM/yyyy" MaxLength="10" />
                </div>
            </div>

            <%-- Fila orden + suplidor (visible solo al crear) --%>
            <div id="divOrdenRow" runat="server" class="row" style="margin-bottom:6px">
                <div class="col-xs-5">
                    <label>Orden de Compra (APROBADA) <span style="color:red">*</span></label>
                    <asp:DropDownList ID="drpOrden" runat="server" CssClass="form-control input-sm"
                        AutoPostBack="true" />
                </div>
                <div class="col-xs-5">
                    <label>Suplidor</label>
                    <asp:Label ID="lblSuplidor" runat="server" CssClass="form-control input-sm"
                        style="background:#f5f5f5; display:block; padding:5px 8px; border:1px solid #ccc; border-radius:4px; min-height:30px" />
                </div>
            </div>

            <%-- Suplidor readonly cuando es edicion --%>
            <div id="divSuplidorEdit" runat="server" class="row" style="margin-bottom:6px" visible="false">
                <div class="col-xs-4">
                    <label>Orden de Compra</label>
                    <asp:TextBox ID="tbNumOrden" runat="server" CssClass="form-control input-sm"
                        ReadOnly="true" BackColor="LightYellow" />
                </div>
                <div class="col-xs-4">
                    <label>Suplidor</label>
                    <asp:TextBox ID="tbSuplidorNombre" runat="server" CssClass="form-control input-sm"
                        ReadOnly="true" BackColor="LightYellow" />
                </div>
            </div>

            <div class="row" style="margin-bottom:6px">
                <div class="col-xs-10">
                    <label>Observación</label>
                    <asp:TextBox ID="tbObservacion" runat="server" CssClass="form-control input-sm"
                        TextMode="MultiLine" Rows="2" />
                </div>
            </div>

            <%-- Detalle --%>
            <h5><strong>Detalle de Productos</strong></h5>
            <asp:Repeater ID="rptDetalle" runat="server">
                <HeaderTemplate>
                    <table class="table table-bordered table-condensed" id="tblDetalle">
                        <thead>
                            <tr class="info">
                                <th>Producto</th>
                                <th class="text-right" style="width:100px">Cant. Ordenada</th>
                                <th class="text-center" style="width:110px">Cant. Recibida</th>
                                <th class="text-right" style="width:100px">Precio Unit.</th>
                                <th class="text-right" style="width:80px">% ITBIS</th>
                                <th class="text-right" style="width:110px">Subtotal</th>
                            </tr>
                        </thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%# Eval("Codigo") & " - " & Eval("Descripcion") %></td>
                        <td class="text-right"><%# CDec(Eval("CantOrdenada")).ToString("N2") %></td>
                        <td class="text-center">
                            <asp:TextBox ID="tbCantRecibida" runat="server"
                                Text='<%# CDec(Eval("CantRecibida")).ToString("N2") %>'
                                CssClass="form-control input-sm text-right"
                                style="width:95px; margin:auto"
                                MaxLength="12" />
                        </td>
                        <td class="text-right"><%# CDec(Eval("PrecioUnit")).ToString("N2") %></td>
                        <td class="text-right"><%# CDec(Eval("PorcITBIS")).ToString("N2") %>%</td>
                        <td class="text-right" id="tdSubtotal_<%# Container.ItemIndex %>">
                            <%# CDec(Eval("Subtotal")).ToString("N2") %>
                        </td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate>
                        </tbody>
                    </table>
                </FooterTemplate>
            </asp:Repeater>

            <%-- Totales --%>
            <div class="row">
                <div class="col-xs-4 col-xs-offset-8">
                    <table class="table table-condensed table-bordered">
                        <tr>
                            <th class="text-right">SubTotal:</th>
                            <td><asp:TextBox ID="tbSubTotal"   runat="server" CssClass="form-control input-sm text-right"
                                    ReadOnly="true" BackColor="LightYellow" Text="0.00" /></td>
                        </tr>
                        <tr>
                            <th class="text-right">ITBIS:</th>
                            <td><asp:TextBox ID="tbTotalITBIS" runat="server" CssClass="form-control input-sm text-right"
                                    ReadOnly="true" BackColor="LightYellow" Text="0.00" /></td>
                        </tr>
                        <tr>
                            <th class="text-right"><strong>Total:</strong></th>
                            <td><asp:TextBox ID="tbTotal"      runat="server" CssClass="form-control input-sm text-right"
                                    ReadOnly="true" BackColor="LightYellow" Text="0.00" style="font-weight:bold" /></td>
                        </tr>
                    </table>
                </div>
            </div>

        </div><%-- fin divFormulario --%>

    </div><%-- fin panel-body --%>
</div><%-- fin panel --%>

</asp:Content>

