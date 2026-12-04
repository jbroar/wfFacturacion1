<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_Depositos.aspx.vb" Inherits="wfFacturacion.ig_Depositos" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <br />
        <div class="col-md-12">
            <div class="col-md-5">
                <h2><b>DEPOSITOS BANCARIOS</b></h2>
            </div>
            <div id="divBotones" runat="server" class="pull-right col-md-7">
                <div class="pull-right">
                    <asp:Button ID="btnConfirmar" runat="server" CssClass="btn btn-success" Text="CONFIRMAR" Visible="false" OnClientClick="return confirm('Confirmar este deposito?');" />
                    <asp:Button ID="btnAnular" runat="server" CssClass="btn btn-danger" Text="ANULAR" Visible="false" OnClientClick="return confirm('Anular este deposito? Se usara el texto de Observacion como motivo.');" />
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
                        <div class="col-md-2">
                            <label style="font-size: 11px; font-family: Calibri;">DESDE</label>
                            <asp:TextBox CssClass="form-control" ID="tbDesde" runat="server" TextMode="Date"></asp:TextBox>
                        </div>
                        <div class="col-md-2">
                            <label style="font-size: 11px; font-family: Calibri;">HASTA</label>
                            <asp:TextBox CssClass="form-control" ID="tbHasta" runat="server" TextMode="Date"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <label style="font-size: 11px; font-family: Calibri;">CUENTA</label>
                            <asp:DropDownList ID="ddlFiltroCuenta" runat="server" CssClass="form-control"></asp:DropDownList>
                        </div>
                        <div class="col-md-2">
                            <label style="font-size: 11px; font-family: Calibri;">ESTADO</label>
                            <asp:DropDownList ID="ddlFiltroEstado" runat="server" CssClass="form-control">
                                <asp:ListItem Value="" Text="Todos"></asp:ListItem>
                                <asp:ListItem Value="P" Text="Pendiente"></asp:ListItem>
                                <asp:ListItem Value="C" Text="Confirmado"></asp:ListItem>
                                <asp:ListItem Value="X" Text="Anulado"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="col-md-2">
                            <label style="font-size: 11px; font-family: Calibri;">&nbsp;</label><br />
                            <asp:Button ID="btnBuscar" runat="server" CssClass="btn btn-primary" Text="BUSCAR" />
                        </div>
                    </div>
                    <div class="table-responsive" style="clear: both;">
                        <table class="table datatable">
                            <thead>
                                <tr>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ID</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">CUENTA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">TIPO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">REFERENCIA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">MONTO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptDepositos">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("IdDeposito")%></td>
                                            <td style="text-align: center;"><%# Eval("FechaDeposito", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: left;"><%# Eval("NombreBanco")%> - <%# Eval("DescCuenta")%> (<%# Eval("NumCuenta")%>)</td>
                                            <td style="text-align: center;"><%# Eval("TipoDeposito")%></td>
                                            <td style="text-align: center;"><%# Eval("NumeroReferencia")%></td>
                                            <td style="text-align: right;"><%# Eval("Monto", "{0:N2}")%> <%# Eval("Moneda")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdDeposito").ToString %>'><i class="btn btn btn-success btn-sm">MOSTRAR</i></asp:LinkButton>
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
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">DEPOSITO</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbIdDeposito" runat="server" ReadOnly="true"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <b>
                                    <asp:Label CssClass="form-control" ID="lblEstado" runat="server"></asp:Label>
                                </b>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CUENTA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlCuenta" runat="server" CssClass="form-control"></asp:DropDownList>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">FECHA</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbFecha" runat="server" TextMode="Date"></asp:TextBox>
                            </div>
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">MONTO</label>
                            <div class="col-md-3 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbMonto" runat="server" Style="text-align: right;"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">TIPO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlTipo" runat="server" CssClass="form-control" onchange="ig_toggleDep();">
                                    <asp:ListItem Value="EFECTIVO" Text="Efectivo"></asp:ListItem>
                                    <asp:ListItem Value="CHEQUE" Text="Cheque"></asp:ListItem>
                                    <asp:ListItem Value="TRANSFERENCIA" Text="Transferencia"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">REFERENCIA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbReferencia" runat="server" MaxLength="50" placeholder="No. de cheque / transferencia"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">COMPROBANTE</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbComprobante" runat="server" MaxLength="50"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group" id="divCaja">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CAJA ORIGEN</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlCaja" runat="server" CssClass="form-control"></asp:DropDownList>
                                <span class="help-block" style="font-size: 10px;">El efectivo depositado sale de esta caja al confirmar.</span>
                            </div>
                        </div>
                        <div class="form-group" id="divContra">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CONTRAPARTIDA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlContra" runat="server" CssClass="form-control"></asp:DropDownList>
                                <span class="help-block" style="font-size: 10px;">Cuenta contable acreditada. Obligatoria si la cuenta bancaria tiene cuenta contable.</span>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CONCEPTO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbConcepto" runat="server" MaxLength="250"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">ORIGEN FONDOS</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbOrigen" runat="server" MaxLength="100"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">BENEFICIARIO</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbBeneficiario" runat="server" MaxLength="150"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">OBSERVACION</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbObservacion" runat="server" TextMode="MultiLine" Rows="3" MaxLength="500"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        // Efectivo: sale de una caja. Cheque / transferencia: contrapartida contable.
        function ig_toggleDep() {
            var tipo = document.getElementById('<%= ddlTipo.ClientID %>');
            var caja = document.getElementById('divCaja');
            var contra = document.getElementById('divContra');
            if (!tipo || !caja || !contra) return;
            var efectivo = tipo.value === 'EFECTIVO';
            caja.style.display = efectivo ? '' : 'none';
            contra.style.display = efectivo ? 'none' : '';
        }
        document.addEventListener('DOMContentLoaded', ig_toggleDep);
    </script>

</asp:Content>
