# Inventario de migración — wfFacturacion

Generado el 2026-10-11. Base de datos viva: `dbAsodumiha3` (533 procedimientos, 37 vistas, 8 funciones). Solo se cuentan archivos incluidos en `wfFacturacion.vbproj`.

## Criterio de "utilizado"

- **Página**: alcanzable desde las master pages / controles de usuario / páginas raíz siguiendo referencias `*.aspx` (menú, `Response.Redirect`, `href`). *Huérfana* = nadie la referencia.
- **RDLC**: su ruta aparece en código de una página alcanzable (`ReportPath`).
- **Dataset (.xsd)**: lo referencia un RDLC utilizado o código alcanzable.
- **Procedimiento**: su nombre aparece en código alcanzable, en un RDLC/XSD utilizado, o es llamado (transitivo) por otro procedimiento utilizado. Verificado contra la BD viva, no contra los `.sql` del repo.

## Resumen global

| Objeto | Total | Utilizados | Excluidos |
|---|---:|---:|---:|
| Páginas .aspx/.ashx (en proyecto) | 155 | 144 | 11 huérfanas |
| Controles .ascx | 23 | 23 | 0 |
| Reportes RDLC | 39 | 33 | 6 |
| Datasets .xsd | 35 | 18 | 17 |
| Procedimientos almacenados | 533 | 322 | 211 |

## Resumen por módulo (solo objetos utilizados)

| Módulo | Páginas | LOC code-behind | GridView | UpdatePanel | RDLC | Datasets | Procs |
|---|---:|---:|---:|---:|---:|---:|---:|
| ADM Administración | 2 | 531 | 0 | 0 | 0 | 0 | 8 |
| CM Compras | 13 | 3058 | 0 | 0 | 0 | 0 | 49 |
| CN Controles | 8 | 1084 | 0 | 0 | 5 | 5 | 6 |
| CR Rodajes | 8 | 1124 | 0 | 0 | 0 | 0 | 5 |
| EN Envíos | 5 | 1201 | 0 | 0 | 0 | 0 | 9 |
| FC Facturación | 33 | 7846 | 0 | 0 | 15 | 13 | 46 |
| IG Ingresos/Gastos | 50 | 4783 | 0 | 0 | 13 | 0 | 59 |
| Account  | 13 | 640 | 0 | 0 | 0 | 0 | 0 |
| Raiz  | 10 | 254 | 0 | 0 | 0 | 0 | 1 |
| Print  | 1 | 0 | 0 | 0 | 0 | 0 | 0 |
| Compartido  | 0 | 0 | 0 | 0 | 0 | 0 | 114 |

> Los procedimientos usados por varios módulos están en "Compartido".

## ADM — Administración

**Páginas utilizadas**

| Página | Acceso | LOC | Grid | Upd | ReportViewer |
|---|---|---:|---:|---:|---:|
| amd_Modulos.aspx | menu | 270 | 0 | 0 | 0 |
| amd_Usuarios.aspx | menu | 261 | 0 | 0 | 0 |

**Procedimientos utilizados** (8): sp_Aplicaciones_edit, sp_Aplicaciones_est, sp_Aplicaciones_list, sp_Aplicaciones_mant, sp_Usuarios_edit, sp_Usuarios_est, sp_Usuarios_list, sp_Usuarios_mant

## CM — Compras

**Páginas utilizadas**

| Página | Acceso | LOC | Grid | Upd | ReportViewer |
|---|---|---:|---:|---:|---:|
| cm_AjusteInventario.aspx | menu | 145 | 0 | 0 | 0 |
| cm_CatProductos.aspx | menu | 205 | 0 | 0 | 0 |
| cm_Kardex.aspx | menu | 109 | 0 | 0 | 0 |
| cm_MarcasProductos.aspx | menu | 205 | 0 | 0 | 0 |
| cm_OrdenesCompra.aspx | menu | 512 | 0 | 0 | 0 |
| cm_Productos.aspx | menu | 289 | 0 | 0 | 0 |
| cm_Recepciones.aspx | menu | 535 | 0 | 0 | 0 |
| cm_StockActual.aspx | menu | 104 | 0 | 0 | 0 |
| cm_Suplidores.aspx | menu | 219 | 0 | 0 | 0 |
| cm_VentaProductos.aspx | menu | 539 | 0 | 0 | 0 |
| cm_rpt_ComprasSuplidor.aspx | menu | 74 | 0 | 0 | 0 |
| cm_rpt_OrdenesCompra.aspx | menu | 74 | 0 | 0 | 0 |
| cm_rpt_StockMinimo.aspx | menu | 48 | 0 | 0 | 0 |

