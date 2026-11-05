# Evaluacion de stored procedures - AsodumihaPro

Generado el 2026-11-02. Total de procedures propios: 440.

## Resumen

- Usados directamente por el codigo (.vb/.aspx/.ascx/.master/.xsd/.rdlc/.config): 332
- Usados solo de forma indirecta (los llama otro procedure que si se usa): 11
- **Sin uso detectado: 97**

## Metodo y limites

- Se busco el nombre exacto de cada procedure en 751 archivos del proyecto (excluyendo obj, bin, _Depurados, packages y Scripts) y en las dependencias entre procedures (sys.sql_expression_dependencies), propagando el uso a los procedures llamados.
- No hay jobs de SQL Agent propios (solo el job de sistema syspolicy_purge_history).
- El DMV sys.dm_exec_procedure_stats no sirve de evidencia: solo guarda ejecuciones desde el ultimo reinicio del servicio (2026-10-29) y solo 0 procedures tienen ejecuciones registradas.
- No detecta: SQL dinamico con el nombre armado por partes, otras aplicaciones/bases que llamen a estos procedures, ni Excel/herramientas externas. **Sin uso detectado no significa seguro de borrar**: respaldar y renombrar primero (ver Scripts/Depuracion_Renombrar.sql).

## Sin uso detectado, por grupo

### Envios/Controles (3)

- sp_ct_EnviosRec_Est (modificado 2026-10-04)
- sp_env_Facturas_Pendientes (modificado 2026-10-04)
- sp_env_Recibos_List (modificado 2026-10-04)

### Ingresos/Gastos (Ig*) (2)

- spIgBancos_Combo (modificado 2026-10-04)
- spIgIngresos (modificado 2026-10-04)

### Modulo lavado/servicios (sp_Serv*) (56)

- sp_ServClientes_delete (modificado 2026-10-24)
- sp_ServClientes_FactPend_list (modificado 2026-11-01)
- sp_ServClientes_FactPendFecha_list (modificado 2026-11-01)
- sp_ServClientes_FactPendVehiculo_list (modificado 2026-11-01)
- sp_ServClientes_insert (modificado 2026-10-24)
- sp_ServClientes_update (modificado 2026-10-24)
- sp_ServComprobanteSecuencias_mant (modificado 2026-10-24)
- sp_ServComprobanteTipos_mant (modificado 2026-10-24)
- sp_ServFacturas_ClientesPend_list (modificado 2026-11-01)
- sp_ServFacturas_delete (modificado 2026-11-01)
- sp_ServFacturas_edit (modificado 2026-10-24)
- sp_ServFacturas_insert (modificado 2026-11-01)
- sp_ServFacturas_list (modificado 2026-10-24)
- sp_ServFacturas_mant (modificado 2026-11-01)
- sp_ServFacturas_POS_FinalizarVenta (modificado 2026-11-01)
- sp_ServFacturas_update (modificado 2026-11-01)
- sp_ServFacturasCliente_edit (modificado 2026-10-24)
- sp_ServFacturasConsolidacion_ClientesPendientes (modificado 2026-10-24)
- sp_ServFacturasConsolidacion_ConducesPendientes (modificado 2026-10-24)
- sp_ServFacturasConsolidacion_Generar (modificado 2026-11-01)
- sp_ServFacturasDetalle_delete (modificado 2026-10-24)
- sp_ServFacturasDetalle_edit (modificado 2026-10-24)
- sp_ServFacturasDetalle_est (modificado 2026-10-24)
- sp_ServFacturasDetalle_insert (modificado 2026-11-01)
- sp_ServFacturasDetalle_list (modificado 2026-10-24)
- sp_ServFacturasDetalle_mant (modificado 2026-10-24)
- sp_ServFacturasDetalle_update (modificado 2026-10-24)
- sp_ServRecibos_edit (modificado 2026-10-24)
- sp_ServRecibos_est (modificado 2026-11-01)
- sp_ServRecibos_exist (modificado 2026-10-24)
- sp_ServRecibos_insert (modificado 2026-10-24)
- sp_ServRecibos_list (modificado 2026-10-24)
- sp_ServRecibos_mant (modificado 2026-10-24)
- sp_ServRecibos_update (modificado 2026-10-24)
- sp_ServRecibosDetalle_edit (modificado 2026-10-24)
- sp_ServRecibosDetalle_est (modificado 2026-11-01)
- sp_ServRecibosDetalle_insert (modificado 2026-11-01)
- sp_ServRecibosDetalle_insert2 (modificado 2026-11-01)
- sp_ServRecibosDetalle_list (modificado 2026-10-24)
- sp_ServRecibosDetalle_mant (modificado 2026-11-01)
- sp_ServRecibosDetalle_rpt (modificado 2026-10-24)
- sp_ServRecibosDetalle_update (modificado 2026-11-01)
- sp_ServServicios_delete (modificado 2026-10-24)
- sp_ServServicios_edit (modificado 2026-10-24)
- sp_ServServicios_insert (modificado 2026-10-24)
- sp_ServServicios_list (modificado 2026-10-24)
- sp_ServServicios_mant (modificado 2026-10-24)
- sp_ServServicios_update (modificado 2026-10-24)
- sp_ServVehiculos_delete (modificado 2026-10-24)
- sp_ServVehiculos_insert (modificado 2026-10-24)
- sp_ServVehiculos_list (modificado 2026-10-24)
- sp_ServVehiculos_mant (modificado 2026-10-24)
- sp_ServVehiculos_Placa (modificado 2026-11-01)
- sp_ServVehiculos_PlacaEdit (modificado 2026-10-24)
- sp_ServVehiculos_placaInsert (modificado 2026-10-24)
- sp_ServVehiculos_update (modificado 2026-10-24)

