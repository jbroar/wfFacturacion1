<%@ Page Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_CargarDep_Ck_XLS.aspx.vb" Inherits="wfFacturacion.ig_CargarDep_Ck_XLS" Title="Untitled Page" %>
<%@ Register Src="~/UserControl/IG/uc_IgCargaExcel.ascx" TagPrefix="uc1" TagName="uc_IgCargaExcel" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">
    <uc1:uc_IgCargaExcel runat="server" ID="ucCarga" Titulo="CARGAR DEPOSITOS Y CHEQUES (XLS/CSV)" TiposPermitidos="DP,CK" />
</asp:Content>
