<%@ Page Title="" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="Ig_rpt_Comb_Ano_Cobro.aspx.vb" Inherits="wfFacturacion.Ig_rpt_Comb_Ano_Cobro" %>

<%@ Register Assembly="Microsoft.ReportViewer.WebForms, Version=15.0.0.0, Culture=neutral, PublicKeyToken=89845dcd8080cc91" Namespace="Microsoft.Reporting.WebForms" TagPrefix="rsweb" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <div class="col-md-6">
                <h3><b>CUADRO COBRO COMBUSTIBLES AÑO</b></h3>
            </div>
            <div class="pull-right col-md-6">
                <div class="pull-right">
                    <asp:Button ID="btnProcesar" runat="server" CssClass="btn btn-primary" Text="PROCESAR" OnClientClick="this.form.target='_blank'; setTimeout(function () { document.forms[0].target = ''; }, 0);" />
                    <asp:Button ID="btnListar" runat="server" CssClass="btn btn-default" Text="RETORNAR" CausesValidation="false" />
                    <asp:Button ID="btnSalir" runat="server" CssClass="btn btn-default" Text="SALIR" CausesValidation="false" />
                </div>
            </div>
        </div>
        <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
            <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
            <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
        </asp:Panel>
        <div class="panel panel-primary" style="border: thin solid #008080">
            <div class="panel-body">
                <div id="divFormulario" runat="server" class="col-md-12">
                    <div class="form-group">
                        <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">FICHA DESDE</label>
                        <div class="col-md-2 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbFichaDesde" runat="server"></asp:TextBox>
                        </div>
                        <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">FICHA HASTA</label>
                        <div class="col-md-2 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbFichaHasta" runat="server"></asp:TextBox>
                        </div>
                    </div>
                    <div class="form-group">
                        <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">PERIODO DEL</label>
                        <div class="col-md-3 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbFecDesde" runat="server"></asp:TextBox>
                        </div>
                        <label style="font-size:11px; font-family:Calibri;" class="col-md-1 col-xs-12 control-label">AL</label>
                        <div class="col-md-3 col-xs-12">
                            <asp:TextBox CssClass="form-control" ID="tbFecHasta" runat="server"></asp:TextBox>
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