### Otros (15)

- sp_Anos (modificado 2026-10-04)
- sp_Aplicaciones_delete (modificado 2026-10-04)
- sp_Aplicaciones_insert (modificado 2026-10-04)
- sp_Aplicaciones_update (modificado 2026-10-04)
- sp_BombaUltimaLectura (modificado 2026-10-04)
- sp_Conv_NumeroLetra (modificado 2026-10-04)
- sp_FacturasDetalle_exist (modificado 2026-10-04)
- sp_UsuariosIdentity_Edit (modificado 2026-10-04)
- sp_UsuariosIdentity_List (modificado 2026-10-04)
- sp_UsuariosIdentity_LockToggle (modificado 2026-10-04)
- spSelect_AcuerdosDetalle (modificado 2026-10-04)
- spSelect_AcuerdosPendientes (modificado 2026-10-04)
- spSelect_FichaLavado (modificado 2026-10-04)
- spUC_Agencias (modificado 2026-10-04)
- spUC_Socios (modificado 2026-10-17)

### Reportes (Rpt) (6)

- sp_Rpt_CuadreCombustibles (modificado 2026-10-04)
- sp_rpt_FacturasDeudasFichas (modificado 2026-10-04)
- spRpt_Cuadrecontroles (modificado 2026-10-04)
- spRpt_DeudaPendiente (modificado 2026-10-04)
- spRpt_ResumenCombustibles (modificado 2026-10-04)
- spRpt_ResumenPartes (modificado 2026-10-04)

### Sistema: diagramas de SSMS (7)

- sp_alterdiagram (modificado 2026-10-04)
- sp_creatediagram (modificado 2026-10-04)
- sp_dropdiagram (modificado 2026-10-04)
- sp_helpdiagramdefinition (modificado 2026-10-04)
- sp_helpdiagrams (modificado 2026-10-04)
- sp_renamediagram (modificado 2026-10-04)
- sp_upgraddiagrams (modificado 2026-10-04)

### Utilitarios de datos / desarrollo (8)

- _Crear_SP (modificado 2026-11-02)
- sp_ActualizarChoferes (modificado 2026-10-31)
- sp_ActualizarChoferesFacturas (modificado 2026-10-31)
- sp_ActualizarChoferesNew (modificado 2026-10-31)
- sp_ActualizarConceptos (modificado 2026-10-31)
- sp_ActualizarConsultas (modificado 2026-10-31)
- sp_ActualizarCuentas (modificado 2026-10-31)
- sp_ActualizarFactura_recibos (modificado 2026-11-02)

## Solo uso indirecto (no borrar: los llaman otros procedures)

- sp_Mensajes_registrar
- sp_ServComprobanteConsumir
- sp_ServFacturas_RecalcularCobrado
- spIgCajas_RecalcBalance
- spIgComprobantes_Anular
- spIgComprobantes_CrearSimple
- spIgCuentas_RecalcBalance
- spIgMovimientos_Registrar
- spIgMovimientos_Revertir
- spIgMovimientosCaja_Registrar
- spIgMovimientosCaja_Revertir

