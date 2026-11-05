<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_Ingresos.aspx.vb" Inherits="wfFacturacion.ig_Ingresos" %>

<%@ Register Src="~/UserControl/IG/uc_IgOperaciones.ascx" TagPrefix="uc1" TagName="uc_IgOperaciones" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">
    <uc1:uc_IgOperaciones runat="server" ID="ucOperaciones" Titulo="INGRESOS (DEPOSITOS)" TipDoc="DP" MostrarCargaAuto="true" />
</asp:Content>