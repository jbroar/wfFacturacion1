<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_rpt_FacturasFechas.aspx.vb" Inherits="wfFacturacion.fc_rpt_FacturasFechas" %>

<%@ Register Assembly="Microsoft.ReportViewer.WebForms, Version=15.0.0.0, Culture=neutral, PublicKeyToken=89845dcd8080cc91" Namespace="Microsoft.Reporting.WebForms" TagPrefix="rsweb" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <h3><b>FACTURAS POR FECHAS</b></h3>
        </div>
        <div id="divFormulario" runat="server" class="col-md-12">
            <div class="form-group">
                <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">TIPO FACTURA</label>
                <div class="col-md-3 col-xs-12">
                    <asp:DropDownList ID="drpTipFactura" runat="server" CssClass="form-control">
                        <asp:ListItem Value="0" Text="NO DISPONIBLE"></asp:ListItem>
                        <asp:ListItem Value="1" Text="RODAJES"></asp:ListItem>
                        <asp:ListItem Value="2" Text="PARTES"></asp:ListItem>
                        <asp:ListItem Value="4" Text="TRANSFERENCIAS"></asp:ListItem>
                        <asp:ListItem Value="9" Text="TODOS"></asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>
            <div class="form-group">
                <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">FECHA DESDE</label>
                <div class="col-md-3 col-xs-12">
                    <asp:TextBox ID="tbFecDesde" TextMode="Date" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
            </div>
            <div class="form-group">
                <label style="font-size:11px; font-family:Calibri;" class="col-md-2 col-xs-12 control-label">FECHA HASTA</label>
                <div class="col-md-3 col-xs-12">
                    <asp:TextBox ID="tbFecHasta" TextMode="Date" runat="server" CssClass="form-control"></asp:TextBox>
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


