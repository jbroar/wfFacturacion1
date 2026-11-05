-- ============================================================================
-- Migracion 04: Copia ASPNETDB.dbo.RecibosDetalle -> dbAsodumiha3.dbo.RecibosDetalle
--
-- Las columnas coinciden entre origen y destino, no requiere valores por
-- defecto. Ejecutar despues de db_Migracion03_Copiar_Recibos.sql.
-- ============================================================================
SET NOCOUNT ON;

-- Filas de origen sin recibo padre (IdCompania+IdRecibo+FecRecibo). Son datos
-- huerfanos preexistentes en ASPNETDB; se reportan aparte para no abortar
-- toda la migracion por una violacion de FK.
IF OBJECT_ID('tempdb..#RecibosDetalleHuerfanas') IS NOT NULL DROP TABLE #RecibosDetalleHuerfanas;
SELECT src.IdCompania, src.IdRecibo, src.FecRecibo, src.Seq
INTO #RecibosDetalleHuerfanas
FROM ASPNETDB.dbo.RecibosDetalle src
WHERE NOT EXISTS (
    SELECT 1 FROM dbAsodumiha3.dbo.Recibos r
    WHERE r.IdCompania = src.IdCompania
      AND r.IdRecibo   = src.IdRecibo
      AND r.FecRecibo  = src.FecRecibo
);

INSERT INTO dbAsodumiha3.dbo.RecibosDetalle
    (Usuario, Programa, FechaUdt, IdCompania, IdRecibo, FecRecibo, Seq, IdFactura, FecFactura, TipFactura,
     Importe, Mora, Cobrado, Estado, IdFicha)
SELECT
    src.Usuario, src.Programa, src.FechaUdt, src.IdCompania, src.IdRecibo, src.FecRecibo, src.Seq,
    src.IdFactura, src.FecFactura, src.TipFactura, src.Importe, src.Mora, src.Cobrado, src.Estado, src.IdFicha
FROM ASPNETDB.dbo.RecibosDetalle src
WHERE NOT EXISTS (
    SELECT 1 FROM dbAsodumiha3.dbo.RecibosDetalle d
    WHERE d.IdCompania = src.IdCompania
      AND d.IdRecibo   = src.IdRecibo
      AND d.FecRecibo  = src.FecRecibo
      AND d.Seq        = src.Seq
  )
  AND NOT EXISTS (
    SELECT 1 FROM #RecibosDetalleHuerfanas h
    WHERE h.IdCompania = src.IdCompania
      AND h.IdRecibo   = src.IdRecibo
      AND h.FecRecibo  = src.FecRecibo
      AND h.Seq        = src.Seq
  );

PRINT 'RecibosDetalle copiados: ' + CAST(@@ROWCOUNT AS varchar(20));

IF EXISTS (SELECT 1 FROM #RecibosDetalleHuerfanas)
BEGIN
    DECLARE @Huerfanas int = (SELECT COUNT(*) FROM #RecibosDetalleHuerfanas);
    PRINT 'ATENCION: se omitieron ' + CAST(@Huerfanas AS varchar(20))
        + ' filas de RecibosDetalle sin Recibo padre (revisar manualmente):';
    SELECT * FROM #RecibosDetalleHuerfanas;
END

DROP TABLE #RecibosDetalleHuerfanas;
