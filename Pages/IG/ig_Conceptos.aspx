<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_Conceptos.aspx.vb" Inherits="wfFacturacion.ig_Conceptos" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <br />
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>CONCEPTOS</b></h2>
            </div>
            <div id="divBotones" runat="server" class="pull-right col-md-6">
                <div class="pull-right">
                    <asp:Button ID="btnActivar" runat="server" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                    <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                    <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-default" Text="CREAR" Visible="true" />
                    <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="LISTAR" Visible="true" />
                    <asp:Button ID="btnEditar" runat="server" CssClass="btn btn-default" Text="EDITAR" Visible="false" />
                    <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="GUARDAR" Visible="false" />
                    <asp:Button ID="btnSalir" runat="server" CssClass="btn btn-default" Text="SALIR" />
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
                    <div class="col-md-12" style="margin-bottom: 10px;">
                        <div class="col-md-3">
                            <label style="font-size: 11px; font-family: Calibri;">ORIGEN</label>
                            <asp:DropDownList ID="ddlFiltroOrigen" runat="server" CssClass="form-control" AutoPostBack="true"></asp:DropDownList>
                        </div>
                    </div>
                    <div class="table-responsive" style="clear: both;">
                        <table class="table datatable">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ID</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">DESCRIPCION</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ORIGEN</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">GRUPO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">CUENTA INGRESO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">TIPO FACTURA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptConceptos">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("IdConcepto")%></td>
                                            <td style="text-align: left;"><%# Eval("Descripcion")%></td>
                                            <td style="text-align: center;"><%# Eval("DescOrigen")%></td>
                                            <td style="text-align: left;"><%# Eval("DescGrupo")%></td>
                                            <td style="text-align: left;"><%# Eval("DescCuentaIng")%></td>
                                            <td style="text-align: center;"><%# Eval("DescTipFactura")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdConcepto").ToString %>'><i class="btn btn btn-success btn-sm">MOSTRAR</i></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CONCEPTO</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbId" runat="server" ReadOnly="true"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <b><asp:Label CssClass="form-control" ID="lblEstado" runat="server"></asp:Label></b>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">DESCRIPCION</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbDescripcion" runat="server" MaxLength="40"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">GRUPO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlGrupo" runat="server" CssClass="form-control"></asp:DropDownList>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">ORIGEN</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlOrigen" runat="server" CssClass="form-control"></asp:DropDownList>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CUENTA INGRESO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlCuentaIng" runat="server" CssClass="form-control"></asp:DropDownList>
                                <span class="help-block" style="font-size: 10px;">Cuenta donde se registra el concepto en la carga automatica de ingresos.</span>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">TIPO FACTURA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlTipFactura" runat="server" CssClass="form-control"></asp:DropDownList>
                                <span class="help-block" style="font-size: 10px;">Solo ingresos: tipo de factura cuyos cobros alimentan este concepto automaticamente.</span>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6"></div>
                </div>
            </div>
        </div>
    </div>

</asp:Content>
