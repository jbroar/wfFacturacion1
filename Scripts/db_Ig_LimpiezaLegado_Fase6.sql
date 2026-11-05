/*
  MODULO INGRESOS Y GASTOS (IG) - Fase 6: limpieza de objetos legados
  Elimina procedimientos y funciones que dejaron de funcionar al normalizar las tablas base (usaban IdCompania,
  IdTipDoc, NoCuenta, Comentario, igTipoDocumentos...) y que ninguna pagina activa llama.
  Sus definiciones estan respaldadas en Scripts/db_Ig_Legado_Respaldo_Fase6.sql.
*/

IF OBJECT_ID('dbo.fn_Secuencia') IS NOT NULL DROP FUNCTION dbo.fn_Secuencia;
IF OBJECT_ID('dbo.fnTbl_ig_Periodos') IS NOT NULL DROP FUNCTION dbo.fnTbl_ig_Periodos;
IF OBJECT_ID('dbo.fnTbl_ig_Resumen') IS NOT NULL DROP FUNCTION dbo.fnTbl_ig_Resumen;
IF OBJECT_ID('dbo.sp_ActualizarConceptos', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ActualizarConceptos;
IF OBJECT_ID('dbo.sp_ig_conceptos', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_conceptos;
IF OBJECT_ID('dbo.sp_ig_conceptos_est', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_conceptos_est;
IF OBJECT_ID('dbo.sp_ig_conceptos_list_edit', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_conceptos_list_edit;
IF OBJECT_ID('dbo.sp_ig_conceptos_Mant', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_conceptos_Mant;
IF OBJECT_ID('dbo.sp_Ig_Cuentas_Est', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_Ig_Cuentas_Est;
IF OBJECT_ID('dbo.sp_Ig_Cuentas_Mant', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_Ig_Cuentas_Mant;
IF OBJECT_ID('dbo.sp_ig_Ingresos', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Ingresos;
IF OBJECT_ID('dbo.sp_ig_Ingresos_Dia', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Ingresos_Dia;
IF OBJECT_ID('dbo.sp_ig_Operaciones_Anu', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Operaciones_Anu;
IF OBJECT_ID('dbo.sp_ig_Operaciones_ins', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Operaciones_ins;
IF OBJECT_ID('dbo.sp_ig_Operaciones_list', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Operaciones_list;
IF OBJECT_ID('dbo.sp_ig_Operaciones_list_edit', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Operaciones_list_edit;
IF OBJECT_ID('dbo.sp_ig_Operaciones_list_Periodo', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Operaciones_list_Periodo;
IF OBJECT_ID('dbo.sp_ig_Operaciones_Mant', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Operaciones_Mant;
IF OBJECT_ID('dbo.sp_ig_Operaciones_upd', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Operaciones_upd;
IF OBJECT_ID('dbo.sp_ig_rpt_Dias', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_rpt_Dias;
IF OBJECT_ID('dbo.sp_ig_rpt_Mes', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_rpt_Mes;
IF OBJECT_ID('dbo.sp_ig_Tipodocumentos_est', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Tipodocumentos_est;
IF OBJECT_ID('dbo.sp_ig_Tipodocumentos_ins', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Tipodocumentos_ins;
IF OBJECT_ID('dbo.sp_ig_Tipodocumentos_list_edit', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Tipodocumentos_list_edit;
IF OBJECT_ID('dbo.sp_ig_Tipodocumentos_Mant', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Tipodocumentos_Mant;
IF OBJECT_ID('dbo.sp_ig_Tipodocumentos_upd', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_ig_Tipodocumentos_upd;
IF OBJECT_ID('dbo.sp_igop_rpt_Anos_Rodaje', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_Anos_Rodaje;
IF OBJECT_ID('dbo.sp_igop_rpt_Dias', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_Dias;
IF OBJECT_ID('dbo.sp_igop_rpt_Gastos', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_Gastos;
IF OBJECT_ID('dbo.sp_igop_rpt_IngGas_Anual', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_IngGas_Anual;
IF OBJECT_ID('dbo.sp_igop_rpt_IngGas_semestral', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_IngGas_semestral;
IF OBJECT_ID('dbo.sp_igop_rpt_IngGas_trimestral', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_IngGas_trimestral;
IF OBJECT_ID('dbo.sp_igop_rpt_Ingresos', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_Ingresos;
IF OBJECT_ID('dbo.sp_igop_rpt_Mes', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_Mes;
IF OBJECT_ID('dbo.sp_igop_rpt_Mes_Comb', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_Mes_Comb;
IF OBJECT_ID('dbo.sp_igop_rpt_Mes_Rodaje', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_Mes_Rodaje;
IF OBJECT_ID('dbo.sp_igop_rpt_Operaciones_Mes', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_Operaciones_Mes;
IF OBJECT_ID('dbo.sp_igop_rpt_Periodo', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_Periodo;
IF OBJECT_ID('dbo.sp_igop_rpt_Semestral', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_rpt_Semestral;
IF OBJECT_ID('dbo.sp_igop_Tipodocumentos_list_edit', 'P') IS NOT NULL DROP PROCEDURE dbo.sp_igop_Tipodocumentos_list_edit;
IF OBJECT_ID('dbo.spIgOperaciones_Anulacion', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgOperaciones_Anulacion;
IF OBJECT_ID('dbo.spIgOperaciones_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgOperaciones_Insert;
IF OBJECT_ID('dbo.spIgOperaciones_List_Periodo', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgOperaciones_List_Periodo;
IF OBJECT_ID('dbo.spIgOperaciones_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgOperaciones_Update;
IF OBJECT_ID('dbo.spIgTipoDocumentos_Edit', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgTipoDocumentos_Edit;
IF OBJECT_ID('dbo.spIgTipoDocumentos_Est', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgTipoDocumentos_Est;
IF OBJECT_ID('dbo.spIgTipoDocumentos_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgTipoDocumentos_Insert;
IF OBJECT_ID('dbo.spIgTipoDocumentos_List', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgTipoDocumentos_List;
IF OBJECT_ID('dbo.spIgTipoDocumentos_Mant', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgTipoDocumentos_Mant;
IF OBJECT_ID('dbo.spIgTipoDocumentos_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgTipoDocumentos_Update;
GO
PRINT 'Fase 6 IG (limpieza de objetos legados) completada.';
GO