**Procedimientos utilizados** (49): sp_CatProductos_est, sp_CatProductos_exist, sp_CatProductos_insert, sp_CatProductos_update, sp_Kardex_list, sp_MarcasProductos_est, sp_MarcasProductos_exist, sp_MarcasProductos_insert, sp_MarcasProductos_update, sp_OrdenesCompraDet_delete, sp_OrdenesCompraDet_insert, sp_OrdenesCompraDet_list, sp_OrdenesCompra_anular, sp_OrdenesCompra_aprobar, sp_OrdenesCompra_edit, sp_OrdenesCompra_exist, sp_OrdenesCompra_insert, sp_OrdenesCompra_list, sp_OrdenesCompra_listAprobadas, sp_OrdenesCompra_update, sp_Productos_est, sp_Productos_exist, sp_Productos_insert, sp_Productos_select, sp_Productos_update, sp_RecepcionesDet_delete, sp_RecepcionesDet_insert, sp_RecepcionesDet_list, sp_Recepciones_anular, sp_Recepciones_confirmar, sp_Recepciones_edit, sp_Recepciones_exist, sp_Recepciones_insert, sp_Recepciones_list, sp_Recepciones_update, sp_StockActual_list, sp_VentasProductosDet_delete, sp_VentasProductosDet_insert, sp_VentasProductosDet_list, sp_VentasProductos_anular, sp_VentasProductos_confirmar, sp_VentasProductos_edit, sp_VentasProductos_exist, sp_VentasProductos_insert, sp_VentasProductos_list, sp_VentasProductos_update, sp_rpt_ComprasSuplidor, sp_rpt_OrdenesCompra, sp_rpt_StockMinimo

## CN — Controles

**Páginas utilizadas**

| Página | Acceso | LOC | Grid | Upd | ReportViewer |
|---|---|---:|---:|---:|---:|
| cn_CobroControles.aspx | menu | 291 | 0 | 0 | 4 |
| cn_Facturas_Controles.aspx | menu | 155 | 0 | 0 | 0 |
| cn_rptControlesDia.aspx | menu | 94 | 0 | 0 | 3 |
| cn_rpt_ControlesNoCobrado.aspx | menu | 96 | 0 | 0 | 3 |
| cn_rpt_ControlesUlt_3_NoCobrado.aspx | menu | 95 | 0 | 0 | 3 |
| cn_rpt_CuadreControles.aspx | menu | 137 | 0 | 0 | 3 |
| cn_rpt_CuadreControlesMes.aspx | menu | 106 | 0 | 0 | 3 |
| cn_rpt_ResumenControles.aspx | menu | 110 | 0 | 0 | 3 |

**RDLC utilizados**: CuadreRodajes.rdlc, CuadroRodajesMes.rdlc, ResumenCobro.rdlc, RodajesDelDia.rdlc, RodajesNoCobrado.rdlc

**Datasets utilizados**: dsRpt_CuadreCombustibles, dsRpt_CuadreRodaje, dsRpt_Rodajes, dsRpt_RodajesDia, dsRpt_RodajesNoCobrado

**Procedimientos utilizados** (6): spRpt_ControlesDia, spRpt_CuadreTiposFacturas, spRpt_CuadreTiposFacturasTotal, spSelect_FichaControles, sp_Facturas_Controles, sp_Rpt_CuadreCombustibles

**Páginas huérfanas (excluidas)**: cn_rpt_CobrosDia.aspx

## CR — Rodajes

**Páginas utilizadas**

