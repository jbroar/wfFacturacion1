<%@ Control Language="VB" AutoEventWireup="false" CodeBehind="uc_Impresoras.ascx.vb" Inherits="wfFacturacion.uc_Impresoras" %>

<div class="form-group" style="margin-bottom: 8px;">
    <label style="font-size: 11px; font-family: Calibri;" class="col-md-2 col-xs-12 control-label">IMPRESORAS DISPONIBLES</label>
    <div class="col-md-5 col-xs-12">
        <asp:DropDownList ID="drpImpresoras" runat="server" CssClass="form-control"></asp:DropDownList>
    </div>
    <div class="col-md-5 col-xs-12">
        <asp:Label ID="lblImpresoras" runat="server" Style="font-size: 11px; font-family: Calibri;"></asp:Label>
    </div>
</div>
