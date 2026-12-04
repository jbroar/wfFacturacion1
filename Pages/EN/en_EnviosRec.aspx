<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Envios.master" AutoEventWireup="false" Inherits="wfFacturacion.en_EnviosRec" Codebehind="en_EnviosRec.aspx.vb" %>

<%@ register src="~/UserControl/CT/uc_Paradas.ascx" tagprefix="uc1" tagname="uc_Paradas" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">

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
                        <asp:Button ID="btnPagar" runat="server" CssClass="btn btn-danger" Text="APLICAR PAGO" Visible="false" />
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
            -
                <asp:TextBox  ID="tbTipFactura" runat="server" Visible="False"></asp:TextBox>
                <asp:TextBox  ID="tbIdEnvioFac" runat="server" Visible="False"></asp:TextBox>
            <%--    <asp:TextBox  ID="tbComentario" runat="server" Visible="False"></asp:TextBox>--%>
                <%--<asp:TextBox  ID="tbEstado" runat="server" Visible="False"></asp:TextBox>--%>                
            
            <div class="panel-body">
                <div id="divListado" runat="server" class="col-md-12">
                    <div class="table-responsive">
                        <table class="table datatable">
                            <thead>
                                <tr>
                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">FACTURA</th>
                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">FECHA</th>
                                    <th style="font-size: 11px; text-align: right; font-family: calibri;">IMPORTE</th>
                                    <th style="font-size: 11px; text-align: left; font-family: calibri;">DESTINO</th>
                                    <th style="font-size: 11px; text-align: left; font-family: calibri;">ENVIA</th>
                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">ESTADO ENVIO</th>
                                    <th style="font-size: 11px; text-align: center; font-family: calibri;">COBRO</th>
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
                                            <td style="font-size: 11px; text-align: left; font-family: calibri;"><%# Eval("DescParadaDestino")%></td>
                                            <td style="font-size: 11px; text-align: left; font-family: calibri;"><%# Eval("QuienEnvia")%></td>
                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# Eval("DescEstadoEnvio")%></td>
                                            <td style="font-size: 11px; text-align: center; font-family: calibri;"><%# IIf(CBool(Eval("Pagado")), "PAGADO", "COBRAR A LA ENTREGA")%></td>
                                            <td>
                                                <asp:LinkButton runat="server" ID="lnkSelect" CommandName="select" CommandArgument='<%# Eval("IdFactura").ToString %>'><i class="btn btn btn-<%# IIf(CBool(Eval("Pagado")), "success", "danger")%> btn-sm"><%# IIf(CBool(Eval("Pagado")), "Entregar", "Cobrar")%></i></asp:LinkButton>
                                            </td>

                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>

                            </tbody>
                        </table>
                    </div>
                </div>
                <div id="divFormulario" runat="server" class="col-md-12" visible="false"> 
 
                    <div class="col-md-12"> 
                        <div class="col-md-6"> 
 
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">IdEnvioRec</label>
                                <div class="col-md-3 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbIdEnvioRec" runat="server" TabIndex="2" ForeColor="Blue"></asp:TextBox>
                                </div>
                                <div class="col-md-6">
                                    <b>
                                        <asp:Label CssClass="form-control" ID="lblEstado" runat="server" TabIndex="1" ForeColor="Blue"></asp:Label>
                                    </b>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">NUMRECIBO</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbNumRecibo" runat="server"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">FECRECIBO</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" TextMode="Date" ID="tbFecRecibo" TextMode="Date" runat="server"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">PARADA</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbIdParada" runat="server"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">HORA</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbHora" runat="server"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">RECIBE</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbRecibe" runat="server"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">CEDULA</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control cedula" ID="tbCedula" runat="server" MaxLength="13" placeholder="___-_______-_"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">TEL. RECIBE</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbTelRecibe" runat="server"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">DESPACHA</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbDespacha" runat="server"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">COBRADO</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbCobrado" runat="server"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">COBRO</label>
                                <div class="col-md-9 col-xs-12">
                                    <b>
                                        <asp:Label ID="lblPagoEntrega" runat="server"></asp:Label>
                                    </b>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">ESTADO</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbEstado" runat="server"></asp:TextBox>
                                </div>
                            </div>

                        </div> 
 
                        <div class="col-md-6"> 
                            <div class="form-group">
                                <label class="col-md-3 col-xs-12 control-label">COMENTARIO</label>
                                <div class="col-md-9 col-xs-12">
                                    <asp:TextBox CssClass="form-control" ID="tbComentario" runat="server"></asp:TextBox>
                                </div>
                            </div>
                        </div> 
                    </div> 
 
                </div> 
 
            </div> 
 
        </div> 
 
    </div> 

 
</asp:Content> 

