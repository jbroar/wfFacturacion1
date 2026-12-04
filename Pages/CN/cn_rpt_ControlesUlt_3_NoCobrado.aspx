<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Controles.master" AutoEventWireup="false" CodeBehind="cn_rpt_ControlesUlt_3_NoCobrado.aspx.vb" Inherits="wfFacturacion.cn_rpt_ControlesUlt_3_NoCobrado" %>
<%@ Register Src="~/UserControl/FC/uc_Impresoras.ascx" TagPrefix="uc1" TagName="uc_Impresoras" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <h3><b>CONTROLES PENDIENTES (3 FACTURAS)</b></h3>
        </div>
        <div id="divFormulario" runat="server" class="col-md-12">
            <uc1:uc_Impresoras runat="server" ID="ucImpresoras" />
            <div class="form-group">
                <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">FECHA CORTE</label>
                <div class="col-md-3 col-xs-12">
                    <asp:TextBox ID="tbFecCorte" TextMode="Date" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
            </div>
            <div class="form-group">
                <div class="col-md-12">
                    <asp:Button ID="btnProcesar" runat="server" CssClass="btn btn-primary" Text="Procesar" />
                    &nbsp;
                    <asp:Button ID="btnSalir" runat="server" CssClass="btn btn-default" Text="Salir" CausesValidation="false" />
                </div>
            </div>
        </div>
    </div>

    <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
        <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
        <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
    </asp:Panel>

</asp:Content>


