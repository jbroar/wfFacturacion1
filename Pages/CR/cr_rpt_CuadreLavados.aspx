<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Rodajes.master" AutoEventWireup="false" CodeBehind ="cr_rpt_CuadreLavados.aspx.vb" Inherits="wfFacturacion.cr_rpt_CuadreLavados" %>
<%@ Register Src="~/UserControl/FC/uc_Impresoras.ascx" TagPrefix="uc1" TagName="uc_Impresoras" %>

<%@ Register Assembly="Microsoft.ReportViewer.WebForms, Version=15.0.0.0, Culture=neutral, PublicKeyToken=89845dcd8080cc91" Namespace="Microsoft.Reporting.WebForms" TagPrefix="rsweb" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <h3><b>CUADRE LAVADOS</b></h3>
        </div>
        <div id="divFormulario" runat="server" class="col-md-12">
            <div class="form-group">
                <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">FECHA</label>
                <div class="col-md-3 col-xs-12">
                    <asp:TextBox ID="tbFecha" TextMode="Date" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
            </div>
            <div class="form-group">
                <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">LÍNEA</label>
                <div class="col-md-2 col-xs-12">
                    <asp:TextBox ID="tbLinea" runat="server" CssClass="form-control" Text="25"></asp:TextBox>
                </div>
            </div>
            <div class="form-group">
                <div class="col-md-12">
                    <asp:Button ID="btnProcesar" runat="server" CssClass="btn btn-primary" Text="Procesar" OnClientClick="this.form.target='_blank'; setTimeout(function () { document.forms[0].target = ''; }, 0);" />
                    &nbsp;
                    <asp:Button ID="btnSalir" runat="server" CssClass="btn btn-default" Text="Salir" CausesValidation="false" />
                </div>
            </div>
        </div>
        <div id="divReporte" runat="server" class="col-md-12" visible="false">
            <uc1:uc_Impresoras runat="server" ID="ucImpresoras" />
            <div style="background-color: #FFFFFF; padding: 10px;">
                <rsweb:ReportViewer ID="ReportViewer1" runat="server" Width="100%" Height="1300px" ProcessingMode="Local" />
            </div>
            <div class="form-group">
                <div class="col-md-12">
                    <asp:Button ID="btnRegresar" runat="server" CssClass="btn btn-default" Text="Regresar" CausesValidation="false" />
                </div>
            </div>
        </div>
    </div>

    <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
        <button type="button" class="close" data-dismiss="alert"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
        <asp:Label ID="lblMensaje" runat="server" Text="" EnableViewState="false"></asp:Label>
    </asp:Panel>

</asp:Content>


