<%@ Control Language="VB" AutoEventWireup="false" CodeBehind="uc_Origen.ascx.vb" Inherits="wfFacturacion.uc_Origen" %>

<asp:DropDownList ID="drpOrigen" runat="server" CssClass="col-md-12 form-control">
    <asp:ListItem Selected="True" Value="0">Origen</asp:ListItem>
    <asp:ListItem Value="1">Ingreso</asp:ListItem>
    <asp:ListItem Value="2">Gasto</asp:ListItem>
</asp:DropDownList>
