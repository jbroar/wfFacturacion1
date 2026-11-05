-- ============================================================================
-- Migracion 01: Copia ASPNETDB.dbo.Facturas -> dbAsodumiha3.dbo.Facturas
--
-- dbAsodumiha3.Facturas tiene columnas que no existen en ASPNETDB.Facturas
-- (IdChofer, Lavado, IdSocioResponsable, IdBomba, LecturaBomba). De esas,
-- IdChofer, IdSocioResponsable e IdBomba son NOT NULL sin default, por lo que
-- se insertan en 0 (misma convencion usada en FacturasTransf).
--
-- Incluye NOT EXISTS para poder re-ejecutar el script sin duplicar filas si
-- la tabla destino ya tiene datos (usa clave primaria IdCompania+IdFactura+
-- FecFactura+IdFicha). Se agrega COLLATE DATABASE_DEFAULT porque las dos
-- bases tienen collations distintas (ASPNETDB=Latin1_General_CI_AI,
-- dbAsodumiha3=Modern_Spanish_CI_AS).
-- ============================================================================
SET NOCOUNT ON;

INSERT INTO dbAsodumiha3.dbo.Facturas
    (Usuario, Programa, FechaUdt, IdCompania, IdFactura, FecFactura, IdFicha, IdChofer, Chofer,
     IdFichaOrigen, TipFactura, FecPago, Condicion, Importe, Mora, Cobrado, Comentario, Estado,
     Placa, Lavado, IdSocioResponsable, IdBomba, LecturaBomba)
SELECT
    src.Usuario, src.Programa, src.FechaUdt, src.IdCompania, src.IdFactura, src.FecFactura, src.IdFicha,
    0 AS IdChofer, src.Chofer, src.IdFichaOrigen, src.TipFactura, src.FecPago, src.Condicion, src.Importe,
    src.Mora, src.Cobrado, src.Comentario, src.Estado, src.Placa,
    NULL AS Lavado, 0 AS IdSocioResponsable, 0 AS IdBomba, NULL AS LecturaBomba
FROM ASPNETDB.dbo.Facturas src
WHERE NOT EXISTS (
    SELECT 1 FROM dbAsodumiha3.dbo.Facturas d
    WHERE d.IdCompania = src.IdCompania
      AND d.IdFactura  = src.IdFactura
      AND d.FecFactura = src.FecFactura
      AND d.IdFicha    = src.IdFicha COLLATE DATABASE_DEFAULT
);

PRINT 'Facturas copiadas: ' + CAST(@@ROWCOUNT AS varchar(20));
