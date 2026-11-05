-- ============================================================================
-- Migracion 02: Copia ASPNETDB.dbo.FacturasDetalle -> dbAsodumiha3.dbo.FacturasDetalle
--
-- Las columnas coinciden entre origen y destino, no requiere valores por
-- defecto. Ejecutar despues de db_Migracion01_Copiar_Facturas.sql.
-- ============================================================================
SET NOCOUNT ON;

-- Filas de origen sin factura padre (IdCompania+IdFactura+FecFactura+IdFicha).
-- Son datos huerfanos preexistentes en ASPNETDB (la FecFactura del detalle no
-- coincide con la de ninguna Factura de esa misma Ficha); se reportan aparte
-- para no abortar toda la migracion por una violacion de FK.
IF OBJECT_ID('tempdb..#FacturasDetalleHuerfanas') IS NOT NULL DROP TABLE #FacturasDetalleHuerfanas;
SELECT src.IdCompania, src.IdFactura, src.FecFactura, src.IdFicha, src.IdParte
INTO #FacturasDetalleHuerfanas
FROM ASPNETDB.dbo.FacturasDetalle src
WHERE NOT EXISTS (
    SELECT 1 FROM dbAsodumiha3.dbo.Facturas f
    WHERE f.IdCompania = src.IdCompania
      AND f.IdFactura  = src.IdFactura
      AND f.FecFactura = src.FecFactura
      AND f.IdFicha    = src.IdFicha COLLATE DATABASE_DEFAULT
);

INSERT INTO dbAsodumiha3.dbo.FacturasDetalle
    (Usuario, Programa, FechaUdt, IdCompania, IdFactura, FecFactura, IdFicha, IdParte, Cantidad, Precio, Importe, Estado)
SELECT
    src.Usuario, src.Programa, src.FechaUdt, src.IdCompania, src.IdFactura, src.FecFactura, src.IdFicha,
    src.IdParte, src.Cantidad, src.Precio, src.Importe, src.Estado
FROM ASPNETDB.dbo.FacturasDetalle src
WHERE NOT EXISTS (
    SELECT 1 FROM dbAsodumiha3.dbo.FacturasDetalle d
    WHERE d.IdCompania = src.IdCompania
      AND d.IdFactura  = src.IdFactura
      AND d.FecFactura = src.FecFactura
      AND d.IdFicha    = src.IdFicha COLLATE DATABASE_DEFAULT
      AND d.IdParte    = src.IdParte COLLATE DATABASE_DEFAULT
  )
  AND NOT EXISTS (
    SELECT 1 FROM #FacturasDetalleHuerfanas h
    WHERE h.IdCompania = src.IdCompania
      AND h.IdFactura  = src.IdFactura
      AND h.FecFactura = src.FecFactura
      AND h.IdFicha    = src.IdFicha COLLATE DATABASE_DEFAULT
      AND h.IdParte    = src.IdParte COLLATE DATABASE_DEFAULT
  );

PRINT 'FacturasDetalle copiadas: ' + CAST(@@ROWCOUNT AS varchar(20));

IF EXISTS (SELECT 1 FROM #FacturasDetalleHuerfanas)
BEGIN
    DECLARE @Huerfanas int = (SELECT COUNT(*) FROM #FacturasDetalleHuerfanas);
    PRINT 'ATENCION: se omitieron ' + CAST(@Huerfanas AS varchar(20))
        + ' filas de FacturasDetalle sin Factura padre (revisar manualmente):';
    SELECT * FROM #FacturasDetalleHuerfanas;
END

DROP TABLE #FacturasDetalleHuerfanas;
