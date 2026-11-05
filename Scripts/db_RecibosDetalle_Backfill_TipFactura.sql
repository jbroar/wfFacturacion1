/*
============================================================================
 Backfill: RecibosDetalle.TipFactura quedo en NULL en 54 filas historicas
 porque sp_RecibosDetalle_Mant nunca lo persistio hasta ahora (ver
 db_sp_RecibosDetalle_Mant_TipFactura_Fix.sql, ya aplicado).

 Este script rellena esas filas cruzando contra Facturas por la llave
 compuesta real (IdCompania, IdFactura, FecFactura, IdFicha -- la misma
 que usa sp_RecibosDetalle_list, ver db_sp_RecibosDetalle_list_JoinIdFicha_Fix.sql).

 Verificado en dbAsodumiha3 (2026-09-15):
   - 54 filas de RecibosDetalle con TipFactura IS NULL.
   - Las 54 tienen match unico en Facturas por (IdCompania, IdFactura,
     FecFactura, IdFicha) -- 0 quedarian sin poder resolverse.

 Revisar el SELECT de verificacion antes de correr el UPDATE.

 ESTADO: ya ejecutado en dbAsodumiha3 el 2026-09-15 (54 filas actualizadas,
 0 quedaron en NULL). Se deja el script para referencia / por si hace
 falta correrlo en otro ambiente (ej. produccion vs. desarrollo).
============================================================================
*/

USE [dbAsodumiha3]
GO

-- 1) Verificacion: filas que se van a actualizar y a que TipFactura quedarian.
SELECT r.IdCompania, r.idRecibo, r.FecRecibo, r.Seq, r.IdFicha, r.IdFactura, r.FecFactura,
       r.TipFactura AS TipFactura_Actual, f.TipFactura AS TipFactura_Nuevo
  FROM dbo.RecibosDetalle r
  INNER JOIN dbo.Facturas f
          ON f.IdCompania = r.IdCompania
         AND f.IdFactura  = r.IdFactura
         AND f.FecFactura = r.FecFactura
         AND f.IdFicha    = r.IdFicha
 WHERE r.TipFactura IS NULL
 ORDER BY r.idRecibo, r.Seq;
GO

-- 2) Backfill. Descomentar para ejecutar despues de revisar el SELECT anterior.
/*
UPDATE r
   SET r.TipFactura = f.TipFactura
  FROM dbo.RecibosDetalle r
  INNER JOIN dbo.Facturas f
          ON f.IdCompania = r.IdCompania
         AND f.IdFactura  = r.IdFactura
         AND f.FecFactura = r.FecFactura
         AND f.IdFicha    = r.IdFicha
 WHERE r.TipFactura IS NULL;
*/
GO

-- 3) Verificacion post-backfill (correr despues del UPDATE).
/*
SELECT COUNT(*) AS quedan_null FROM dbo.RecibosDetalle WHERE TipFactura IS NULL;
*/
