-- ============================================================================
-- Migracion 05: dbAsodumiha3.dbo.Facturas (Estado IN ('I','T')) -> dbAsodumiha3.dbo.FacturasTransf
--
-- Ejecutar despues de db_Migracion01_Copiar_Facturas.sql, ya que toma como
-- origen la tabla Facturas ya migrada (no ASPNETDB directamente). Como
-- Facturas y FacturasTransf comparten exactamente las mismas columnas, es
-- una copia 1 a 1 sin necesidad de valores por defecto.
-- ============================================================================
SET NOCOUNT ON;

INSERT INTO dbAsodumiha3.dbo.FacturasTransf
    (Usuario, Programa, FechaUdt, IdCompania, IdFactura, FecFactura, IdFicha, IdChofer, Chofer,
     IdFichaOrigen, TipFactura, FecPago, Condicion, Importe, Mora, Cobrado, Comentario, Estado,
     Placa, Lavado, IdSocioResponsable, IdBomba, LecturaBomba)
SELECT
    f.Usuario, f.Programa, f.FechaUdt, f.IdCompania, f.IdFactura, f.FecFactura, f.IdFicha, f.IdChofer, f.Chofer,
    f.IdFichaOrigen, f.TipFactura, f.FecPago, f.Condicion, f.Importe, f.Mora, f.Cobrado, f.Comentario, f.Estado,
    f.Placa, f.Lavado, f.IdSocioResponsable, f.IdBomba, f.LecturaBomba
FROM dbAsodumiha3.dbo.Facturas f
WHERE f.Estado IN ('I', 'T')
  AND NOT EXISTS (
    SELECT 1 FROM dbAsodumiha3.dbo.FacturasTransf t
    WHERE t.IdCompania = f.IdCompania
      AND t.IdFactura  = f.IdFactura
      AND t.FecFactura = f.FecFactura
      AND t.IdFicha    = f.IdFicha
  );

PRINT 'FacturasTransf insertadas: ' + CAST(@@ROWCOUNT AS varchar(20));
