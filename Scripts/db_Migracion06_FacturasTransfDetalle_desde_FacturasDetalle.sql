-- ============================================================================
-- Migracion 06: dbAsodumiha3.dbo.FacturasDetalle -> dbAsodumiha3.dbo.FacturasTransfDetalle
--
-- Ejecutar despues de db_Migracion02_Copiar_FacturasDetalle.sql y
-- db_Migracion05_FacturasTransf_desde_Facturas.sql.
--
-- A diferencia de un filtro directo por Estado, este script hace INNER JOIN
-- contra FacturasTransf para que cada detalle copiado corresponda
-- exactamente a una factura que si quedo en FacturasTransf (misma clave
-- IdCompania+IdFactura+FecFactura+IdFicha), en vez de filtrar el detalle por
-- su propio Estado de forma independiente.
-- ============================================================================
SET NOCOUNT ON;

INSERT INTO dbAsodumiha3.dbo.FacturasTransfDetalle
    (Usuario, Programa, FechaUdt, IdCompania, IdFactura, FecFactura, IdParte, IdFicha, Cantidad, Precio, Importe, Estado)
SELECT
    fd.Usuario, fd.Programa, fd.FechaUdt, fd.IdCompania, fd.IdFactura, fd.FecFactura, fd.IdParte, fd.IdFicha,
    fd.Cantidad, fd.Precio, fd.Importe, fd.Estado
FROM dbAsodumiha3.dbo.FacturasDetalle fd
INNER JOIN dbAsodumiha3.dbo.FacturasTransf ft
    ON ft.IdCompania = fd.IdCompania
   AND ft.IdFactura  = fd.IdFactura
   AND ft.FecFactura = fd.FecFactura
   AND ft.IdFicha    = fd.IdFicha
WHERE NOT EXISTS (
    SELECT 1 FROM dbAsodumiha3.dbo.FacturasTransfDetalle td
    WHERE td.IdCompania = fd.IdCompania
      AND td.IdFactura  = fd.IdFactura
      AND td.FecFactura = fd.FecFactura
      AND td.IdFicha    = fd.IdFicha
      AND td.IdParte    = fd.IdParte
);

PRINT 'FacturasTransfDetalle insertadas: ' + CAST(@@ROWCOUNT AS varchar(20));
