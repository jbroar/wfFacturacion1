<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_Cheques.aspx.vb" Inherits="wfFacturacion.ig_Cheques" %>

<%@ Register Src="~/UserControl/IG/uc_IgOperaciones.ascx" TagPrefix="uc1" TagName="uc_IgOperaciones" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">
    <uc1:uc_IgOperaciones runat="server" ID="ucOperaciones" Titulo="CHEQUES" TipDoc="CK" />
</asp:Content>