<%@ Control Language="VB" AutoEventWireup="false" CodeBehind="uc_IgCargaExcel.ascx.vb" Inherits="wfFacturacion.uc_IgCargaExcel" %>

<div class="row">
    <br />
    <div class="col-md-12">
        <div class="col-md-7">
            <h2><b><asp:Label ID="lblTitulo" runat="server"></asp:Label></b></h2>
        </div>
        <div class="pull-right col-md-5">
            <div class="pull-right">
                <asp:Button ID="btnPlantilla" runat="server" CssClass="btn btn-default" Text="PLANTILLA CSV" />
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
            <div class="col-md-12">
                <p style="font-size: 11px;">
                    Archivo <b>.xlsx, .xls o .csv</b> con una fila de encabezados. Columnas (el orden no importa):
                    <asp:Label ID="lblFormato" runat="server" Font-Bold="true"></asp:Label>.
                    El <b>concepto</b> se busca por su descripcion; la <b>cuenta</b> por su numero. Si <b>numero</b> va vacio se asigna el siguiente.
                    Todo se valida antes de guardar y se rechazan las filas con problemas.
                </p>
            </div>
            <div class="col-md-12" style="margin-bottom: 10px;">
                <div class="col-md-4">
                    <label style="font-size: 11px; font-family: Calibri;">ARCHIVO</label>
                    <asp:FileUpload ID="fuArchivo" runat="server" CssClass="form-control" />
                </div>
                <div class="col-md-2">
                    <label style="font-size: 11px; font-family: Calibri;">HOJA (OPCIONAL)</label>
                    <asp:TextBox CssClass="form-control" ID="tbHoja" runat="server" MaxLength="50" placeholder="Primera hoja"></asp:TextBox>
                </div>
                <div class="col-md-4">
                    <label style="font-size: 11px; font-family: Calibri;">CUENTA POR DEFECTO</label>
                    <asp:DropDownList ID="ddlCuentaDefecto" runat="server" CssClass="form-control"></asp:DropDownList>
                </div>
                <div class="col-md-2">
                    <label style="font-size: 11px; font-family: Calibri;">&nbsp;</label><br />
                    <asp:Button ID="btnProcesar" runat="server" CssClass="btn btn-primary" Text="PROCESAR" />
                </div>
            </div>

            <div id="divResultado" runat="server" visible="false" class="col-md-12">
                <div class="col-md-12" style="margin-bottom: 10px;">
                    <b>
                        Filas leidas: <asp:Label ID="lblTotal" runat="server"></asp:Label> &nbsp;|&nbsp;
                        Admitidas: <asp:Label ID="lblAdmitidas" runat="server" ForeColor="Green"></asp:Label> &nbsp;|&nbsp;
                        Rechazadas: <asp:Label ID="lblRechazadas" runat="server" ForeColor="Red"></asp:Label>
                    </b>
                    &nbsp;&nbsp;
                    <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-success btn-sm" Text="GUARDAR ADMITIDAS" Visible="false" OnClientClick="return confirm('Guardar las operaciones admitidas?');" />
                </div>

                <h4>Admitidas</h4>
                <div class="table-responsive">
                    <table class="table table-condensed">
                        <thead>
                            <tr style="font-size: 12px; font-family: calibri;">
                                <th>LINEA</th><th>FECHA</th><th>TIPO</th><th>NUMERO</th><th>CUENTA</th><th>CONCEPTO</th>
                                <th style="text-align: right;">IMPORTE</th><th>BENEFICIARIO</th><th>NOTA</th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater runat="server" ID="rptAdmitidas">
                                <ItemTemplate>
                                    <tr style="font-size: 12px; font-family: calibri;">
                                        <td><%# Eval("Linea")%></td>
                                        <td><%# Eval("Fecha", "{0:dd/MM/yyyy}")%></td>
                                        <td><%# Eval("TipDoc")%></td>
                                        <td><%# If(CInt(Eval("Numero")) = 0, "(auto)", Eval("Numero"))%></td>
                                        <td><%# Eval("NumCuenta")%></td>
                                        <td><%# Eval("Concepto")%></td>
                                        <td style="text-align: right;"><%# Eval("Importe", "{0:N2}")%></td>
                                        <td><%# Eval("Beneficiario")%></td>
                                        <td><%# Eval("Nota")%></td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>

                <h4>Rechazadas</h4>
                <div class="table-responsive">
                    <table class="table table-condensed">
                        <thead>
                            <tr style="font-size: 12px; font-family: calibri;">
                                <th>LINEA</th><th>MOTIVO</th><th>FECHA</th><th>TIPO</th><th>NUMERO</th><th>CUENTA</th><th>CONCEPTO</th><th style="text-align: right;">IMPORTE</th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater runat="server" ID="rptRechazadas">
                                <ItemTemplate>
                                    <tr style="font-size: 12px; font-family: calibri; color: #c0392b;">
                                        <td><%# Eval("Linea")%></td>
                                        <td><b><%# Eval("Motivo")%></b></td>
                                        <td><%# Eval("FechaTexto")%></td>
                                        <td><%# Eval("TipDoc")%></td>
                                        <td><%# Eval("NumeroTexto")%></td>
                                        <td><%# Eval("NumCuenta")%></td>
                                        <td><%# Eval("Concepto")%></td>
                                        <td style="text-align: right;"><%# Eval("ImporteTexto")%></td>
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
