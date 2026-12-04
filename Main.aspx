<%@ Page Language="VB" AutoEventWireup="false" CodeBehind="Main.aspx.vb" Inherits="wfFacturacion.Main" %>

<!DOCTYPE html>
<html lang="es-DO" class="body-full-height">
<head>
    <title>ASODUMIHA - Sistema de Gestion</title>
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta http-equiv="X-UA-Compatible" content="IE=edge" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link rel="icon" href="favicon.ico" type="image/x-icon" />
    <link rel="stylesheet" type="text/css" href="css/theme-default.css" />
    <style type="text/css">
        /* Icono de cada modulo: cuadro redondeado de color con glifo vectorial blanco (Font Awesome). */
        .mod-ico { width: 70px; height: 70px; border-radius: 14px; display: flex; align-items: center; justify-content: center;
                   color: #fff; font-size: 34px; box-shadow: 0 3px 8px rgba(0,0,0,.18); transition: transform .15s ease; }
        .widget-item-icon:hover .mod-ico { transform: scale(1.06); }
        .mod-ico.fact  { background: linear-gradient(135deg, #1f6fb2, #174a7c); }
        .mod-ico.rod   { background: linear-gradient(135deg, #e08a1e, #b9650a); }
        .mod-ico.ig    { background: linear-gradient(135deg, #2e9e6b, #1c7048); }
        .mod-ico.comp  { background: linear-gradient(135deg, #8a4fb8, #62358a); }
        .mod-ico.ctrl  { background: linear-gradient(135deg, #3a7d8c, #25565f); }
        .mod-ico.env   { background: linear-gradient(135deg, #c8503e, #94332a); }
        .mod-ico.lav   { background: linear-gradient(135deg, #29a3d6, #1b76a0); }
    </style>
    <style type="text/css">
        .asd-login-split {
            width: 100%;
            min-height: 100vh;
            display: flex;
            flex-wrap: wrap;
        }
        .asd-login-left,
        .asd-login-right {
            width: 50%;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .asd-login-left {
            background-color: #1a3a5c;
            padding: 40px 20px;
        }
        .asd-login-left-inner {
            text-align: center;
            max-width: 380px;
        }
        .asd-login-logo {
            max-width: 220px;
            width: 100%;
            height: auto;
        }
        .asd-login-slogan {
            color: #aad4f5;
            font-size: 18px;
            font-weight: 300;
            margin-top: 25px;
            line-height: 1.4;
        }
        .asd-login-right {
            background-color: #f4f6f8;
            padding: 40px 20px;
        }
        .asd-login-box {
            width: 100%;
            max-width: 360px;
        }
        .asd-login-title {
            color: #1a3a5c;
            font-size: 19px;
            font-weight: 400;
            margin-bottom: 20px;
        }
        .asd-login-footer {
            width: 100%;
            max-width: 360px;
            margin-top: 15px;
            color: #888;
            font-size: 12px;
        }
        @media (max-width: 767px) {
            .asd-login-left,
            .asd-login-right {
                width: 100%;
                min-height: auto;
            }
            .asd-login-left {
                padding: 30px 20px;
            }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">

        <%-- ===================== PANEL LOGIN ===================== --%>
        <div id="divLogin" runat="server">
            <div class="asd-login-split">
                <div class="asd-login-left">
                    <div class="asd-login-left-inner">
                        <img src="Imagenes/Empresa de Transporte Asodumiha.ico" alt="ASODUMIHA" class="asd-login-logo" />
                        <div class="asd-login-slogan">Transportando tu confianza, cada kilometro cuenta</div>
                    </div>
                </div>
                <div class="asd-login-right">
                    <div>
                        <div class="asd-login-box">
                            <div class="asd-login-title"><strong>ASODUMIHA</strong>, Ingrese sus datos</div>

                            <asp:Label ID="lblError" runat="server" Text="" ForeColor="Red"
                                CssClass="col-md-12" style="display:block; margin-bottom:8px;"></asp:Label>

                            <div class="form-group">
                                <div class="col-md-12">
                                    <asp:TextBox ID="tbUsuario" runat="server" CssClass="form-control"
                                        placeholder="Usuario"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <div class="col-md-12">
                                    <asp:TextBox ID="tbPassword" runat="server" CssClass="form-control"
                                        TextMode="Password" placeholder="Contrasena"></asp:TextBox>
                                </div>
                            </div>
                            <div class="form-group">
                                <div class="col-md-6">
                                    &nbsp;
                                </div>
                                <div class="col-md-6">
                                    <asp:Button ID="btnLogin" runat="server" CssClass="btn btn-info btn-block"
                                        Text="Ingresar" />
                                </div>
                            </div>
                        </div>
                        <div class="asd-login-footer">
                            <div class="pull-left">
                                &copy; 2024 ASODUMIHA
                            </div>
                            <div class="pull-right">
                                <asp:Label ID="lblVersion" runat="server" Text="v1.0"></asp:Label>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <%-- ===================== MODAL: cambio de clave (clave inicial 12345) ===================== --%>
        <div class="modal fade" id="modalClave" tabindex="-1" role="dialog" aria-labelledby="modalClaveLabel">
            <div class="modal-dialog" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <h4 class="modal-title" id="modalClaveLabel">Cambiar clave</h4>
                    </div>
                    <div class="modal-body">
                        <p>Su clave es la inicial. Debe cambiarla para continuar.</p>
                        <asp:Label ID="lblErrorClave" runat="server" ForeColor="Red" EnableViewState="false"
                            style="display:block; margin-bottom:8px;"></asp:Label>
                        <div class="form-group">
                            <label>Nueva clave</label>
                            <asp:TextBox ID="tbClaveNueva" runat="server" CssClass="form-control" TextMode="Password" autocomplete="new-password"></asp:TextBox>
                        </div>
                        <div class="form-group">
                            <label>Confirmar nueva clave</label>
                            <asp:TextBox ID="tbClaveConfirma" runat="server" CssClass="form-control" TextMode="Password" autocomplete="new-password"></asp:TextBox>
                        </div>
                        <div class="checkbox">
                            <label><input type="checkbox" id="chkMostrarClave" onclick="asdMostrarClave(this.checked)" /> Mostrar nueva clave y confirmacion</label>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <asp:Button ID="btnCambiarClave" runat="server" CssClass="btn btn-primary" Text="Cambiar clave" />
                    </div>
                </div>
            </div>
        </div>
        <script type="text/javascript">
            // Muestra u oculta la nueva clave y su confirmacion (no la clave actual)
            function asdMostrarClave(ver) {
                var ids = ['<%= tbClaveNueva.ClientID %>', '<%= tbClaveConfirma.ClientID %>'];
                for (var i = 0; i < ids.length; i++) { document.getElementById(ids[i]).type = ver ? 'text' : 'password'; }
            }
        </script>

        <%-- ===================== PANEL MENU PRINCIPAL ===================== --%>
        <div id="divMenu" runat="server" visible="false">

            <div class="col-md-12" style="background-color:#1a3a5c; padding:10px 20px; margin-bottom:20px;">
                <div class="col-md-8">
                    <h3 style="color:white; margin:5px 0;">
                        <b>ASODUMIHA</b>
                        <small style="color:#aad4f5; font-size:14px;">
                            &nbsp;&nbsp;<asp:Label ID="lblNombreComp" runat="server"></asp:Label>
                        </small>
                    </h3>
                </div>
                <div class="col-md-4 pull-right" style="text-align:right; padding-top:8px;">
                    <span style="color:#aad4f5; font-size:12px;">
                        Usuario: <asp:Label ID="lblNomUsuario" runat="server" style="color:white;"></asp:Label>
                    </span>
                    &nbsp;&nbsp;
                    <asp:Button ID="btnSalir" runat="server" CssClass="btn btn-danger btn-sm"
                        Text="Salir" CausesValidation="false" />
                </div>
            </div>

            <div class="col-md-12">
                <asp:Panel runat="server" ID="pnlMensaje" CssClass="alert alert-info" Visible="false">
                    <asp:Label ID="lblMensaje" runat="server" Text=""></asp:Label>
                </asp:Panel>
            </div>

            <div class="col-md-12" style="padding: 20px;">
                <div class="row">

                    <%-- Facturacion --%>
                    <div class="col-md-4" style="margin-bottom:20px;">
                        <asp:LinkButton ID="lnkFacturacion" runat="server" CssClass="widget widget-default widget-item-icon"
                                        style="display:block; text-decoration:none; color:inherit;">
                            <div class="col-md-3" style="padding:10px;">
                                <div class="mod-ico fact"><span class="fa fa-file-text"></span></div>
                            </div>
                            <div class="col-md-9" style="padding:15px 5px;">
                                <h4 style="margin:5px 0; color:#1a3a5c;"><b>FACTURACION</b></h4>
                                <p style="font-size:12px; color:#555;">Combustibles, partes y cobros</p>
                            </div>
                        </asp:LinkButton>
                    </div> 

                    <%-- Rodajes --%>
                    <div class="col-md-4" style="margin-bottom:20px;">
                        <asp:LinkButton ID="lnkRodajes" runat="server" CssClass="widget widget-default widget-item-icon"
                                        style="display:block; text-decoration:none; color:inherit;">
                            <div class="col-md-3" style="padding:10px;">
                                <div class="mod-ico rod"><span class="fa fa-bus"></span></div>
                            </div>
                            <div class="col-md-9" style="padding:15px 5px;">
                                <h4 style="margin:5px 0; color:#1a3a5c;"><b>RODAJES</b></h4>
                                <p style="font-size:12px; color:#555;">Control de Rodajes</p>
                            </div>
                        </asp:LinkButton>
                    </div>

                    <%-- Ingresos y Gastos --%>
                    <div class="col-md-4" style="margin-bottom:20px;">
                        <asp:LinkButton ID="lnkIngGastos" runat="server" CssClass="widget widget-default widget-item-icon"
                                        style="display:block; text-decoration:none; color:inherit;">
                            <div class="col-md-3" style="padding:10px;">
                                <div class="mod-ico ig"><span class="fa fa-balance-scale"></span></div>
                            </div>
                            <div class="col-md-9" style="padding:15px 5px;">
                                <h4 style="margin:5px 0; color:#1a3a5c;"><b>INGRESOS Y GASTOS</b></h4>
                                <p style="font-size:12px; color:#555;">Control flujo de efectivo</p>
                            </div>
                        </asp:LinkButton>
                    </div>

                    <%-- Compras --%>
                    <div class="col-md-4" style="margin-bottom:20px;">
                        <asp:LinkButton ID="lnkCompras" runat="server" CssClass="widget widget-default widget-item-icon" 
                                        style="display:block; text-decoration:none; color:inherit;">
                            <div class="col-md-3" style="padding:10px;">
                                <div class="mod-ico comp"><span class="fa fa-shopping-cart"></span></div>
                            </div>
                            <div class="col-md-9" style="padding:15px 5px;">
                                <h4 style="margin:5px 0; color:#1a3a5c;"><b>COMPRAS</b></h4>
                                <p style="font-size:12px; color:#555;">Compra de Suplementos</p>

                            </div>
                        </asp:LinkButton>
                    </div>

                    <%-- Controles --%>
                    <div class="col-md-4" style="margin-bottom:20px;">
                        <asp:LinkButton ID="LnkControles" runat="server" CssClass="widget widget-default widget-item-icon" 
                                        style="display:block; text-decoration:none; color:inherit;">
                            <div class="col-md-3" style="padding:10px;">
                                <div class="mod-ico ctrl"><span class="fa fa-clipboard"></span></div>
                            </div>
                            <div class="col-md-9" style="padding:15px 5px;">
                                <h4 style="margin:5px 0; color:#1a3a5c;"><b>CONTROLES</b></h4>
                                <p style="font-size:12px; color:#555;">Gestion de Controles</p>
                            </div>
                        </asp:LinkButton>
                    </div>

                    <%-- Envios --%>
                    <div class="col-md-4" style="margin-bottom:20px;">
                        <asp:LinkButton ID="lnkEnvios" runat="server" CssClass="widget widget-default widget-item-icon" 
                                        style="display:block; text-decoration:none; color:inherit;">
                            <div class="col-md-3" style="padding:10px;">
                                <div class="mod-ico env"><span class="fa fa-truck"></span></div>
                            </div>
                            <div class="col-md-9" style="padding:15px 5px;">
                                <h4 style="margin:5px 0; color:#1a3a5c;"><b>ENVIOS</b></h4>
                                <p style="font-size:12px; color:#555;">Envios y resección de Paquetes</p>
                            </div>
                        </asp:LinkButton>
                    </div>

                    <%-- Lavado de vehiculos --%>
                    <div class="col-md-4" style="margin-bottom:20px;">
                        <asp:LinkButton ID="lnkLavados" runat="server" CssClass="widget widget-default widget-item-icon" 
                                        style="display:block; text-decoration:none; color:inherit;">
                            <div class="col-md-3" style="padding:10px;">
                                <div class="mod-ico lav"><span class="fa fa-car"></span></div>
                            </div>
                            <div class="col-md-9" style="padding:15px 5px;">
                                <h4 style="margin:5px 0; color:#1a3a5c;"><b>LAVADO</b></h4>
                                <p style="font-size:12px; color:#555;">Lavado de vehículos de la Rampa</p>
                            </div>
                        </asp:LinkButton>
                    </div>

                    <%-- Prestamos --%>
<%--                    <div class="col-md-4" style="margin-bottom:20px;">
                        <asp:LinkButton ID="lnkPrestamos" runat="server" CssClass="widget widget-default widget-item-icon" style="display:block; text-decoration:none; color:inherit;">
                            <div class="col-md-3" style="padding:10px;">
                                <span class="fa fa-money" style="font-size:50px; color:#1a3a5c;"></span>
                            </div>
                            <div class="col-md-9" style="padding:15px 5px;">
                                <h4 style="margin:5px 0; color:#1a3a5c;"><b>PRESTAMOS</b></h4>
                                <p style="font-size:12px; color:#555;">Gestion de prestamos y cobros</p>
                            </div>
                        </asp:LinkButton>
                    </div>--%>

                </div>
            </div>

        </div>

    </form>

    <!-- START PRELOADS -->
    <audio id="audio-alert" src="audio/alert.mp3" preload="auto"></audio>
    <audio id="audio-fail" src="audio/fail.mp3" preload="auto"></audio>
    <!-- END PRELOADS -->

    <!-- START SCRIPTS -->
    <!-- START PLUGINS -->
    <script type="text/javascript" src="js/plugins/jquery/jquery.min.js"></script>
    <script type="text/javascript" src="js/plugins/jquery/jquery-ui.min.js"></script>
    <script type="text/javascript" src="js/plugins/bootstrap/bootstrap.min.js"></script>
    <!-- END PLUGINS -->

    <!-- THIS PAGE PLUGINS -->
    <script type='text/javascript' src='js/plugins/icheck/icheck.min.js'></script>
    <script type="text/javascript" src="js/plugins/mcustomscrollbar/jquery.mCustomScrollbar.min.js"></script>
    <script type="text/javascript" src="js/plugins/datatables/jquery.dataTables.min.js"></script>    

    <script type="text/javascript" src="js/plugins/bootstrap/bootstrap-datepicker.js"></script>
    <script type="text/javascript" src="js/plugins/bootstrap/bootstrap-timepicker.min.js"></script>
    <script type="text/javascript" src="js/plugins/bootstrap/bootstrap-colorpicker.js"></script>
    <script type="text/javascript" src="js/plugins/bootstrap/bootstrap-file-input.js"></script>
    <script type="text/javascript" src="js/plugins/bootstrap/bootstrap-select.js"></script>
    <script type="text/javascript" src="js/plugins/tagsinput/jquery.tagsinput.min.js"></script>

    <script type="text/javascript" src="js/plugins/tableexport/tableExport.js"></script>
	<script type="text/javascript" src="js/plugins/tableexport/jquery.base64.js"></script>
	<script type="text/javascript" src="js/plugins/tableexport/html2canvas.js"></script>
	<script type="text/javascript" src="js/plugins/tableexport/jspdf/libs/sprintf.js"></script>
	<script type="text/javascript" src="js/plugins/tableexport/jspdf/jspdf.js"></script>
	<script type="text/javascript" src="js/plugins/tableexport/jspdf/libs/base64.js"></script>

    <script type='text/javascript' src='js/plugins/validationengine/languages/jquery.validationEngine-en.js'></script>
    <script type='text/javascript' src='js/plugins/validationengine/jquery.validationEngine.js'></script>
    <script type='text/javascript' src='js/plugins/jquery-validation/jquery.validate.js'></script>
    <script type='text/javascript' src='js/plugins/maskedinput/jquery.maskedinput.min.js'></script>
    <!-- END PAGE PLUGINS -->

    <!-- START TEMPLATE -->
    <script type="text/javascript" src="js/settings.js"></script>
    <script type="text/javascript" src="js/plugins.js"></script>
    <script type="text/javascript" src="js/actions.js"></script>
    <!-- END TEMPLATE -->

</body>
</html>
