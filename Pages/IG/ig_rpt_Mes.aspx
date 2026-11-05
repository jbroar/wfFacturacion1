<%@ Page Title="" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_rpt_Mes.aspx.vb" Inherits="wfFacturacion.ig_rpt_Mes" %>

<%@ Register Assembly="Microsoft.ReportViewer.WebForms, Version=15.0.0.0, Culture=neutral, PublicKeyToken=89845dcd8080cc91" Namespace="Microsoft.Reporting.WebForms" TagPrefix="rsweb" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">
    <div class="row">
        <br />
        <div class="col-md-12">
            <div class="col-md-6"><h2><b>RESUMEN DE INGRESOS Y GASTOS MENSUAL</b></h2></div>
            <div id="divBotones" runat="server" class="pull-right col-md-6">
                <div class="pull-right">
                    <asp:Button ID="btnProcesar" runat="server" CssClass="btn btn-default" Text="PROCESAR" OnClientClick="this.form.target='_blank'; setTimeout(function () { document.forms[0].target = ''; }, 0);" />
                    <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" />
                    <asp:Button ID="btnSalir" runat="server" CssClass="btn btn-default" Text="SALIR" />
                </div>
            </div>
        </div>
        <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
            <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
            <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
        </asp:Panel>
        <div class="panel panel-primary" style="border: thin solid #008080">
            <div class="panel-body">
                <div id="divFormulario" runat="server" class="col-md-12" visible="true">
                    <div class="col-md-6">
                        <div class="form-group">
                            <div class="col-md-6 col-xs-12">
                                <asp:DropDownList ID="DrpCuentas" runat="server" CssClass="col-md-4 form-control" AutoPostBack="true">
                                </asp:DropDownList>
                            </div>
                            <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">PERIODO DEL</label>
                            <div class="col-md-3 col-xs-12"><asp:TextBox CssClass="form-control" ID="tbFecDesde" runat="server" TextMode="Date"></asp:TextBox></div>
                            <label style="font-size:11px; font-family:Calibri;" class="col-md-1 col-xs-12 control-label">AL</label>
                            <div class="col-md-3 col-xs-12"><asp:TextBox CssClass="form-control" ID="tbFecHasta" runat="server" TextMode="Date"></asp:TextBox></div>
                        </div>
                    </div>
                </div>
                <div id="divReporte" runat="server" class="col-md-12" visible="false">
                    <rsweb:ReportViewer ID="ReportViewer1" runat="server" Width="100%" Height="500px" ProcessingMode="Local" />
                </div>
            </div>
        </div>
    </div>
</asp:Content>
