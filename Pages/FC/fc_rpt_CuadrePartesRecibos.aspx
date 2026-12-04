<%@ Page Title="" Language="VB" MasterPageFile="~/Site_Facturacion.master" AutoEventWireup="false" CodeBehind="fc_rpt_CuadrePartesRecibos.aspx.vb" Inherits="wfFacturacion.fc_rpt_CuadrePartesRecibos" %>

<%@ Register Assembly="Microsoft.ReportViewer.WebForms, Version=15.0.0.0, Culture=neutral, PublicKeyToken=89845dcd8080cc91" Namespace="Microsoft.Reporting.WebForms" TagPrefix="rsweb" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">

    <div class="row">
        <div class="col-md-12">
            <h3><b>CUADRE PARTES RECIBOS</b></h3>
        </div>
        <div id="divFormulario" runat="server" class="col-md-12">
            <div class="form-group">
                <label class="col-md-2 col-xs-12 control-label" style="font-size:11px; font-family:Calibri;" >FECHA</label>
                <div class="col-md-3 col-xs-12">
                    <asp:TextBox ID="tbFecha" TextMode="Date" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
            </div>
            <div class="form-group">
                <label class="col-md-2 col-xs-12 control-label" style="font-size: 12px; font-family: Calibri;">CONDICION</label>
                <div class="col-md-4 col-xs-12">
                    <asp:DropDownList ID="DrpCondicion" runat="server" CssClass="col-md-12 form-control" AutoPostBack="true">
                        <asp:ListItem Value="0" Selected="True">Condicion</asp:ListItem>
                        <asp:ListItem Value="1">Contado</asp:ListItem>
                        <asp:ListItem Value="2">Credito</asp:ListItem>
                    </asp:DropDownList>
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


