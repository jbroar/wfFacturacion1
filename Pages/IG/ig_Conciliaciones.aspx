<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_Conciliaciones.aspx.vb" Inherits="wfFacturacion.ig_Conciliaciones" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <br />
        <div class="col-md-12">
            <div class="col-md-4">
                <h2><b>CONCILIACION BANCARIA</b></h2>
            </div>
            <div id="divBotones" runat="server" class="pull-right col-md-8">
                <div class="pull-right">
                    <asp:Button ID="btnCerrar" runat="server" CssClass="btn btn-success" Text="CERRAR CONCILIACION" Visible="false" OnClientClick="return confirm('Cerrar la conciliacion? Los movimientos marcados quedaran bloqueados.');" />
                    <asp:Button ID="btnAnular" runat="server" CssClass="btn btn-danger" Text="ANULAR" Visible="false" OnClientClick="return confirm('Anular la conciliacion? Se liberaran los movimientos marcados. Se usara Observacion como motivo.');" />
                    <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-default" Text="NUEVA" Visible="true" />
                    <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="LISTAR" Visible="true" />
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

                <%-- LISTADO --%>
                <div id="divListado" runat="server" class="col-md-12">
                    <div class="col-md-12" style="margin-bottom: 10px;">
                        <div class="col-md-5">
                            <label style="font-size: 11px; font-family: Calibri;">CUENTA</label>
                            <asp:DropDownList ID="ddlFiltroCuenta" runat="server" CssClass="form-control"></asp:DropDownList>
                        </div>
                        <div class="col-md-2">
                            <label style="font-size: 11px; font-family: Calibri;">ESTADO</label>
                            <asp:DropDownList ID="ddlFiltroEstado" runat="server" CssClass="form-control">
                                <asp:ListItem Value="" Text="Todos"></asp:ListItem>
                                <asp:ListItem Value="B" Text="Borrador"></asp:ListItem>
                                <asp:ListItem Value="C" Text="Cerrada"></asp:ListItem>
                                <asp:ListItem Value="X" Text="Anulada"></asp:ListItem>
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
                                    <th style="font-size: 12px; font-family: calibri; text-align: left;">CUENTA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">CORTE</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">SALDO BANCO</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">SALDO LIBROS</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: right;">DIFERENCIA</th>
                                    <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                    <th></th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater runat="server" ID="rptConciliaciones">
                                    <ItemTemplate>
                                        <tr style="font-size: 12px; font-family: calibri;">
                                            <td style="text-align: center;"><%# Eval("IdConciliacion")%></td>
                                            <td style="text-align: left;"><%# Eval("NombreBanco")%> - <%# Eval("DescCuenta")%> (<%# Eval("NumCuenta")%>) <%# Eval("Moneda")%></td>
                                            <td style="text-align: center;"><%# Eval("FechaCorte", "{0:dd/MM/yyyy}")%></td>
                                            <td style="text-align: right;"><%# Eval("SaldoEstadoBancario", "{0:N2}")%></td>
                                            <td style="text-align: right;"><%# Eval("SaldoLibros", "{0:N2}")%></td>
                                            <td style="text-align: right;"><%# Eval("Diferencia", "{0:N2}")%></td>
                                            <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdConciliacion").ToString %>'><i class="btn btn btn-success btn-sm">ABRIR</i></asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>

                <%-- NUEVA CONCILIACION --%>
                <div id="divNueva" runat="server" class="col-md-12" visible="false">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CUENTA</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:DropDownList ID="ddlCuenta" runat="server" CssClass="form-control"></asp:DropDownList>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">FECHA CORTE</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbNuevaFecha" runat="server" TextMode="Date"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">SALDO ESTADO</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbNuevoSaldo" runat="server" Style="text-align: right;" placeholder="Saldo final del estado bancario"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <div class="col-md-9 col-md-offset-3">
                                <asp:Button ID="btnCrearConc" runat="server" CssClass="btn btn-primary" Text="CREAR CONCILIACION" />
                            </div>
                        </div>
                    </div>
                </div>

                <%-- DETALLE --%>
                <div id="divDetalle" runat="server" class="col-md-12" visible="false">
                    <asp:HiddenField ID="hfId" runat="server" />
                    <asp:HiddenField ID="hfEstado" runat="server" />
                    <div class="col-md-12">
                        <h4><b>Conciliacion No. <asp:Label ID="lblNumero" runat="server"></asp:Label></b> - <asp:Label ID="lblEstado" runat="server"></asp:Label></h4>
                        <p style="font-size: 12px;"><b>Cuenta:</b> <asp:Label ID="lblCuenta" runat="server"></asp:Label></p>
                    </div>
                    <div class="col-md-12" style="margin-bottom: 10px;">
                        <div class="col-md-3">
                            <label style="font-size: 11px; font-family: Calibri;">FECHA CORTE</label>
                            <asp:TextBox CssClass="form-control" ID="tbFechaCorte" runat="server" TextMode="Date"></asp:TextBox>
                        </div>
                        <div class="col-md-3">
                            <label style="font-size: 11px; font-family: Calibri;">SALDO ESTADO BANCARIO</label>
                            <asp:TextBox CssClass="form-control" ID="tbSaldoEstado" runat="server" Style="text-align: right;"></asp:TextBox>
                        </div>
                        <div class="col-md-3">
                            <label style="font-size: 11px; font-family: Calibri;">SALDO SEGUN LIBROS</label>
                            <asp:TextBox CssClass="form-control" ID="tbSaldoLibros" runat="server" ReadOnly="true" Style="text-align: right;"></asp:TextBox>
                        </div>
                        <div class="col-md-3">
                            <label style="font-size: 11px; font-family: Calibri;">DIFERENCIA</label>
                            <asp:TextBox CssClass="form-control" ID="tbDiferencia" runat="server" ReadOnly="true" Style="text-align: right; font-weight: bold;"></asp:TextBox>
                        </div>
                    </div>
                    <div class="col-md-12">
                        <p style="font-size: 11px;">Marque los movimientos que aparecen en el estado del banco y presione GUARDAR; la conciliacion cierra cuando la diferencia es 0.</p>
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">OK</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">TIPO</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: center;">REFERENCIA</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: left;">CONCEPTO</th>
                                        <th style="font-size: 12px; font-family: calibri; text-align: right;">MONTO</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater runat="server" ID="rptPendientes">
                                        <ItemTemplate>
                                            <tr style="font-size: 12px; font-family: calibri;">
                                                <td style="text-align: center;">
                                                    <asp:HiddenField runat="server" ID="hidMov" Value='<%# Eval("IdMovimiento") %>' />
                                                    <asp:CheckBox ID="chkMarca" runat="server" Checked='<%# CBool(Eval("Marcado")) %>' />
                                                </td>
                                                <td style="text-align: center;"><%# Eval("FechaMovimiento", "{0:dd/MM/yyyy}")%></td>
                                                <td style="text-align: center;"><%# Eval("DescTipo")%></td>
                                                <td style="text-align: center;"><%# Eval("NumeroReferencia")%></td>
                                                <td style="text-align: left;"><%# Eval("Concepto")%></td>
                                                <td style="text-align: right; color: <%# If(CDec(Eval("MontoFirmado")) < 0, "#c0392b", "#27ae60") %>;"><%# Eval("MontoFirmado", "{0:N2}")%></td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">OBSERVACION</label>
                            <div class="col-md-9 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbObservacion" runat="server" TextMode="MultiLine" Rows="2" MaxLength="500" placeholder="Motivo de anulacion"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </div>

</asp:Content>
