<%@ Control Language="VB" AutoEventWireup="false" CodeBehind="uc_IgOperaciones.ascx.vb" Inherits="wfFacturacion.uc_IgOperaciones" %>

<div class="row">
    <br />
    <div class="col-md-12">
        <div class="col-md-5">
            <h2><b><asp:Label ID="lblTitulo" runat="server"></asp:Label></b></h2>
        </div>
        <div id="divBotones" runat="server" class="pull-right col-md-7">
            <div class="pull-right">
                <asp:Button ID="btnCargar" runat="server" CssClass="btn btn-default" Text="CARGAR INGRESOS" Visible="false" OnClientClick="return confirm('Cargar los ingresos automaticos del mes indicado? Se reemplazan los automaticos activos de ese mes; los digitados no se tocan.');" />
                <asp:Button ID="btnAnular" runat="server" CssClass="btn btn-danger" Text="ANULAR" Visible="false" OnClientClick="return confirm('Anular esta operacion? Se usara el texto de Nota como motivo.');" />
                <asp:Button ID="btnReactivar" runat="server" CssClass="btn btn-default" Text="REACTIVAR" Visible="false" OnClientClick="return confirm('Reactivar esta operacion? Se usara el texto de Nota como motivo.');" />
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
                    <div class="col-md-3">
                        <label style="font-size: 11px; font-family: Calibri;">CUENTA</label>
                        <asp:DropDownList ID="ddlFiltroCuenta" runat="server" CssClass="form-control"></asp:DropDownList>
                    </div>
                    <div class="col-md-2">
                        <label style="font-size: 11px; font-family: Calibri;">ESTADO</label>
                        <asp:DropDownList ID="ddlFiltroEstado" runat="server" CssClass="form-control">
                            <asp:ListItem Value="0" Text="Todos"></asp:ListItem>
                            <asp:ListItem Value="1" Text="Activas"></asp:ListItem>
                            <asp:ListItem Value="3" Text="Anuladas"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="col-md-1" id="divFiltroTipo" runat="server">
                        <label style="font-size: 11px; font-family: Calibri;">TIPO</label>
                        <asp:DropDownList ID="ddlFiltroTipoDoc" runat="server" CssClass="form-control"></asp:DropDownList>
                    </div>
                    <div class="col-md-2">
                        <label style="font-size: 11px; font-family: Calibri;">&nbsp;</label><br />
                        <asp:Button ID="btnBuscar" runat="server" CssClass="btn btn-primary" Text="BUSCAR" />
                    </div>
                </div>
                <div id="divCarga" runat="server" visible="false" class="col-md-12" style="margin-bottom: 10px;">
                    <div class="col-md-2">
                        <label style="font-size: 11px; font-family: Calibri;">MES A CARGAR</label>
                        <asp:TextBox CssClass="form-control" ID="tbMesCarga" runat="server" TextMode="Month"></asp:TextBox>
                    </div>
                </div>
                <div class="col-md-12" style="margin-bottom: 10px;">
                    <b><asp:Label ID="lblTotales" runat="server" ForeColor="#008080"></asp:Label></b>
                </div>
                <div class="table-responsive" style="clear: both;">
                    <table class="table datatable">
                        <thead>
                            <tr>
                                <th style="font-size: 12px; font-family: calibri; text-align: center;">NUMERO</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: center;">FECHA</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: center;">TIPO</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: left;">CONCEPTO</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: left;">CUENTA</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: left;">BENEFICIARIO / NOTA</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: right;">INGRESOS</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: right;">GASTOS</th>
                                <th style="font-size: 12px; font-family: calibri; text-align: center;">ESTADO</th>
                                <th></th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater runat="server" ID="rptOperaciones">
                                <ItemTemplate>
                                    <tr style="font-size: 12px; font-family: calibri;<%# If(CInt(Eval("Estado")) = 3, " color: #999; text-decoration: line-through;", "") %>">
                                        <td style="text-align: center;"><%# Eval("Numero")%></td>
                                        <td style="text-align: center;"><%# Eval("Fecha", "{0:dd/MM/yyyy}")%></td>
                                        <td style="text-align: center;"><%# Eval("IdTipDoc")%></td>
                                        <td style="text-align: left;"><%# Eval("DescConcepto")%><%# If(CBool(Eval("EsAutomatica")), " <i class='fa fa-cog' title='Carga automatica'></i>", "")%></td>
                                        <td style="text-align: left;"><%# Eval("DescCuenta")%></td>
                                        <td style="text-align: left;"><%# Eval("Beneficiario")%> <%# Eval("Nota")%></td>
                                        <td style="text-align: right;"><%# If(CDec(Eval("Ingresos")) = 0, "", CDec(Eval("Ingresos")).ToString("N2"))%></td>
                                        <td style="text-align: right;"><%# If(CDec(Eval("Gastos")) = 0, "", CDec(Eval("Gastos")).ToString("N2"))%></td>
                                        <td style="text-align: center;"><%# Eval("DescEstado")%></td>
                                        <td>
                                            <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdOperacion").ToString %>'><i class="btn btn btn-success btn-sm">MOSTRAR</i></asp:LinkButton>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
            </div>

            <div id="divFormulario" runat="server" class="col-md-12" visible="false">
                <asp:HiddenField ID="hfTipDoc" runat="server" />
                <asp:HiddenField ID="hfAutomatica" runat="server" Value="0" />
                <div class="col-md-6">
                    <div class="form-group">
                        <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">OPERACION</label>
                        <div class="col-md-3 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbIdOperacion" runat="server" ReadOnly="true"></asp:TextBox>
                        </div>
                        <div class="col-md-6">
                            <b><asp:Label CssClass="form-control" ID="lblEstado" runat="server"></asp:Label></b>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">TIPO DOC.</label>
                        <div class="col-md-9 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbTipoDoc" runat="server" ReadOnly="true"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">FECHA</label>
                        <div class="col-md-4 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbFecha" runat="server" TextMode="Date"></asp:TextBox>
                        </div>
                        <label style="font-size: 11px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">NUMERO</label>
                        <div class="col-md-3 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbNumero" runat="server" MaxLength="9" Style="text-align: right;" ToolTip="0 = el siguiente de la cuenta"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CUENTA</label>
                        <div class="col-md-9 col-xs-12">
                            <asp:DropDownList ID="ddlCuenta" runat="server" CssClass="form-control"></asp:DropDownList>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">CONCEPTO</label>
                        <div class="col-md-9 col-xs-12">
                            <asp:DropDownList ID="ddlConcepto" runat="server" CssClass="form-control"></asp:DropDownList>
                        </div>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="form-group">
                        <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">IMPORTE</label>
                        <div class="col-md-4 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbImporte" runat="server" Style="text-align: right;"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">BENEFICIARIO</label>
                        <div class="col-md-9 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbBeneficiario" runat="server" MaxLength="100"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 11px; font-family: Calibri;" class="col-md-3 col-xs-12 control-label">NOTA</label>
                        <div class="col-md-9 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbNota" runat="server" TextMode="MultiLine" Rows="3" MaxLength="1000" placeholder="Comentario (al anular o reactivar es el motivo)"></asp:TextBox>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
