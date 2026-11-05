# Depuracion de dbAsodumiha3 y wfFacturacion (previo a pasar a la nube)

Generado el 2026-10-04 cruzando la base de datos real con el codigo de **wfFacturacion** y **WebServicios.Blazor**.

## Metodo

1. Se inventariaron los objetos de la BD (tablas, vistas, funciones, procedimientos, triggers) con su definicion, FK, dependencias de SQL Server y jobs de SQL Agent (no hay jobs que llamen objetos de la app).
2. Se indexaron todos los identificadores de los archivos de codigo (.vb, .aspx, .ascx, .master, .asax, .cs, .razor, .config, .rdlc, .xsd) de ambos proyectos. Un objeto cuenta como "usado" si su nombre aparece en codigo **vivo**.
3. Cierre transitivo dentro de la BD: lo que llaman los procedimientos/vistas/funciones usados tambien se considera usado; las tablas con FK hacia una tabla usada (padres) y los triggers de tablas usadas tambien se conservan.
4. Archivos: un .rdlc/.ascx cuenta como usado si lo nombra un archivo vivo; un DataSet (.xsd) si lo usa un rdlc vivo o codigo vivo. Referencias desde reportes/controles muertos **no** cuentan.
5. Se verifico que no hay construccion dinamica de nombres de reportes ni de procedimientos (todo se invoca por nombre literal).

## Resumen

| Tipo | Total | Sin uso |
|---|---|---|
| Tabla | 102 | 11 |
| Vista | 37 | 30 |
| Procedimiento | 527 | 189 |
| Funcion escalar | 7 | 6 |
| Funcion tabla | 1 | 1 |
| Reporte (.rdlc) | 110 | 72 |
| User Control (.ascx) | 33 | 10 |
| DataSet (.xsd) | 37 | 2 |

## Tablas sin uso

| Tabla | Filas | Observacion |
|---|---|---|
| tmpcontroles | 25 | temporal con datos |
| ServRecibosDetalle | 0 | Servicios; no la usa el Blazor actual |
| pre_MCodigos | 0 | modulo Prestamos (ya no existe en las paginas) |
| tmpCombustibles_Dia | 11 | temporal con datos |
| HChoferes | 0 | historico vacio |
| pre_Codigos | 0 | modulo Prestamos (ya no existe en las paginas) |
| pre_PagosDetalle | 0 | modulo Prestamos (ya no existe en las paginas) |
| pre_PrestamosCuotas | 0 | modulo Prestamos (ya no existe en las paginas) |
| tmpPartes_Dia | 12 | temporal con datos |
| Partes_bck2 | 0 | respaldo |
| GkCtrl_Backup_Restore | 0 | utilitario |

## Vistas sin uso (30)

`vw_UsuariosRoles`, `vi_CT_EstadosF`, `vi_Fichas`, `vi_Tablas`, `viBancos`, `viC_Origenes`, `viC_Tarifas`, `viCobrosRealizados`, `viCondiciones`, `viDescRodaje`, `viDiaMora`, `viE_Asignaciones`, `viE_TipInteres`, `viE_TipPrestamos`, `ViFactCombSocios`, `ViSociosFichas`, `viMedidaTanques`, `viPorcientoMora`, `viPre_ClientePre`, `viPre_ClientePrestamos`, `viPre_ClientesSinPrestamos`, `viPre_Prestamos`, `viPre_Recibos`, `viReporteDeuda`, `viRodajes`, `viTanques`, `viTipoAcuerdos`, `viTipoRecibos`, `viUnidadMedidas`, `viUnidadMedidaz`

Vistas en uso (se conservan): viC_TipCombustibles, viC_TipMedidas, viDetalleCobros, viE_EstadoFacturas, viE_Estados, viTipoFacturas, viTipoFichas.

## Funciones sin uso

`fn_recibos`, `fn_facturas`, `fn_CalcMora`, `fn_diagramobjects` (de sistema, diagramas), `fn_Limp_Mask`, `fn_Mask`, `fnTbl_DeudasFacturas`

## Procedimientos sin uso (189)

