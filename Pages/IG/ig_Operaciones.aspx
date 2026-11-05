<%@ Page Title="" EnableEventValidation="false" Language="VB" MasterPageFile="~/Site_IngresosGastos.master" AutoEventWireup="false" CodeBehind="ig_Operaciones.aspx.vb" Inherits="wfFacturacion.ig_operaciones" %>

<%@ Register Src="~/UserControl/IG/uc_IgOperaciones.ascx" TagPrefix="uc1" TagName="uc_IgOperaciones" %>

<asp:Content runat="server" ContentPlaceHolderID="MainContent" ID="contenidoPagina">
    <uc1:uc_IgOperaciones runat="server" ID="ucOperaciones" Titulo="OPERACIONES" TipDoc="" PermiteCrear="false" PermiteEditar="false" PermiteAnular="false" />
</asp:Content>