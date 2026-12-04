<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_Compras.master" AutoEventWireup="false" CodeBehind="cm_AjusteInventario.aspx.vb" Inherits="wfFacturacion.cm_AjusteInventario" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

        <%-- Panel de Ajuste --%>
        <div class="col-xs-5">
            <div class="panel panel-primary">
                <div class="panel-heading">
                    <h4 class="panel-title">Nuevo Ajuste</h4>
                </div>
                <div class="panel-body">

                    <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-warning"
                        style="margin-bottom: 8px">
                        <asp:Label ID="lblMensaje" runat="server" />
                    </asp:Panel>

                    <div class="form-group">
                        <label>Producto <span style="color: red">*</span></label>
                        <asp:DropDownList ID="drpProducto" runat="server" CssClass="form-control input-sm"
                            AutoPostBack="true" />
                    </div>

                    <div id="divInfoProducto" runat="server" visible="false" class="alert alert-info"
                        style="padding: 6px; margin-bottom: 8px">
                        <strong>Stock actual: </strong>
                        <asp:Label ID="lblStockActual" runat="server" style="font-weight: bold" />
                        &nbsp;|&nbsp;
                    <strong>Mín: </strong>
                        <asp:Label ID="lblStockMinimo" runat="server" />
                    </div>

                    <div class="form-group">
                        <label>Tipo de Ajuste <span style="color: red">*</span></label>
                        <asp:DropDownList ID="drpTipoAjuste" runat="server" CssClass="form-control input-sm">
                            <asp:ListItem Text="ENTRADA  (agregar al stock)" Value="ENTRADA" />
                            <asp:ListItem Text="SALIDA  (descontar del stock)" Value="SALIDA" />
                        </asp:DropDownList>
                    </div>

                    <div class="form-group">
                        <label>Cantidad <span style="color: red">*</span></label>
                        <asp:TextBox ID="tbCantidad" runat="server" CssClass="form-control input-sm"
                            Text="1" MaxLength="12" />
                    </div>

                    <div class="form-group">
                        <label>Motivo / Comentario</label>
                        <asp:TextBox ID="tbComentario" runat="server" CssClass="form-control input-sm"
                            TextMode="MultiLine" Rows="2" MaxLength="200" />
                    </div>

                    <asp:Button ID="btnAplicar" runat="server" Text="Aplicar Ajuste"
                        CssClass="btn btn-success btn-block"
                        OnClientClick="return confirm('¿Confirmar el ajuste de inventario?');" />

                </div>
            </div>
        </div>

        <%-- Historial de ajustes --%>
        <div class="col-xs-7">
            <div class="panel panel-default">
                <div class="panel-heading">
                    <h4 class="panel-title">Últimos Ajustes Registrados</h4>
                </div>
                <div class="panel-body" style="padding: 0">
                    <asp:Repeater ID="rptAjustes" runat="server">
                        <headertemplate>
                            <table class="table table-bordered table-condensed table-striped" style="margin: 0">
                                <thead>
                                    <tr class="active">
                                        <th>Fecha</th>
                                        <th>Producto</th>
                                        <th class="text-center">Tipo</th>
                                        <th class="text-right">Cant.</th>
                                        <th>Motivo</th>
                                        <th>Usuario</th>
                                    </tr>
                                </thead>
                                <tbody>
                        </headertemplate>
                        <itemtemplate>
                            <tr>
                                <td><%# Eval("FecMovimiento", "{0:dd/MM/yyyy}")%></td>
                                <td><%# Eval("Codigo") & " " & Eval("Producto") %></td>
                                <td class="text-center">
                                    <%# If(Eval("Tipo").ToString="ENTRADA",
                                    "<span class=""label label-success"">+ENTRADA</span>",
                                    "<span class=""label label-danger"">-SALIDA</span>") %>
                                </td>
                                <td class="text-right"><%# CDec(Eval("Cantidad")).ToString("N2") %></td>
                                <td><%# Eval("Comentario") %></td>
                                <td><%# Eval("Usuario") %></td>
                            </tr>
                        </itemtemplate>
                        <footertemplate>
                            </tbody>
                        </table>
                        </footertemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>

    </div>

</asp:Content>