**Controles (ct)** (41): `spCT_FacturasSinCobrar_Detalles`, `spCT_FacturasSinCobrar_Resumen`, `sp_ct_Consulta_minutos`, `sp_ct_Controles_Mant`, `sp_ct_Controles_edit`, `sp_ct_Controles_est`, `sp_ct_Controles_list`, `sp_ct_Controles_list_edit`, `sp_ct_Del_Detalles`, `sp_ct_EnviosRec_Est`, `sp_ct_EnviosRec_List_Edit`, `sp_ct_EnviosRec_Mant`, `sp_ct_FacturasSinCobrarDetalle`, `sp_ct_FacturasSinCobrarResumen`, `sp_ct_Facturas_Delete`, `sp_ct_Facturas_Est`, `sp_ct_Facturas_List_Edit`, `sp_ct_Facturas_List_Pend`, `sp_ct_Facturas_Mant`, `sp_ct_Facturas_list_SinCobrar`, `sp_ct_Facturas_list_SinCobrarChofer`, `sp_ct_Facturas_list_SinCobrarFicha`, `sp_ct_Fichas`, `sp_ct_Paradas_Edit`, `sp_ct_Paradas_List`, `sp_ct_Paradas_List_Edit`, `sp_ct_Paradas_Mant`, `sp_ct_Paradas_est`, `sp_ct_Recibos`, `sp_ct_RecibosDetalle_Datos`, `sp_ct_RecibosDetalle_Mant`, `sp_ct_RecibosDetalle_est`, `sp_ct_Recibos_Est`, `sp_ct_Recibos_List_Edit`, `sp_ct_Recibos_Mant`, `sp_ct_enviosFac_Est`, `sp_ct_enviosFac_List_Edit`, `sp_ct_enviosFac_Mant`, `sp_ct_rpt_FacturasDia`, `sp_ctrpt_CobrosDias`, `sp_ctrpt_Multas`

**Envios (env)** (2): `sp_env_Facturas_Pendientes`, `sp_env_Recibos_List`

**Facturacion/Fichas/Otros (sp)** (45): `spAct_Detalles`, `spAnular_Recibos`, `spCalc_TotalDeuda`, `spConv_NumeroLetra`, `spDel_Detalles`, `spDel_Factura`, `spList_FacturasPendientes`, `spMant_AnularRecibos`, `spSelect_AcuerdosDetalle`, `spSelect_AcuerdosPendientes`, `spSelect_FacturasDetalle`, `spSelect_FichaLavado`, `spUC_Agencias`, `sp_ActualizarChoferes`, `sp_ActualizarChoferesFacturas`, `sp_ActualizarChoferesNew`, `sp_ActualizarConsultas`, `sp_ActualizarCuentas`, `sp_ActualizarFacturaccion`, `sp_ActualizarPrestamos`, `sp_Anos`, `sp_Aplicaciones_delete`, `sp_Aplicaciones_insert`, `sp_Aplicaciones_update`, `sp_BuscarCampos`, `sp_Conv_NumeroLetra`, `sp_Estados_mant`, `sp_FacturasDetalle_exist`, `sp_Fichas_Rodaje`, `sp_Fichas_SinRodaje`, `sp_Fichas_todas`, `sp_List_FacturasPendientes`, `sp_MEstados_mant`, `sp_Medidas_List_Fecha`, `sp_RecibosDetalle`, `sp_Suplidores_delete`, `sp_Suplidores_insert`, `sp_Suplidores_update`, `sp_Upd_FacturasDeudas`, `sp_UsuariosIdentity_Edit`, `sp_UsuariosIdentity_List`, `sp_UsuariosIdentity_LockToggle`, `sp_Usuarios_insert`, `sp_Usuarios_update`, `sp_upgraddiagrams`

**Ingresos/Gastos (ig)** (17): `spIgBancos_Combo`, `spIgIngresos`, `spIgRpt_CierrePendiente`, `sp_Ig_Cuentas_List_Edit`, `sp_ig_Operaciones_est`, `sp_ig_rpt_Mes_Comb`, `sp_ig_rpt_Mes_Rodaje`, `sp_igop_rpt_Combustible_Cobro_Mes`, `sp_igop_rpt_Combustible_Cobro_Periodo`, `sp_igop_rpt_Combustible_Facturado_Mes`, `sp_igop_rpt_Combustible_Facturado_Periodo`, `sp_igop_rpt_Combustible_Galones_Mes`, `sp_igop_rpt_Combustible_Galones_Periodo`, `sp_igop_rpt_Combustible_Gls_Mes_New`, `sp_igop_rpt_Combustible_Gls_Periodo`, `sp_igop_rpt_Combustible_imp_Cuadro`, `sp_igop_rpt_Rodaje_imp_Cuadro`

**Prestamos (pre)** (22): `sp_pre_Clientes_Mant`, `sp_pre_Clientes_Update`, `sp_pre_Clientes_del`, `sp_pre_Clientes_est`, `sp_pre_Clientes_ins`, `sp_pre_Clientes_list_edit`, `sp_pre_Clientes_upd`, `sp_pre_PagosDetalle_est`, `sp_pre_Pagos_Mant`, `sp_pre_Pagos_est`, `sp_pre_Pagos_list_edit`, `sp_pre_PrestamosCuotas_del`, `sp_pre_PrestamosCuotas_est`, `sp_pre_Prestamos_Cheque`, `sp_pre_Prestamos_Update`, `sp_pre_Prestamos_est`, `sp_pre_Rpt_Cuotas`, `sp_pre_Rpt_FacturasDeudas`, `sp_pre_Rpt_ResumenDeudaPendiente`, `sp_pre_Update_Clientes`, `sp_pre_Update_Prestamos`, `sp_pre_rpt_FacturasDeudasPrestamo`