| Página | Acceso | LOC | Grid | Upd | ReportViewer |
|---|---|---:|---:|---:|---:|
| cr_CobroRodajes.aspx | menu | 300 | 0 | 0 | 4 |
| cr_Facturas_Rodajes.aspx | menu | 190 | 0 | 0 | 0 |
| cr_rpt_CuadreRodajes.aspx | menu | 136 | 0 | 0 | 3 |
| cr_rpt_CuadreRodajesMes.aspx | menu | 105 | 0 | 0 | 3 |
| cr_rpt_ResumenRodajes.aspx | menu | 110 | 0 | 0 | 3 |
| cr_rpt_RodajesDia.aspx | menu | 93 | 0 | 0 | 3 |
| cr_rpt_RodajesNoCobrado.aspx | menu | 96 | 0 | 0 | 3 |
| cr_rpt_RodajesUlt_3_NoCobrado.aspx | menu | 94 | 0 | 0 | 3 |

**Procedimientos utilizados** (5): spSelect_FichaRodaje, sp_FacturasFichasRodaje_list, sp_Facturas_Rodaje, sp_Facturas_Rodaje_Delete, sp_Facturas_Rodaje_Pend

**Páginas huérfanas (excluidas)**: cr_rpt_CobrosDia.aspx

## EN — Envíos

**Páginas utilizadas**

| Página | Acceso | LOC | Grid | Upd | ReportViewer |
|---|---|---:|---:|---:|---:|
| en_EnviosFac.aspx | menu | 396 | 0 | 0 | 0 |
| en_EnviosRec.aspx | menu | 396 | 0 | 0 | 0 |
| en_Recepcion.aspx | menu | 114 | 0 | 0 | 0 |
| en_envios.aspx | menu | 210 | 0 | 0 | 0 |
| en_rpt_CuadreEnvios.aspx | menu | 85 | 0 | 0 | 0 |

**Procedimientos utilizados** (9): sp_envEnviosDetalle_Mant, sp_envEnvios_Facturas_Procesados, sp_envRecepcion_Recibir, sp_env_Facturas_Est, sp_env_Facturas_EstadoEnvio_Upd, sp_env_Facturas_List, sp_env_Facturas_Mant, sp_env_Recibos_Est, sp_env_Recibos_Mant

## FC — Facturación

**Páginas utilizadas**

| Página | Acceso | LOC | Grid | Upd | ReportViewer |
|---|---|---:|---:|---:|---:|
| fc_AbonoFactura.aspx | menu | 313 | 0 | 0 | 0 |
| fc_AnularRecibos.aspx | menu | 252 | 0 | 0 | 0 |
| fc_Choferes.aspx | menu | 253 | 0 | 0 | 0 |
| fc_CobroCombustibles.aspx | menu | 352 | 0 | 0 | 0 |
| fc_CobroPartes.aspx | menu | 313 | 0 | 0 | 0 |
| fc_Compras_Partes.aspx | menu | 496 | 0 | 0 | 0 |
| fc_Facturas_Combustibles.aspx | menu | 509 | 0 | 0 | 0 |
| fc_Facturas_CombustiblesOtros.aspx | menu | 511 | 0 | 0 | 0 |
| fc_Facturas_Compras.aspx | enlace | 516 | 0 | 0 | 0 |
| fc_Fichas.aspx | menu | 220 | 0 | 0 | 0 |
| fc_MCodigos.aspx | menu | 402 | 0 | 0 | 0 |
| fc_MEstados.aspx | menu | 394 | 0 | 0 | 0 |
| fc_Medidas.aspx | menu | 229 | 0 | 0 | 0 |
| fc_Partes.aspx | menu | 215 | 0 | 0 | 0 |
| fc_Socios.aspx | menu | 226 | 0 | 0 | 0 |
| fc_Suplidores.aspx | menu | 227 | 0 | 0 | 0 |
| fc_Transferencias.aspx | menu | 132 | 0 | 0 | 0 |
| fc_Ventas_Partes.aspx | menu | 601 | 0 | 0 | 0 |
| fc_rpt_CobrosDia.aspx | menu | 107 | 0 | 0 | 3 |
| fc_rpt_CombustibleFechas.aspx | menu | 98 | 0 | 0 | 3 |
| fc_rpt_CombustibleMes.aspx | menu | 94 | 0 | 0 | 3 |
| fc_rpt_CuadreCombustibles.aspx | menu | 129 | 0 | 0 | 3 |
| fc_rpt_CuadrePartes.aspx | menu | 129 | 0 | 0 | 3 |
| fc_rpt_CuadrePartesRecibos.aspx | menu | 129 | 0 | 0 | 3 |
| fc_rpt_DeudaPendiente.aspx | menu | 91 | 0 | 0 | 3 |
| fc_rpt_EstadoCuentas.aspx | menu | 114 | 0 | 0 | 3 |
| fc_rpt_FacturasDeudas.aspx | menu | 158 | 0 | 0 | 3 |
| fc_rpt_FacturasDia.aspx | menu | 114 | 0 | 0 | 3 |
| fc_rpt_FacturasFechas.aspx | menu | 115 | 0 | 0 | 3 |
| fc_rpt_FacturasPeriodo.aspx | menu | 159 | 0 | 0 | 3 |
| fc_rpt_InformeDeuda.aspx | menu | 96 | 0 | 0 | 3 |
| fc_rpt_RecibosPeriodo.aspx | menu | 152 | 0 | 0 | 3 |
| fc_rpt_Resumen_Cobros_Pdf.ashx | enlace | 0 | 0 | 0 | 0 |

