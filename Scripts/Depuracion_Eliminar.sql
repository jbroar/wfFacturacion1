/*
 Depuracion: ELIMINACION DEFINITIVA de los objetos sin uso (los renombrados con prefijo zz_)
 Base de datos: dbAsodumiha3
 Origen: Scripts/Depuracion_BD_y_Archivos.md

 ESTE SCRIPT NO SE PUEDE DESHACER (salvo restaurando el respaldo).

 Prerrequisitos:
   1) Depuracion_Renombrar.sql ejecutado y la aplicacion probada sin errores durante el periodo acordado.
   2) Respaldo completo reciente de la base (confirmelo con @ConfirmoRespaldo = 1).
   3) Si hay tablas zz_ con filas (tmpcontroles, tmpCombustibles_Dia, tmpPartes_Dia), exportelas antes y
      habilite @PermitirTablasConDatos = 1.

 Seguridad:
   - Solo elimina objetos que existan con el prefijo zz_ y cuyo nombre original NO exista (nunca toca objetos activos).
   - Omite cualquier objeto zz_ que sea referenciado por un objeto que no sea zz_.
   - Con @Ejecutar = 0 solo muestra lo que haria. Orden: procedimientos, funciones, vistas, claves foraneas y tablas.
   - Es idempotente: lo ya eliminado se omite.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

DECLARE @Ejecutar BIT = 0;                  -- 0 = simulacion, 1 = ejecutar
DECLARE @ConfirmoRespaldo BIT = 0;          -- 1 = confirmo que existe un respaldo completo reciente
DECLARE @PermitirTablasConDatos BIT = 0;    -- 1 = permitir eliminar tablas zz_ que aun tienen filas

IF @Ejecutar = 1 AND @ConfirmoRespaldo = 0
BEGIN
    RAISERROR('Para ejecutar debe confirmar el respaldo (@ConfirmoRespaldo = 1).', 16, 1);
    RETURN;
END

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

-- Objetos candidatos: existen como zz_ y no existe el nombre original
DECLARE @Cand TABLE (Id INT PRIMARY KEY, Esquema SYSNAME, Nombre SYSNAME, Tipo VARCHAR(2), Orden INT, Completo NVARCHAR(400), Filas BIGINT);
INSERT INTO @Cand (Id, Esquema, Nombre, Tipo, Orden, Completo, Filas)
SELECT OBJECT_ID(QUOTENAME(o.Esquema) + N'.' + QUOTENAME(N'zz_' + o.Nombre)), o.Esquema, N'zz_' + o.Nombre, o.Tipo,
       CASE o.Tipo WHEN 'P' THEN 1 WHEN 'FN' THEN 2 WHEN 'IF' THEN 2 WHEN 'V' THEN 3 ELSE 4 END,
       QUOTENAME(o.Esquema) + N'.' + QUOTENAME(N'zz_' + o.Nombre),
       CASE WHEN o.Tipo = 'U' THEN (SELECT SUM(p.rows) FROM sys.partitions p WHERE p.object_id = OBJECT_ID(QUOTENAME(o.Esquema) + N'.' + QUOTENAME(N'zz_' + o.Nombre)) AND p.index_id IN (0,1)) END
FROM @Objetos o
WHERE OBJECT_ID(QUOTENAME(o.Esquema) + N'.' + QUOTENAME(N'zz_' + o.Nombre)) IS NOT NULL
  AND OBJECT_ID(QUOTENAME(o.Esquema) + N'.' + QUOTENAME(o.Nombre)) IS NULL;

-- Se descartan los referenciados por objetos activos (que no sean candidatos)
DELETE c FROM @Cand c
WHERE EXISTS (SELECT 1 FROM sys.sql_expression_dependencies d
              WHERE d.referenced_id = c.Id
                AND d.referencing_id NOT IN (SELECT Id FROM @Cand)
                AND OBJECT_NAME(d.referencing_id) NOT LIKE N'zz[_]%');
-- Tablas con claves foraneas desde tablas que no son candidatas tampoco se eliminan
DELETE c FROM @Cand c
WHERE c.Tipo = 'U'
  AND EXISTS (SELECT 1 FROM sys.foreign_keys f WHERE f.referenced_object_id = c.Id AND f.parent_object_id NOT IN (SELECT Id FROM @Cand));
-- Tablas con datos
IF @PermitirTablasConDatos = 0
BEGIN
    SELECT 'TABLA CON DATOS (se omite)' AS Aviso, Completo, Filas FROM @Cand WHERE Tipo = 'U' AND Filas > 0;
    DELETE FROM @Cand WHERE Tipo = 'U' AND Filas > 0;
END

SELECT Tipo, Completo, Filas FROM @Cand ORDER BY Orden, Nombre;

DECLARE @Sql NVARCHAR(MAX), @Hechos INT = 0, @Errores INT = 0, @Completo NVARCHAR(400), @Tipo VARCHAR(2), @Id INT;

-- 1) Claves foraneas entre tablas candidatas
DECLARE curFk CURSOR LOCAL FAST_FORWARD FOR
    SELECT N'ALTER TABLE ' + QUOTENAME(SCHEMA_NAME(t.schema_id)) + N'.' + QUOTENAME(t.name) + N' DROP CONSTRAINT ' + QUOTENAME(f.name)
    FROM sys.foreign_keys f JOIN sys.tables t ON t.object_id = f.parent_object_id
    WHERE f.parent_object_id IN (SELECT Id FROM @Cand WHERE Tipo = 'U') OR f.referenced_object_id IN (SELECT Id FROM @Cand WHERE Tipo = 'U');
OPEN curFk; FETCH NEXT FROM curFk INTO @Sql;
WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT @Sql;
    IF @Ejecutar = 1
    BEGIN TRY EXEC (@Sql); END TRY BEGIN CATCH PRINT '   ERROR: ' + ERROR_MESSAGE(); SET @Errores += 1; END CATCH
    FETCH NEXT FROM curFk INTO @Sql;
END
CLOSE curFk; DEALLOCATE curFk;

-- 2) Procedimientos, funciones, vistas y tablas (en ese orden)
DECLARE cur CURSOR LOCAL FAST_FORWARD FOR SELECT Id, Tipo, Completo FROM @Cand ORDER BY Orden, Nombre;
OPEN cur; FETCH NEXT FROM cur INTO @Id, @Tipo, @Completo;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @Sql = CASE @Tipo WHEN 'P' THEN N'DROP PROCEDURE ' WHEN 'V' THEN N'DROP VIEW ' WHEN 'U' THEN N'DROP TABLE ' ELSE N'DROP FUNCTION ' END + @Completo;
    PRINT @Sql;
    IF @Ejecutar = 1
    BEGIN TRY EXEC (@Sql); SET @Hechos += 1; END TRY BEGIN CATCH PRINT '   ERROR: ' + ERROR_MESSAGE(); SET @Errores += 1; END CATCH
    ELSE SET @Hechos += 1;
    FETCH NEXT FROM cur INTO @Id, @Tipo, @Completo;
END
CLOSE cur; DEALLOCATE cur;

PRINT '';
PRINT CASE WHEN @Ejecutar = 1 THEN 'Eliminados: ' ELSE 'Se eliminarian: ' END + CAST(@Hechos AS VARCHAR(10)) + ' | Errores: ' + CAST(@Errores AS VARCHAR(10));
GO
