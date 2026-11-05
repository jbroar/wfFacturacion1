<%@ Page Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_Cons_IG.aspx.vb" Inherits="wfFacturacion.ig_Cons_IG" Title="Untitled Page" %>
<%@ Register Src="~/UserControl/IG/uc_IgCargaExcel.ascx" TagPrefix="uc1" TagName="uc_IgCargaExcel" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">
    <uc1:uc_IgCargaExcel runat="server" ID="ucCarga" Titulo="CARGAR CHEQUES POR BANCO (XLS/CSV)" TiposPermitidos="CK" />
</asp:Content>