**RDLC utilizados**: CobrosDia.rdlc, CombustibleFechas.rdlc, CombustibleMes.rdlc, CuadreCombustibles.rdlc, CuadrePartes.rdlc, CuadrePartesRecibos.rdlc, DeudaPendiente.rdlc, EstadoCuentaFicha.rdlc, FacturasDeuda2.rdlc, FacturasDia.rdlc, FacturasFechas.rdlc, FacturasPeriodo.rdlc, RecibosPeriodo.rdlc, rptFacturasDeuda.rdlc, rptInformeDeuda.rdlc

**Datasets utilizados**: dsRpt_CobrosDia, dsRpt_CombustibleFechas, dsRpt_CombustibleMes, dsRpt_CuadrePartes, dsRpt_DeudaPendiente, dsRpt_EstadoCuentaFicha, dsRpt_Facturas, dsRpt_FacturasDia, dsRpt_FacturasFechas, dsRpt_FacturasPeriodo, dsRpt_InformeDeudasSocio, dsRpt_Recibos, dsRpt_RecibosPeriodo

**Procedimientos utilizados** (46): spMax_Codigo, spMax_ID, spRpt_CuadrePartesRecibos, spRpt_Facturas, sp_Anular_Recibos, sp_Codigos_Exist, sp_Codigos_edit, sp_Codigos_est, sp_Codigos_insert, sp_Codigos_list, sp_Codigos_update, sp_ComprasCab_est, sp_ComprasCab_mant, sp_ComprasDet_est, sp_ComprasDet_insert, sp_ComprasDetalle_list, sp_Compras_est, sp_Compras_list, sp_Compras_mant, sp_Estados_Exist, sp_Estados_est, sp_Estados_insert, sp_Estados_list, sp_Estados_update, sp_FactFichas_list, sp_FacturasDetalle_Mant, sp_FacturasDetalle_insert, sp_FacturasDetalle_list, sp_Facturas_Mant, sp_Facturas_Registro, sp_MEstados_Exist, sp_MEstados_Insert, sp_MEstados_est, sp_MEstados_list, sp_MEstados_update, sp_Mcodigos_edit, sp_Mcodigos_est, sp_Mcodigos_list, sp_Mcodigos_mant, sp_Medidas_Mant, sp_Medidas_est, sp_Recibos_Fecha, sp_Rpt_EstadoCuentaFicha, sp_Rpt_FacturasFechas, sp_Trasferencia_Facturas, sp_rpt_InformeDeudasSocio

**Páginas huérfanas (excluidas)**: fc_CobroRodajes.aspx, fc_Compras.aspx, fc_Compras_Partes_old.aspx, fc_rpt_CombustibleNoComprado.aspx, fc_rpt_ComprasSuplidor.aspx, fc_rpt_ResumenCobrosDia.aspx

