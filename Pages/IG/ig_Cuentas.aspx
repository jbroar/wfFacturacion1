<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_Cuentas.aspx.vb" Inherits="wfFacturacion.ig_Cuentas" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <br />
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>CUENTAS BANCARIAS</b></h2>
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
                    <div class="table-responsive">
                        <table class="table datatable">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ID</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">DESCRIPCION</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">CUENTA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">BANCO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">TIPO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">MONEDA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">BALANCE</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptig_Cuentas">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("IdCuenta")%></td>
                                            <td style="text-align: left;"><%# Eval("DescCuenta")%></td>
                                            <td style="text-align: center;"><%# Eval("NumCuenta")%></td>
                                            <td style="text-align: center;"><%# Eval("NombreBanco")%></td>
                                            <td style="text-align: center;"><%# Eval("TipoCuenta")%></td>
                                            <td style="text-align: center;"><%# Eval("Moneda")%></td>
                                            <td style="text-align: right;"><%# Eval("Balance", "{0:N2}")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("idCuenta").ToString %>'><i class="btn btn btn-success btn-sm">MOSTRAR</i></asp:LinkButton>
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
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CUENTA</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbCuenta" runat="server" ReadOnly="true"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <b>
                                    <asp:Label CssClass="form-control" ID="lblEstado" runat="server"></asp:Label>
                                </b>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">DESCRIPCION</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbDescripcion" runat="server" MaxLength="128"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">BANCO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlBanco" runat="server" CssClass="form-control"></asp:DropDownList>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">NO. CUENTA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbNumCuenta" runat="server" MaxLength="40"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">TIPO</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:DropDownList ID="ddlTipoCuenta" runat="server" CssClass="form-control">
                                </asp:DropDownList>
                            </div>
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">MONEDA</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:DropDownList ID="ddlMoneda" runat="server" CssClass="form-control">
                                    <asp:ListItem Value="DOP" Text="DOP"></asp:ListItem>
                                    <asp:ListItem Value="USD" Text="USD"></asp:ListItem>
                                    <asp:ListItem Value="EUR" Text="EUR"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">SALDO INICIAL</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbSaldoInicial" runat="server" Style="text-align: right;"></asp:TextBox>
                            </div>
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">BALANCE</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbBalance" runat="server" ReadOnly="true" Style="text-align: right;"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CUENTA CONTABLE</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlCuentaContable" runat="server" CssClass="form-control"></asp:DropDownList>
                                <span class="help-block" style="font-size: 10px;">Si se elige, cada deposito/movimiento de la cuenta genera su comprobante contable.</span>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                    </div>
                </div>
            </div>
        </div>
    </div>

</asp:Content>