**Reportes (rpt)** (7): `spRpt_CuadreCobro_bck`, `spRpt_CuadreControlesTotal`, `spRpt_Cuadrecontroles`, `spRpt_DeudaPendiente`, `spRpt_ResumenCombustibles`, `spRpt_ResumenPartes`, `sp_rpt_FacturasDeudasFichas`

**Servicios (Serv)** (55): `sp_ServClientes_FactPendFecha_list`, `sp_ServClientes_FactPendVehiculo_list`, `sp_ServClientes_FactPend_list`, `sp_ServClientes_delete`, `sp_ServClientes_edit`, `sp_ServClientes_est`, `sp_ServClientes_insert`, `sp_ServClientes_list`, `sp_ServClientes_mant`, `sp_ServClientes_update`, `sp_ServFacturasCliente_edit`, `sp_ServFacturasDetalle_delete`, `sp_ServFacturasDetalle_edit`, `sp_ServFacturasDetalle_est`, `sp_ServFacturasDetalle_list`, `sp_ServFacturasDetalle_mant`, `sp_ServFacturasDetalle_update`, `sp_ServFacturas_ClientesPend_list`, `sp_ServFacturas_delete`, `sp_ServFacturas_edit`, `sp_ServFacturas_est`, `sp_ServFacturas_insert`, `sp_ServFacturas_list`, `sp_ServFacturas_update`, `sp_ServRecibosDetalle_edit`, `sp_ServRecibosDetalle_est`, `sp_ServRecibosDetalle_insert`, `sp_ServRecibosDetalle_insert2`, `sp_ServRecibosDetalle_list`, `sp_ServRecibosDetalle_mant`, `sp_ServRecibosDetalle_rpt`, `sp_ServRecibosDetalle_update`, `sp_ServRecibos_edit`, `sp_ServRecibos_est`, `sp_ServRecibos_exist`, `sp_ServRecibos_insert`, `sp_ServRecibos_list`, `sp_ServRecibos_mant`, `sp_ServRecibos_update`, `sp_ServServicios_delete`, `sp_ServServicios_edit`, `sp_ServServicios_est`, `sp_ServServicios_insert`, `sp_ServServicios_mant`, `sp_ServServicios_update`, `sp_ServVehiculosClientes_list`, `sp_ServVehiculos_Placa`, `sp_ServVehiculos_PlacaEdit`, `sp_ServVehiculos_delete`, `sp_ServVehiculos_est`, `sp_ServVehiculos_insert`, `sp_ServVehiculos_list`, `sp_ServVehiculos_mant`, `sp_ServVehiculos_placaInsert`, `sp_ServVehiculos_update`

## Archivos sin uso en wfFacturacion

### User Controls (10)

- UserControl/FC/uc_Bancos.ascx
- UserControl/FC/uc_Companias.ascx
- UserControl/FC/uc_FichasDeuda.ascx
- UserControl/FC/uc_Productos.ascx
- UserControl/IG/uc_Anos.ascx
- UserControl/IG/uc_Conceptos.ascx
- UserControl/IG/uc_Cuentas.ascx
- UserControl/IG/uc_CuentasBCK.ascx
- UserControl/IG/uc_Origen.ascx
- UserControl/IG/uc_TipDoc.ascx

### DataSets (.xsd, con su .xsc/.xss/.Designer.vb) (2)

- App_Code/dsRpt_ResumenCombustibles.xsd
- App_Code/dsRpt_ResumenPartes.xsd

### Reportes .rdlc (72)