## IG — Ingresos/Gastos

**Páginas utilizadas**

| Página | Acceso | LOC | Grid | Upd | ReportViewer |
|---|---|---:|---:|---:|---:|
| Ig_rpt_Beneficiarios.aspx | menu | 68 | 0 | 0 | 3 |
| Ig_rpt_CierreCombusstible.aspx | menu | 81 | 0 | 0 | 3 |
| Ig_rpt_CierreCombusstibleDiario.aspx | menu | 81 | 0 | 0 | 3 |
| Ig_rpt_CierreFactura.aspx | menu | 82 | 0 | 0 | 3 |
| Ig_rpt_CierrePendiente.aspx | menu | 82 | 0 | 0 | 3 |
| Ig_rpt_CierreRecibo.aspx | menu | 82 | 0 | 0 | 3 |
| Ig_rpt_Comb_Ano_Cobro.aspx | menu | 86 | 0 | 0 | 3 |
| Ig_rpt_Comb_Ano_Facturado.aspx | menu | 68 | 0 | 0 | 3 |
| Ig_rpt_Comb_Ano_Galones.aspx | menu | 68 | 0 | 0 | 3 |
| Ig_rpt_Comb_Mes_Cobro.aspx | menu | 68 | 0 | 0 | 3 |
| Ig_rpt_Comb_Mes_Facturado.aspx | menu | 68 | 0 | 0 | 3 |
| Ig_rpt_Comb_Mes_Galones.aspx | menu | 68 | 0 | 0 | 3 |
| Ig_rpt_Cuadro_Anual.aspx | menu | 72 | 0 | 0 | 3 |
| Ig_rpt_Lista_Ingresos_Gastos.aspx | menu | 66 | 0 | 0 | 3 |
| Ig_rpt_Resumen_Ingreso_Gastos.aspx | menu | 66 | 0 | 0 | 3 |
| ig_AnularOp.aspx | menu | 5 | 0 | 0 | 0 |
| ig_Apertura.aspx | menu | 99 | 0 | 0 | 0 |
| ig_Bancos.aspx | menu | 181 | 0 | 0 | 0 |
| ig_Cajas.aspx | menu | 186 | 0 | 0 | 0 |
| ig_CargarChequesXLS.aspx | menu | 5 | 0 | 0 | 0 |
| ig_CargarDep_Ck_XLS.aspx | menu | 5 | 0 | 0 | 0 |
| ig_CargarOpXLS.aspx | menu | 5 | 0 | 0 | 0 |
| ig_Cheques.aspx | menu | 5 | 0 | 0 | 0 |
| ig_Comprobantes.aspx | menu | 93 | 0 | 0 | 0 |
| ig_Conceptos.aspx | menu | 197 | 0 | 0 | 0 |
| ig_Conciliaciones.aspx | menu | 252 | 0 | 0 | 0 |
| ig_Consultas.aspx | menu | 5 | 0 | 0 | 0 |
| ig_Cuentas.aspx | menu | 251 | 0 | 0 | 0 |
| ig_CuentasContables.aspx | menu | 161 | 0 | 0 | 0 |
| ig_Depositos.aspx | menu | 301 | 0 | 0 | 0 |
| ig_DeudaTotal.aspx | menu | 63 | 0 | 0 | 0 |
| ig_Grupos.aspx | menu | 142 | 0 | 0 | 0 |
| ig_Ingresos.aspx | menu | 5 | 0 | 0 | 0 |
| ig_Ingresos_Add.aspx | menu | 5 | 0 | 0 | 0 |
| ig_Movimientos.aspx | menu | 267 | 0 | 0 | 0 |
| ig_MovimientosCaja.aspx | menu | 204 | 0 | 0 | 0 |
| ig_Operaciones.aspx | menu | 5 | 0 | 0 | 0 |
| ig_TipoDocumentos.aspx | menu | 142 | 0 | 0 | 0 |
| ig_TiposCuentas.aspx | menu | 147 | 0 | 0 | 0 |
| ig_TiposEstados.aspx | menu | 112 | 0 | 0 | 0 |
| ig_TiposOperaciones.aspx | menu | 98 | 0 | 0 | 0 |
| ig_rpt_Balanza.aspx | menu | 86 | 0 | 0 | 0 |
| ig_rpt_Combustibles.aspx | menu | 65 | 0 | 0 | 3 |
| ig_rpt_Conceptos.aspx | menu | 58 | 0 | 0 | 3 |
| ig_rpt_Diarios.aspx | menu | 138 | 0 | 0 | 0 |
| ig_rpt_EstadoCaja.aspx | menu | 85 | 0 | 0 | 0 |
| ig_rpt_EstadoCuenta.aspx | menu | 86 | 0 | 0 | 0 |
| ig_rpt_Ingreso_Gastos.aspx | menu | 65 | 0 | 0 | 3 |
| ig_rpt_LibroDiario.aspx | menu | 76 | 0 | 0 | 0 |
| ig_rpt_Mes.aspx | menu | 77 | 0 | 0 | 3 |

