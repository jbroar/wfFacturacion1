-- ============================================================================
-- Migracion 03: Copia ASPNETDB.dbo.Recibos -> dbAsodumiha3.dbo.Recibos
--
-- dbAsodumiha3.Recibos tiene columnas que no existen en ASPNETDB.Recibos
-- (IdUsuario, IdAgencia, IdAspNetUser). IdUsuario e IdAgencia son NOT NULL
-- sin default, por lo que se insertan en 0. IdAspNetUser es nullable y se
-- deja en NULL.
-- ============================================================================
SET NOCOUNT ON;

INSERT INTO dbAsodumiha3.dbo.Recibos
    (Usuario, Programa, FechaUdt, IdCompania, IdRecibo, FecRecibo, IdFicha, TipPago, Importe, Comentario, Estado,
     IdUsuario, IdAgencia, IdAspNetUser)
SELECT
    src.Usuario, src.Programa, src.FechaUdt, src.IdCompania, src.IdRecibo, src.FecRecibo, src.IdFicha,
    src.TipPago, src.Importe, src.Comentario, src.Estado,
    0 AS IdUsuario, 0 AS IdAgencia, NULL AS IdAspNetUser
FROM ASPNETDB.dbo.Recibos src
WHERE NOT EXISTS (
    SELECT 1 FROM dbAsodumiha3.dbo.Recibos d
    WHERE d.IdCompania = src.IdCompania
      AND d.IdRecibo   = src.IdRecibo
      AND d.FecRecibo  = src.FecRecibo
);

PRINT 'Recibos copiados: ' + CAST(@@ROWCOUNT AS varchar(20));