- Reports_rdlc/FC/CuadroRodajesMes.rdlc
- Reports_rdlc/FC/CueadreCombustibles.rdlc
- Reports_rdlc/FC/EstadoCuentaFicha - Backup - Backup.rdlc
- Reports_rdlc/FC/FacturasPV.rdlc
- Reports_rdlc/FC/FacturasPV3.rdlc
- Reports_rdlc/FC/fc_RecibosPV.rdlc
- Reports_rdlc/FC/fc_RecibosPV3.rdlc
- Reports_rdlc/FC/RecibosPV - Backup.rdlc
- Reports_rdlc/FC/RecibosPV.rdlc
- Reports_rdlc/FC/RecibosPV3.rdlc
- Reports_rdlc/FC/ResumenDeudaPendiente.rdlc
- Reports_rdlc/IG/igop_Combustible_Cob_Mes.rdlc
- Reports_rdlc/IG/igop_Combustible_Cob_Periodo.rdlc
- Reports_rdlc/IG/igop_Combustible_Fac_Periodo.rdlc
- Reports_rdlc/IG/igop_Combustible_Gls_Mes.rdlc
- Reports_rdlc/IG/igop_Combustible_Gls_Periodo.rdlc
- Reports_rdlc/IG/igop_Comb_Periodo.rdlc
- Reports_rdlc/IG/igop_Importe_Mes.rdlc
- Reports_rdlc/IG/igop_Importe_Periodo.rdlc
- Reports_rdlc/IG/ig_CierreCombustibleDiario.rdlc
- Reports_rdlc/MV/mv_Recibos.rdlc
- Reports_rdlc/MV/mv_rpt_PagosDia.rdlc
- Reports_rdlc/PP/rptCobro_Dia.rdlc
- Reports_rdlc/PP/rptConsPrestamos.rdlc
- Reports_rdlc/PP/rptConsPrestamos3.rdlc
- Reports_rdlc/PP/rptPagoCuotas.rdlc
- Reports_rdlc/PP/rptPagoCuotas3.rdlc
- Reports_rdlc/PP/rptPagosPrestamosMes.rdlc
- Reports_rdlc/PP/rptPrestamos.rdlc
- Reports_rdlc/PP/rptPrestamos3.rdlc
- Reports_rdlc/PP/rptPrestamosConsumo.rdlc
- Reports_rdlc/PP/rptPrestamosEstadoCuenta.rdlc
- Reports_rdlc/PP/rptPrestamosPendientes.rdlc
- Reports_rdlc/PP/rptPrestamosVencidos.rdlc
- Reports_rdlc/PP/rptResumenDeudaPendiente.rdlc
- Reports_rdlc/PP/rptVolantePago.rdlc
- Reports_rdlc/PP/rptVolantePago3.rdlc
- Reports_rdlc/PP/rpt_pre_Cobros.rdlc
- Reports_rdlc/RP/FacturasPV3.rdlc
- Reports_rdlc/RP/RecibosPV - Backup - Backup.rdlc
- Reports_rdlc/RP/RecibosPV - Backup.rdlc
- Reports_rdlc/RP/RecibosPV3.rdlc
- Reports_rdlc/RP/ServFacturasPV.rdlc
- Reports_rdlc/RP/ServFacturasPVbck.rdlc
- Reports_rdlc/RP/ServRecibosPV.rdlc
- Reports_rdlc/RP/ServRecibosPV2.rdlc
- Reports_rdlc/RP/ServRecibosPV_Claude.rdlc
- Reports_rdlc/zzzrdlc/AcuerdosPV.rdlc
- Reports_rdlc/zzzrdlc/AnularDeuda.rdlc
- Reports_rdlc/zzzrdlc/BeneficiosFact.rdlc
- Reports_rdlc/zzzrdlc/DDD.rdlc
- Reports_rdlc/zzzrdlc/Facturas.rdlc
- Reports_rdlc/zzzrdlc/FacturasDeuda.rdlc
- Reports_rdlc/zzzrdlc/fc_CobrosDia.rdlc
- Reports_rdlc/zzzrdlc/fc_FacturasPV.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/AcuerdosPV.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/AnularDeuda.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/BeneficiosFact.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/CT/ct_CobrosDias.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/CT/ct_CobrosDiass.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/CT/ct_Cons_Minutos.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/CT/ct_FacturasDias.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/CT/ct_FacturasFechas.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/CT/ct_PagosDias.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/CT/ct_Recibos.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/DDD.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/Facturas.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/FacturasDeuda.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/fc_CobrosDia.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/fc_FacturasPV.rdlc
- Reports_rdlc/zzzrdlc/NewFolder1/Recibos.rdlc
- Reports_rdlc/zzzrdlc/Recibos.rdlc

Observacion: las carpetas `Reports_rdlc/PP`, `MV`, `RP` y `zzzrdlc` corresponden a modulos que ya no tienen paginas en `Pages` (solo existen ADM, CM, CN, CR, EN, FC, IG). Las carpetas `App_Code/vvv` y los .rdlc con "Backup" son copias.

## Precauciones antes de borrar

- "Sin uso" significa que ningun codigo de las dos aplicaciones lo nombra. No se pueden ver: reportes/macros de Excel, otras aplicaciones, consultas manuales ni procesos externos. Los jobs de SQL Agent si se revisaron.
- Las tablas con filas (tmp*) conviene exportarlas antes de eliminarlas.
- Orden sugerido: (1) respaldo completo; (2) renombrar los objetos sin uso con prefijo `zz_` o moverlos a un esquema `depurar` y probar la app una semana; (3) eliminarlos. En la nube: migrar solo los objetos usados.
- Al borrar archivos hay que quitar sus entradas de `wfFacturacion.vbproj` (Content/Compile) y recompilar.
- Este listado reemplaza a `Scripts/ProcsNoUsados_wfFacturacion.txt` (de agosto, solo miraba wfFacturacion).