**RDLC utilizados**: igop_Anos.rdlc, igop_ChequesBeneficiarios.rdlc, igop_Comb_Ano_Cobro.rdlc, igop_Comb_Ano_Facturado.rdlc, igop_Comb_Ano_Galones.rdlc, igop_Comb_Mes_Cobro.rdlc, igop_Comb_Mes_Facturado.rdlc, igop_Comb_Mes_Galones.rdlc, igop_Combustibles.rdlc, igop_Conceptos.rdlc, igop_Ingresos_Gastos.rdlc, igop_Periodos.rdlc, igop_Resumen_Ingresos_Gastos.rdlc

**Procedimientos utilizados** (59): spIgApertura_Anular, spIgApertura_Generar, spIgApertura_List, spIgBancos_Est, spIgBancos_Mant, spIgCajas_Edit, spIgCajas_Est, spIgCajas_Mant, spIgComprobantes_CrearSimple, spIgComprobantes_Edit, spIgConceptos_Mant, spIgConceptos_est, spIgConciliaciones_Anular, spIgConciliaciones_Cerrar, spIgConciliaciones_Mant, spIgConciliaciones_SetMarcas, spIgCuentasContables_Edit, spIgCuentasContables_Est, spIgCuentasContables_Mant, spIgCuentas_Est, spIgCuentas_Mant, spIgDepositos_Anular, spIgDepositos_Confirmar, spIgDepositos_Mant, spIgGrupos_Mant, spIgGrupos_est, spIgMovimientosCaja_Anular, spIgMovimientosCaja_Mant, spIgMovimientosCaja_Registrar, spIgMovimientosCaja_Revertir, spIgMovimientos_Anular, spIgMovimientos_Mant, spIgMovimientos_Registrar, spIgMovimientos_Revertir, spIgTiposCuentas_Edit, spIgTiposCuentas_Est, spIgTiposCuentas_Mant, spIgTiposDocumentos_Edit, spIgTiposDocumentos_Est, spIgTiposDocumentos_Mant, spIgTiposEstados_Edit, spIgTiposEstados_Mant, spIgTiposOperaciones_Edit, spIgTiposOperaciones_Mant, sp_igop_DeudaTotal, sp_igop_rpt_Anos, sp_igop_rpt_ChequesBeneficiarios, sp_igop_rpt_Comb_Ano_Cobro, sp_igop_rpt_Comb_Ano_Facturado, sp_igop_rpt_Comb_Ano_Galones, sp_igop_rpt_Comb_Mes_Cobro, sp_igop_rpt_Comb_Mes_Facturado, sp_igop_rpt_Comb_Mes_Galones, sp_igop_rpt_Combustible, sp_igop_rpt_Conceptos, sp_igop_rpt_Ingresos_Gastos, sp_igop_rpt_Ingresos_Gastos_Cta, sp_igop_rpt_Mes, sp_igop_rpt_Resumen_Ingresos_Gastos

**Páginas huérfanas (excluidas)**: ig_Cons_IG.aspx, ig_rpt_Anos.aspx, ig_rpt_Comb_Mes.aspx

