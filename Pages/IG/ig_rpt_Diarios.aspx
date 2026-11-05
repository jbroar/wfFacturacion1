<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_rpt_Diarios.aspx.vb" Inherits="wfFacturacion.ig_rpt_Diarios" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <br />
        <div class="col-md-12">
            <div class="col-md-6">
                <h2><b>INGRESOS Y GASTOS POR DIA</b></h2>
            </div>
            <div class="pull-right col-md-6">
                <div class="pull-right">
                    <asp:Button ID="btnExportar" runat="server" CssClass="btn btn-default" Text="EXPORTAR CSV" />
                    <button type="button" class="btn btn-default" onclick="window.print();">IMPRIMIR</button>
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
                <div class="col-md-12" style="margin-bottom: 10px;">
                    <div class="col-md-5">
                        <label style="font-size: 11px; font-family: Calibri;">CUENTA</label>
                        <asp:DropDownList ID="DrpCuentas" runat="server" CssClass="form-control"></asp:DropDownList>
                    </div>
                    <div class="col-md-2">
                        <label style="font-size: 11px; font-family: Calibri;">MES</label>
                        <asp:TextBox CssClass="form-control" ID="tbMes" runat="server" TextMode="Month"></asp:TextBox>
                    </div>
                    <div class="col-md-2">
                        <label style="font-size: 11px; font-family: Calibri;">&nbsp;</label><br />
                        <asp:Button ID="btnProcesar" runat="server" CssClass="btn btn-primary" Text="GENERAR" />
                    </div>
                </div>
                <div id="divResultado" runat="server" class="col-md-12" visible="false">
                    <h4><b><asp:Label ID="lblTitulo" runat="server"></asp:Label></b></h4>
                    <div class="table-responsive">
                        <asp:Literal ID="litTabla" runat="server"></asp:Literal>
                    </div>
                    <p style="font-size: 10px; color: #666;">Solo operaciones activas. Las anuladas no se incluyen.</p>
                </div>
            </div>
        </div>
    </div>

</asp:Content>
