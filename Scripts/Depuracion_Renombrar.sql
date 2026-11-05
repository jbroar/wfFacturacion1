/*
 Depuracion: renombra con prefijo zz_ los objetos sin uso
 Base de datos: dbAsodumiha3
 Origen: Scripts/Depuracion_BD_y_Archivos.md (objetos sin uso en wfFacturacion ni en WebServicios.Blazor)

 Uso:
   1) Haga un respaldo completo de la base.
   2) Ejecute tal cual: con @Ejecutar = 0 solo muestra lo que haria (no cambia nada).
   3) Cambie @Ejecutar a 1 y ejecute de nuevo.
   4) Pruebe la aplicacion una semana. Para deshacer: Depuracion_Revertir.sql.
   5) Pasado ese tiempo, elimine los objetos zz_ (ver Depuracion_Eliminar al final del informe) o simplemente no los migre a la nube.

 Es idempotente: los objetos ya renombrados (zz_*) se omiten.
 Nota: con sp_rename el texto de los procedimientos/vistas conserva el nombre original en su definicion
 (solo afecta a sp_helptext); no impide que se puedan revertir.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

DECLARE @Ejecutar BIT = 0;   -- 0 = simulacion, 1 = ejecutar

DECLARE @Objetos TABLE (Esquema SYSNAME, Nombre SYSNAME, Tipo VARCHAR(2));
INSERT INTO @Objetos (Esquema, Nombre, Tipo) VALUES
    (N'dbo', N'sp_igop_rpt_Combustible_Cobro_Mes', 'P'),
    (N'dbo', N'sp_ct_EnviosRec_List_Edit', 'P'),
    (N'dbo', N'sp_ServFacturas_ClientesPend_list', 'P'),
    (N'dbo', N'sp_igop_rpt_Combustible_Cobro_Periodo', 'P'),
    (N'dbo', N'sp_ct_EnviosRec_Mant', 'P'),
    (N'dbo', N'sp_ServFacturas_delete', 'P'),
    (N'dbo', N'sp_igop_rpt_Combustible_Facturado_Mes', 'P'),
    (N'dbo', N'sp_ct_Facturas_Delete', 'P'),
    (N'dbo', N'sp_ServFacturas_edit', 'P'),
    (N'dbo', N'sp_igop_rpt_Combustible_Facturado_Periodo', 'P'),
    (N'dbo', N'sp_ct_Facturas_Est', 'P'),
    (N'dbo', N'sp_ServFacturas_est', 'P'),
    (N'dbo', N'sp_igop_rpt_Combustible_Galones_Mes', 'P'),
    (N'dbo', N'sp_ct_Facturas_List_Edit', 'P'),
    (N'dbo', N'sp_igop_rpt_Combustible_Galones_Periodo', 'P'),
    (N'dbo', N'sp_ct_Facturas_List_Pend', 'P'),
    (N'dbo', N'sp_ServFacturas_insert', 'P'),
    (N'dbo', N'sp_ct_Facturas_list_SinCobrar', 'P'),
    (N'dbo', N'sp_ServFacturas_list', 'P'),
    (N'dbo', N'fn_recibos', 'FN'),
    (N'dbo', N'sp_igop_rpt_Combustible_Gls_Mes_New', 'P'),
    (N'dbo', N'sp_ct_Facturas_list_SinCobrarChofer', 'P'),
    (N'dbo', N'sp_RecibosDetalle', 'P'),
    (N'dbo', N'fn_facturas', 'FN'),
    (N'dbo', N'sp_igop_rpt_Combustible_Gls_Periodo', 'P'),
    (N'dbo', N'sp_ct_Facturas_list_SinCobrarFicha', 'P'),
    (N'dbo', N'sp_igop_rpt_Combustible_imp_Cuadro', 'P'),
    (N'posversion', N'vw_UsuariosRoles', 'V'),
    (N'dbo', N'sp_ct_Facturas_Mant', 'P'),
    (N'dbo', N'spMant_AnularRecibos', 'P'),
    (N'dbo', N'sp_UsuariosIdentity_List', 'P'),
    (N'dbo', N'sp_ct_FacturasSinCobrarDetalle', 'P'),
    (N'dbo', N'sp_ServFacturas_update', 'P'),
    (N'dbo', N'spRpt_CuadreCobro_bck', 'P'),
    (N'dbo', N'sp_UsuariosIdentity_Edit', 'P'),
    (N'dbo', N'sp_ct_FacturasSinCobrarResumen', 'P'),
    (N'dbo', N'sp_ServFacturasCliente_edit', 'P'),
    (N'dbo', N'sp_UsuariosIdentity_LockToggle', 'P'),
    (N'dbo', N'sp_ct_Fichas', 'P'),
    (N'dbo', N'spSelect_FacturasDetalle', 'P'),
    (N'dbo', N'sp_ct_Paradas_Edit', 'P'),
    (N'dbo', N'sp_ct_Paradas_est', 'P'),
    (N'dbo', N'sp_ct_Paradas_List', 'P'),
    (N'dbo', N'fn_CalcMora', 'FN'),
    (N'dbo', N'sp_ServFacturasDetalle_delete', 'P'),
    (N'dbo', N'sp_ct_Paradas_List_Edit', 'P'),
    (N'dbo', N'sp_ServFacturasDetalle_edit', 'P'),
    (N'dbo', N'sp_ct_Paradas_Mant', 'P'),
    (N'dbo', N'sp_ServFacturasDetalle_est', 'P'),
    (N'dbo', N'sp_ct_Recibos', 'P'),
    (N'dbo', N'sp_ct_Recibos_Est', 'P'),
    (N'dbo', N'sp_ServFacturasDetalle_list', 'P'),
    (N'dbo', N'sp_ct_Recibos_List_Edit', 'P'),
    (N'dbo', N'sp_ct_Recibos_Mant', 'P'),
    (N'dbo', N'sp_ServFacturasDetalle_mant', 'P'),
    (N'dbo', N'fnTbl_DeudasFacturas', 'IF'),
    (N'dbo', N'sp_ct_RecibosDetalle_Datos', 'P'),
    (N'dbo', N'sp_ServFacturasDetalle_update', 'P'),
    (N'dbo', N'sp_ct_RecibosDetalle_est', 'P'),
    (N'dbo', N'sp_ServRecibos_edit', 'P'),
    (N'dbo', N'sp_igop_rpt_Rodaje_imp_Cuadro', 'P'),
    (N'dbo', N'sp_ct_RecibosDetalle_Mant', 'P'),
    (N'dbo', N'sp_ServRecibos_est', 'P'),
    (N'dbo', N'sp_ct_rpt_FacturasDia', 'P'),
    (N'dbo', N'sp_ServRecibos_exist', 'P'),
    (N'dbo', N'sp_ctrpt_CobrosDias', 'P'),
    (N'dbo', N'sp_ServRecibos_insert', 'P'),
    (N'dbo', N'sp_ctrpt_Multas', 'P'),
    (N'dbo', N'sp_ServRecibos_list', 'P'),
    (N'dbo', N'sp_ServRecibos_mant', 'P'),
    (N'dbo', N'sp_List_FacturasPendientes', 'P'),
    (N'dbo', N'sp_ServRecibos_update', 'P'),
    (N'dbo', N'sp_ServRecibosDetalle_edit', 'P'),
    (N'dbo', N'sp_ServRecibosDetalle_est', 'P'),
    (N'dbo', N'sp_Estados_mant', 'P'),
    (N'dbo', N'sp_ServRecibosDetalle_insert', 'P'),
    (N'dbo', N'sp_ServRecibosDetalle_insert2', 'P'),
    (N'dbo', N'sp_ServRecibosDetalle_list', 'P'),
    (N'dbo', N'sp_ServRecibosDetalle_mant', 'P'),
    (N'dbo', N'sp_ServRecibosDetalle_rpt', 'P'),
    (N'dbo', N'sp_ServRecibosDetalle_update', 'P'),
    (N'dbo', N'sp_Suplidores_insert', 'P'),
    (N'dbo', N'sp_ServServicios_delete', 'P'),
    (N'dbo', N'sp_ServServicios_edit', 'P'),
    (N'dbo', N'sp_ServServicios_est', 'P'),
    (N'dbo', N'sp_rpt_FacturasDeudasFichas', 'P'),
    (N'dbo', N'sp_Suplidores_update', 'P'),
    (N'dbo', N'sp_ServServicios_insert', 'P'),
    (N'dbo', N'sp_Medidas_List_Fecha', 'P'),
    (N'dbo', N'sp_ServServicios_mant', 'P'),
    (N'dbo', N'sp_ServServicios_update', 'P'),
    (N'dbo', N'sp_ServVehiculos_delete', 'P'),
    (N'dbo', N'sp_upgraddiagrams', 'P'),
    (N'dbo', N'sp_ServVehiculos_est', 'P'),
    (N'dbo', N'sp_MEstados_mant', 'P'),
    (N'dbo', N'sp_ServVehiculos_insert', 'P'),
    (N'dbo', N'sp_ServVehiculos_list', 'P'),
    (N'dbo', N'sp_ServVehiculos_mant', 'P'),
    (N'dbo', N'sp_ServVehiculos_Placa', 'P'),
    (N'dbo', N'spRpt_CuadreControlesTotal', 'P'),
    (N'dbo', N'sp_ServVehiculos_PlacaEdit', 'P'),
    (N'dbo', N'spRpt_Cuadrecontroles', 'P'),
    (N'dbo', N'spRpt_DeudaPendiente', 'P'),
    (N'dbo', N'sp_ServVehiculos_placaInsert', 'P'),
    (N'dbo', N'sp_ServVehiculos_update', 'P'),
    (N'dbo', N'sp_ServVehiculosClientes_list', 'P'),
    (N'dbo', N'sp_ActualizarChoferes', 'P'),
    (N'dbo', N'sp_pre_Clientes_del', 'P'),
    (N'dbo', N'sp_ActualizarChoferesFacturas', 'P'),
    (N'dbo', N'sp_pre_Clientes_est', 'P'),
    (N'dbo', N'sp_ActualizarChoferesNew', 'P'),
    (N'dbo', N'vi_CT_EstadosF', 'V'),
    (N'dbo', N'sp_Suplidores_delete', 'P'),
    (N'dbo', N'sp_pre_Clientes_ins', 'P'),
    (N'dbo', N'vi_Fichas', 'V'),
    (N'dbo', N'sp_pre_Clientes_list_edit', 'P'),
    (N'dbo', N'sp_ActualizarConsultas', 'P'),
    (N'dbo', N'vi_Tablas', 'V'),
    (N'dbo', N'sp_Upd_FacturasDeudas', 'P'),
    (N'dbo', N'sp_pre_Clientes_Mant', 'P'),
    (N'dbo', N'sp_ActualizarCuentas', 'P'),
    (N'dbo', N'viBancos', 'V'),
    (N'dbo', N'sp_pre_Clientes_upd', 'P'),
    (N'dbo', N'sp_ActualizarFacturaccion', 'P'),
    (N'dbo', N'viC_Origenes', 'V'),
    (N'dbo', N'sp_pre_Clientes_Update', 'P'),
    (N'dbo', N'sp_ActualizarPrestamos', 'P'),
    (N'dbo', N'viC_Tarifas', 'V'),
    (N'dbo', N'sp_Usuarios_insert', 'P'),
    (N'dbo', N'sp_pre_Pagos_est', 'P'),
    (N'dbo', N'sp_pre_Pagos_list_edit', 'P'),
    (N'dbo', N'sp_pre_Pagos_Mant', 'P'),
    (N'dbo', N'viCobrosRealizados', 'V'),
    (N'dbo', N'sp_Usuarios_update', 'P'),
    (N'dbo', N'sp_env_Facturas_Pendientes', 'P'),
    (N'dbo', N'sp_pre_PagosDetalle_est', 'P'),
    (N'dbo', N'viCondiciones', 'V'),
    (N'dbo', N'sp_pre_Prestamos_Cheque', 'P'),
    (N'dbo', N'sp_Anos', 'P'),
    (N'dbo', N'viDescRodaje', 'V'),
    (N'dbo', N'sp_pre_Prestamos_est', 'P'),
    (N'dbo', N'sp_env_Recibos_List', 'P'),
    (N'dbo', N'sp_pre_Prestamos_Update', 'P'),
    (N'dbo', N'sp_Aplicaciones_delete', 'P'),
    (N'dbo', N'viDiaMora', 'V'),
    (N'dbo', N'sp_pre_PrestamosCuotas_del', 'P'),
    (N'dbo', N'viE_Asignaciones', 'V'),
    (N'dbo', N'sp_pre_PrestamosCuotas_est', 'P'),
    (N'dbo', N'sp_pre_Rpt_Cuotas', 'P'),
    (N'dbo', N'sp_Aplicaciones_insert', 'P'),
    (N'dbo', N'viE_TipInteres', 'V'),
    (N'dbo', N'sp_pre_Rpt_FacturasDeudas', 'P'),
    (N'dbo', N'viE_TipPrestamos', 'V'),
    (N'dbo', N'spSelect_AcuerdosDetalle', 'P'),
    (N'dbo', N'sp_Aplicaciones_update', 'P'),
    (N'dbo', N'ViFactCombSocios', 'V'),
    (N'dbo', N'sp_pre_rpt_FacturasDeudasPrestamo', 'P'),
    (N'dbo', N'spSelect_AcuerdosPendientes', 'P'),
    (N'dbo', N'ViSociosFichas', 'V'),
    (N'dbo', N'spAct_Detalles', 'P'),
    (N'dbo', N'sp_BuscarCampos', 'P'),
    (N'dbo', N'viMedidaTanques', 'V'),
    (N'dbo', N'spAnular_Recibos', 'P'),
    (N'dbo', N'sp_pre_Rpt_ResumenDeudaPendiente', 'P'),
    (N'dbo', N'viPorcientoMora', 'V'),
    (N'dbo', N'spCalc_TotalDeuda', 'P'),
    (N'dbo', N'sp_pre_Update_Clientes', 'P'),
    (N'dbo', N'viPre_ClientePre', 'V'),
    (N'dbo', N'spConv_NumeroLetra', 'P'),
    (N'dbo', N'sp_pre_Update_Prestamos', 'P'),
    (N'dbo', N'spSelect_FichaLavado', 'P'),
    (N'dbo', N'viPre_ClientePrestamos', 'V'),
    (N'dbo', N'spCT_FacturasSinCobrar_Detalles', 'P'),
    (N'dbo', N'fn_Limp_Mask', 'FN'),
    (N'dbo', N'viPre_ClientesSinPrestamos', 'V'),
    (N'dbo', N'spIgBancos_Combo', 'P'),
    (N'dbo', N'spCT_FacturasSinCobrar_Resumen', 'P'),
    (N'dbo', N'fn_Mask', 'FN'),
    (N'dbo', N'viPre_Prestamos', 'V'),
    (N'dbo', N'spDel_Detalles', 'P'),
    (N'dbo', N'sp_Fichas_Rodaje', 'P'),
    (N'dbo', N'viPre_Recibos', 'V'),
    (N'dbo', N'spDel_Factura', 'P'),
    (N'dbo', N'sp_Fichas_SinRodaje', 'P'),
    (N'dbo', N'viReporteDeuda', 'V'),
    (N'dbo', N'sp_Fichas_todas', 'P'),
    (N'dbo', N'viRodajes', 'V'),
    (N'dbo', N'viTanques', 'V'),
    (N'dbo', N'viTipoAcuerdos', 'V'),
    (N'dbo', N'viTipoRecibos', 'V'),
    (N'dbo', N'viUnidadMedidas', 'V'),
    (N'dbo', N'viUnidadMedidaz', 'V'),
    (N'dbo', N'spRpt_ResumenPartes', 'P'),
    (N'dbo', N'sp_Ig_Cuentas_List_Edit', 'P'),
    (N'dbo', N'spRpt_ResumenCombustibles', 'P'),
    (N'dbo', N'spIgIngresos', 'P'),
    (N'dbo', N'sp_ig_Operaciones_est', 'P'),
    (N'dbo', N'spIgRpt_CierrePendiente', 'P'),
    (N'dbo', N'sp_ig_rpt_Mes_Comb', 'P'),
    (N'dbo', N'sp_ig_rpt_Mes_Rodaje', 'P'),
    (N'dbo', N'sp_ServClientes_delete', 'P'),
    (N'dbo', N'sp_Conv_NumeroLetra', 'P'),
    (N'dbo', N'sp_ServClientes_edit', 'P'),
    (N'dbo', N'sp_ct_Consulta_minutos', 'P'),
    (N'dbo', N'spList_FacturasPendientes', 'P'),
    (N'dbo', N'sp_ServClientes_est', 'P'),
    (N'dbo', N'sp_ct_Controles_edit', 'P'),
    (N'dbo', N'sp_ServClientes_FactPend_list', 'P'),
    (N'dbo', N'sp_FacturasDetalle_exist', 'P'),
    (N'dbo', N'sp_ct_Controles_est', 'P'),
    (N'dbo', N'sp_ServClientes_FactPendFecha_list', 'P'),
    (N'dbo', N'sp_ct_Controles_list', 'P'),
    (N'dbo', N'sp_ServClientes_FactPendVehiculo_list', 'P'),
    (N'dbo', N'sp_ct_Controles_list_edit', 'P'),
    (N'dbo', N'sp_ServClientes_insert', 'P'),
    (N'dbo', N'sp_ct_Controles_Mant', 'P'),
    (N'dbo', N'sp_ServClientes_list', 'P'),
    (N'dbo', N'sp_ct_Del_Detalles', 'P'),
    (N'dbo', N'sp_ServClientes_mant', 'P'),
    (N'dbo', N'sp_ct_enviosFac_Est', 'P'),
    (N'dbo', N'sp_ServClientes_update', 'P'),
    (N'dbo', N'sp_ct_enviosFac_List_Edit', 'P'),
    (N'dbo', N'spUC_Agencias', 'P'),
    (N'dbo', N'sp_ct_enviosFac_Mant', 'P'),
    (N'dbo', N'sp_ct_EnviosRec_Est', 'P'),
    (N'dbo', N'tmpcontroles', 'U'),
    (N'dbo', N'ServRecibosDetalle', 'U'),
    (N'dbo', N'pre_MCodigos', 'U'),
    (N'dbo', N'tmpCombustibles_Dia', 'U'),
    (N'dbo', N'HChoferes', 'U'),
    (N'dbo', N'pre_Codigos', 'U'),
    (N'dbo', N'pre_PagosDetalle', 'U'),
    (N'dbo', N'pre_PrestamosCuotas', 'U'),
    (N'dbo', N'tmpPartes_Dia', 'U'),
    (N'dbo', N'Partes_bck2', 'U'),
    (N'dbo', N'GkCtrl_Backup_Restore', 'U');

DECLARE @Esq SYSNAME, @Nom SYSNAME, @Tipo VARCHAR(2), @Nuevo SYSNAME, @Completo NVARCHAR(400),
        @Hechos INT = 0, @Omitidos INT = 0, @Errores INT = 0;

DECLARE cur CURSOR LOCAL FAST_FORWARD FOR SELECT Esquema, Nombre, Tipo FROM @Objetos ORDER BY Tipo, Nombre;
OPEN cur;
FETCH NEXT FROM cur INTO @Esq, @Nom, @Tipo;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @Completo = QUOTENAME(@Esq) + N'.' + QUOTENAME(@Nom);
    SET @Nuevo = N'zz_' + @Nom;
    IF OBJECT_ID(@Completo) IS NULL
    BEGIN
        PRINT 'OMITIDO (no existe o ya renombrado): ' + @Completo;
        SET @Omitidos += 1;
    END
    ELSE IF OBJECT_ID(QUOTENAME(@Esq) + N'.' + QUOTENAME(@Nuevo)) IS NOT NULL
    BEGIN
        PRINT 'OMITIDO (el destino ya existe): ' + @Completo;
        SET @Omitidos += 1;
    END
    ELSE IF LEN(@Nuevo) > 128
    BEGIN
        PRINT 'OMITIDO (nombre demasiado largo): ' + @Completo;
        SET @Omitidos += 1;
    END
    ELSE
    BEGIN
        PRINT CASE WHEN @Ejecutar = 1 THEN 'RENOMBRA ' ELSE 'SIMULA   ' END + @Tipo + ' ' + @Completo + ' -> ' + @Nuevo;
        IF @Ejecutar = 1
        BEGIN TRY
            EXEC sp_rename @objname = @Completo, @newname = @Nuevo, @objtype = 'OBJECT';
            SET @Hechos += 1;
        END TRY
        BEGIN CATCH
            PRINT '   ERROR: ' + ERROR_MESSAGE();
            SET @Errores += 1;
        END CATCH
        ELSE SET @Hechos += 1;
    END
    FETCH NEXT FROM cur INTO @Esq, @Nom, @Tipo;
END
CLOSE cur; DEALLOCATE cur;

PRINT '';
PRINT CASE WHEN @Ejecutar = 1 THEN 'Renombrados: ' ELSE 'Se renombrarian: ' END + CAST(@Hechos AS VARCHAR(10))
    + ' | Omitidos: ' + CAST(@Omitidos AS VARCHAR(10)) + ' | Errores: ' + CAST(@Errores AS VARCHAR(10));
GO