## Account — 

**Páginas utilizadas**

| Página | Acceso | LOC | Grid | Upd | ReportViewer |
|---|---|---:|---:|---:|---:|
| AddPhoneNumber.aspx | enlace | 21 | 0 | 0 | 0 |
| Confirm.aspx | enlace | 27 | 0 | 0 | 0 |
| Forgot.aspx | enlace | 34 | 0 | 0 | 0 |
| Lockout.aspx | enlace | 8 | 0 | 0 | 0 |
| Manage.aspx | enlace | 132 | 0 | 0 | 0 |
| ManageLogins.aspx | enlace | 58 | 0 | 0 | 0 |
| ManagePassword.aspx | enlace | 75 | 0 | 0 | 0 |
| Register.aspx | enlace | 31 | 0 | 0 | 0 |
| RegisterExternalLogin.aspx | enlace | 114 | 0 | 0 | 0 |
| ResetPassword.aspx | enlace | 36 | 0 | 0 | 0 |
| ResetPasswordConfirmation.aspx | enlace | 9 | 0 | 0 | 0 |
| TwoFactorAuthenticationSignIn.aspx | enlace | 59 | 0 | 0 | 0 |
| VerifyPhoneNumber.aspx | enlace | 36 | 0 | 0 | 0 |

## Raiz — 

**Páginas utilizadas**

| Página | Acceso | LOC | Grid | Upd | ReportViewer |
|---|---|---:|---:|---:|---:|
| About.aspx | enlace | 6 | 0 | 0 | 0 |
| Contact.aspx | enlace | 6 | 0 | 0 | 0 |
| Default.aspx | enlace | 6 | 0 | 0 | 0 |
| Main.aspx | menu | 164 | 0 | 0 | 0 |
| base_Compras.aspx | enlace | 12 | 0 | 0 | 0 |
| base_Controles.aspx | enlace | 12 | 0 | 0 | 0 |
| base_Envios.aspx | enlace | 12 | 0 | 0 | 0 |
| base_Facturacion.aspx | enlace | 12 | 0 | 0 | 0 |
| base_IngGastos.aspx | menu | 12 | 0 | 0 | 0 |
| base_Rodajes.aspx | enlace | 12 | 0 | 0 | 0 |

**Procedimientos utilizados** (1): sp_IngresosDia

## Print — 

**Páginas utilizadas**

| Página | Acceso | LOC | Grid | Upd | ReportViewer |
|---|---|---:|---:|---:|---:|
| Ticket.ashx | enlace | 0 | 0 | 0 | 0 |

## Compartido — 

