<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Envios.master" AutoEventWireup="false" Inherits="wfFacturacion.en_EnviosFac" Codebehind="en_EnviosFac.aspx.vb" %>

<%@ Register Src="~/UserControl/fc/uc_Agencias.ascx" TagPrefix="uc1" TagName="uc_Agencias" %>
<%@ Register Src="~/UserControl/FC/uc_EstadoEnvio.ascx" TagPrefix="uc1" TagName="uc_EstadoEnvio" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <br />
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>Registro de Envios</b></h2>
            </div>

            <div id="div1" runat="server" class="col-md-6">
                <div id="divBotones" runat="server" class="pull-right col-md-12">
                    <div class="pull-right">
                        <asp:Button ID="btnActivar" runat="server" CssClass="btn btn-default" Text="ACTIVAR" Visible="false" />
                        <asp:Button ID="btnInactivar" runat="server" CssClass="btn btn-default" Text="INACTIVAR" Visible="false" />
                        <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-default" Text="CREAR" Visible="true" />
                        <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" Visible="true" />
                        <asp:Button ID="btnEditar" runat="server" CssClass="btn btn-default" Text="EDITAR" Visible="false" />
                        <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primary" Text="GUARDAR" Visible="false" />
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

                    <div class="form-horizontal">

                        <div class="panel panel-default tabs">
                            <ul class="nav nav-tabs" role="tablist">
                                <li class="active"><a href="#tab-first" role="tab" data-toggle="tab">ENVIOS PENDIENTE</a></li>
                                <li><a href="#tab-second" role="tab" data-toggle="tab">ENVIOS PROCESADOS</a></li>
                            </ul>
                            <div class="panel-body tab-content">
                                <div class="tab-pane active" id="tab-first">
                                    <div class="table-responsive">
                                        <table class="table datatable">
                                            <thead>
                                                <tr>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri; width: 70px;">FACTURA</th>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">FECHA</th>
                                                    <th style="font-size: 11px; text-align: right; font-family: calibri;">IMPORTE</th>
                                                    <th style="font-size: 11px; text-align: left; font-family: calibri;">ORIGEN</th>
                                                    <th style="font-size: 11px; text-align: left; font-family: calibri;">DESTINO</th>
                                                    <th style="font-size: 11px; text-align: left; font-family: calibri;">ENVIA</th>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">PAGADO</th>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">ESTADO</th>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">ENTREGADO</th>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">ESTADO ENVIO</th>
                                                    <th></th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <asp:Repeater runat="server" ID="rptct_EnviosFac">
                                                    <ItemTemplate>
                                                        <tr>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# Eval("NumFactura")%></td>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# Eval("FecFactura", "{0:dd/MM/yyyy}")%></td>
                                                            <td style="font-size: 11px; text-align: right; font-family: calibri;"><%# Eval("Importe", "{0:c}")%></td>
                                                            <td style="font-size: 11px; text-align: left; font-family: calibri;"><%# Eval("DescParada")%></td>
                                                            <td style="font-size: 11px; text-align: left; font-family: calibri;"><%# Eval("DescParadaDestino")%></td>
                                                            <td style="font-size: 11px; text-align: left; font-family: calibri;"><%# Eval("QuienEnvia")%></td>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# IIf(CBool(Eval("Pagado")), "PAGADO", "PENDIENTE")%></td>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# Eval("DescEstado")%></td>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# IIf(Eval("Entregado").ToString = "S", "SI", "PENDIENTE")%></td>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# Eval("DescEstadoEnvio")%></td>
                                                            <td>
                                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdFactura").ToString %>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                            </td>

                                                        </tr>
                                                    </ItemTemplate>
                                                </asp:Repeater>

                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                                <div class="tab-pane" id="tab-second">
                                    <div class="table-responsive">
                                        <table class="table datatable">
                                            <thead>
                                                <tr>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri; width: 70px;">FACTURA</th>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">FECHA</th>
                                                    <th style="font-size: 11px; text-align: right; font-family: calibri;">IMPORTE</th>
                                                    <th style="font-size: 11px; text-align: left; font-family: calibri;">ORIGEN</th>
                                                    <th style="font-size: 11px; text-align: left; font-family: calibri;">DESTINO</th>
                                                    <th style="font-size: 11px; text-align: left; font-family: calibri;">ENVIA</th>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">PAGADO</th>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">ESTADO</th>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">ENTREGADO</th>
                                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">ESTADO ENVIO</th>
                                                    <th></th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <asp:Repeater runat="server" ID="rptct_Envios">
                                                    <ItemTemplate>
                                                        <tr>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# Eval("NumFactura")%></td>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# Eval("FecFactura", "{0:dd/MM/yyyy}")%></td>
                                                            <td style="font-size: 11px; text-align: right; font-family: calibri;"><%# Eval("Importe", "{0:c}")%></td>
                                                            <td style="font-size: 11px; text-align: left; font-family: calibri;"><%# Eval("DescParada")%></td>
                                                            <td style="font-size: 11px; text-align: left; font-family: calibri;"><%# Eval("DescParadaDestino")%></td>
                                                            <td style="font-size: 11px; text-align: left; font-family: calibri;"><%# Eval("QuienEnvia")%></td>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# IIf(CBool(Eval("Pagado")), "PAGADO", "PENDIENTE")%></td>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# Eval("DescEstado")%></td>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# IIf(Eval("Entregado").ToString = "S", "SI", "PENDIENTE")%></td>
                                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# Eval("DescEstadoEnvio")%></td>
                                                            <td>
                                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdFactura").ToString %>'><i class="btn btn btn-success btn-sm">Editar</i></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                    </ItemTemplate>
                                                </asp:Repeater>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>

                        </div>

                    </div>

                </div>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false">

                    <div class="col-md-6">
                        <asp:TextBox ID="tbIdEnvioFac" runat="server" Visible="false"></asp:TextBox>
                        <asp:TextBox ID="tbTipFactura" runat="server" Visible="false"></asp:TextBox>
                        <asp:TextBox ID="tbEstado" runat="server" Visible="false"></asp:TextBox>
                        <div class="form-group">
                            <label class="col-md-2 col-xs-12 control-label">FACTURA</label>
                            <div class="col-md-2 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbNumFactura" runat="server"></asp:TextBox>
                            </div>
                            <div class="col-md-2 col-xs-12">
                                <b>
                                    <asp:Label CssClass="form-control" ID="lblEstado" runat="server" TabIndex="1" ForeColor="Blue"></asp:Label>
                                </b>
                            </div>

                            <label class="col-md-2 col-xs-12 control-label">FECHA</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" TextMode="Date" ID="tbFecFactura" TextMode="Date" runat="server"></asp:TextBox>
                            </div>

                        </div>
                        <div class="form-group">
                            <label class="col-md-2 col-xs-12 control-label">IMPORTE</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbImporte" runat="server"></asp:TextBox>
                            </div>
                            <label class="col-md-2 col-xs-12 control-label">PAGADO</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:CheckBox ID="chkPagado" runat="server" Text=" - El que envía pagó el envío -" />
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-2 col-xs-12 control-label">ESTADO ENVIO</label>
                            <div class="col-md-4 col-xs-12">
                                <uc1:uc_EstadoEnvio runat="server" ID="uc_EstadoEnvio" />
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-2 col-xs-12 control-label">ORIGEN</label>
                            <div class="col-md-4 col-xs-12">
                                <uc1:uc_Agencias runat="server" ID="uc_Agencias" />
                                <asp:TextBox CssClass="form-control" ID="tbIdAgencia" runat="server" Visible="false"></asp:TextBox>
                            </div>
                            <label class="col-md-2 col-xs-12 control-label">DESTINO</label>
                            <div class="col-md-4 col-xs-12">
                                <uc1:uc_Agencias runat="server" ID="uc_AgenciaDestino" />
                                <asp:TextBox CssClass="form-control" ID="tbIdAgenciaDestino" runat="server" Visible="false"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="col-md-6">
                        <div class="form-group">
                            <label class="col-md-2 col-xs-12 control-label">QUIEN ENVIA</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbQuienEnvia" runat="server"></asp:TextBox>
                            </div>
                            <label class="col-md-2 col-xs-12 control-label">CEDULA</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control cedula" ID="tbCedula" runat="server" MaxLength="13" placeholder="___-_______-_"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-2 col-xs-12 control-label">TEL. ENVIA</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbTelEnvia" runat="server"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-2 col-xs-12 control-label">QUIEN RECIBE</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbQuienRecibe" runat="server"></asp:TextBox>
                            </div>
                            <label class="col-md-2 col-xs-12 control-label">CEDULA</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control cedula" ID="tbCedulaRecibe" runat="server" MaxLength="13" placeholder="___-_______-_"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="col-md-2 col-xs-12 control-label">TEL. RECIBE</label>
                            <div class="col-md-4 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbTelRecibe" runat="server"></asp:TextBox>
                            </div>
                        </div>

                        <div class="form-group">
                            <label class="col-md-2 col-xs-12 control-label">COMENTARIO</label>
                            <div class="col-md-10 col-xs-12">
                                <asp:TextBox CssClass="form-control" ID="tbComentario" runat="server" TextMode="MultiLine" Height="200px"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                </div>

            </div>

        </div>

    </div>

</asp:Content>