**Procedimientos utilizados** (114): Busca_TipoFacturaId, spIgApertura_Pendientes, spIgBancos_Edit, spIgBancos_List, spIgCajas_List, spIgCajas_RecalcBalance, spIgComprobantes_Anular, spIgComprobantes_Detalle, spIgComprobantes_List, spIgConceptos_Edit, spIgConceptos_list, spIgConciliaciones_List, spIgConciliaciones_Pendientes, spIgConciliaciones_Totales, spIgCuentasContables_List, spIgCuentas_Edit, spIgCuentas_List, spIgCuentas_RecalcBalance, spIgDepositos_Edit, spIgDepositos_List, spIgGrupos_Edit, spIgGrupos_list, spIgIngresos, spIgIngresosAuto, spIgMovimientosCaja_Edit, spIgMovimientosCaja_List, spIgMovimientos_Edit, spIgMovimientos_List, spIgOperaciones_Edit, spIgOperaciones_List, spIgRpt_Balanza, spIgRpt_CierreCombustibleDiario, spIgRpt_CierreFactCombustible, spIgRpt_CierreFactura, spIgRpt_CierreRecibo, spIgRpt_EstadoCaja, spIgRpt_EstadoCuenta, spIgRpt_LibroDiario, spIgTiposCuentas_List, spIgTiposDocumentos_List, spIgTiposEstados_List, spIgTiposOperaciones_List, spRpt_CobrosDia, spRpt_CombustibleFechas, spRpt_CombustibleMes, spRpt_CuadreCombustibles, spRpt_CuadrePartes, spRpt_CuadreRodajes, spRpt_CuadreRodajesMes, spRpt_CuadreRodajesTotal, spRpt_FacturasDia, spRpt_FacturasPeriodo, spRpt_RecibosPeriodo, spRpt_ResumenCobro, spRpt_RodajesDia, spRpt_RodajesNoCobrado, sp_CatProductos_edit, sp_CatProductos_list, sp_CatProductos_select, sp_Choferes_Mant, sp_Choferes_edit, sp_Choferes_est, sp_Choferes_list, sp_Companias_edit, sp_ComprasCab_edit, sp_ComprasCab_list, sp_ComprasDet_list, sp_Compras_edit, sp_Estados_edit, sp_FactFichas_edit, sp_FacturaSecuenciaMensual_next, sp_FacturasDetalle_edit, sp_Facturas_List_Pend, sp_Facturas_edit, sp_Facturas_est, sp_FichasSocio_edit, sp_Fichas_edit, sp_Fichas_est, sp_Fichas_list, sp_Fichas_mant, sp_MEstados_edit, sp_MarcasProductos_edit, sp_MarcasProductos_list, sp_MarcasProductos_select, sp_Medidas_list_edit, sp_Partes_Mant, sp_Partes_edit, sp_Partes_est, sp_Partes_list, sp_Productos_edit, sp_Productos_list, sp_RecibosDetalle_Mant, sp_RecibosDetalle_list, sp_Recibos_Mant, sp_Recibos_edit, sp_Recibos_est, sp_Rpt_CuadreEnvios, sp_Rpt_DeudaPendiente, sp_Socios_edit, sp_Socios_est, sp_Socios_list, sp_Socios_mant, sp_Suplidores_edit, sp_Suplidores_est, sp_Suplidores_list, sp_Suplidores_mant, sp_envEnviosDetalle_list, sp_envEnvios_Facturas_Pendientes, sp_envEnvios_Mant, sp_envEnvios_edit, sp_envRecepcion_Detalle_List, sp_envRecepcion_Envios_List, sp_igop_rpt_Dias, sp_pre_Rpt_FacturasDeudasGeneral

## Objetos excluidos

**Páginas fuera del vbproj**: Pages/FC/NewFolder1/fc_Fichas.aspx, Pages/FC/NewFolder1/fc_Partes.aspx, Pages/FC/NewFolder1/fc_Socios.aspx

**RDLC no utilizados**: Reports_rdlc/FC/ResumenCobrosDia.rdlc, Reports_rdlc/IG/igop_Comb_Mes.rdlc, Reports_rdlc/PP/rptFacturasDeuda.rdlc, Reports_rdlc/PP/rptInformeDeuda.rdlc, Reports_rdlc/zzzrdlc/FacturasDeuda2.rdlc, Reports_rdlc/zzzrdlc/NewFolder1/FacturasDeuda2.rdlc

**Datasets no utilizados**: dsPre_Cierre.xsd, dsPre_EstadoCuentaCli.xsd, dsPre_Pagos.xsd, dsPre_Prestamos.xsd, dsPre_Rep_Cuotas.xsd, dsPre_rpt_Pagos_Dia.xsd, dsRpt_Acuerdos.xsd, dsRpt_BeneficioFact.xsd, dsRpt_CmbustibleNoComprado.xsd, dsRpt_ControlesDia.xsd, dsRpt_CuadreCobro.xsd, dsRpt_CuadreControles2.xsd, dsRpt_CuadroRodajesMes.xsd, dsRpt_ResumenCobro.xsd, dsRpt_ResumenCobrosDia.xsd, dsRpt_ResumenDeudaPendiente.xsd, dsRpt_RodajesUlt_3_NoCobrado.xsd

**Procedimientos no utilizados** (211): listado completo en `procedimientos.csv`.


## Limitaciones

- La detección es por nombre. Un procedimiento invocado con un nombre armado dinámicamente, o desde fuera de la app (jobs, otros sistemas), aparecería como no utilizado. No se encontró construcción dinámica de nombres en el código.
- Una página enlazada solo desde otra página huérfana se considera huérfana.