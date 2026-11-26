-- ============================================================================
-- Quita guiones, espacios, puntos y "_" de las cedulas ya guardadas.
-- Solo toca valores que, limpios, son exactamente 11 digitos (el resto queda igual).
-- Ejecutar con: sqlcmd -I -b -i db_Cedula_Normalizar.sql   (idempotente)
-- ============================================================================
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

UPDATE t
   SET Cedula = x.Limpia
  FROM dbo.envFacturas t
 CROSS APPLY (SELECT REPLACE(REPLACE(REPLACE(REPLACE(t.Cedula, N'-', N''), N' ', N''), N'.', N''), N'_', N'') AS Limpia) x
 WHERE LEN(x.Limpia) = 11 AND x.Limpia COLLATE Latin1_General_BIN2 NOT LIKE N'%[^0-9]%'
   AND DATALENGTH(t.Cedula) <> DATALENGTH(x.Limpia);
PRINT CONCAT('envFacturas.Cedula: ', @@ROWCOUNT);

UPDATE t
   SET CedulaRecibe = x.Limpia
  FROM dbo.envFacturas t
 CROSS APPLY (SELECT REPLACE(REPLACE(REPLACE(REPLACE(t.CedulaRecibe, N'-', N''), N' ', N''), N'.', N''), N'_', N'') AS Limpia) x
 WHERE LEN(x.Limpia) = 11 AND x.Limpia COLLATE Latin1_General_BIN2 NOT LIKE N'%[^0-9]%'
   AND DATALENGTH(t.CedulaRecibe) <> DATALENGTH(x.Limpia);
PRINT CONCAT('envFacturas.CedulaRecibe: ', @@ROWCOUNT);

UPDATE t
   SET Cedula = x.Limpia
  FROM dbo.envRecibos t
 CROSS APPLY (SELECT REPLACE(REPLACE(REPLACE(REPLACE(t.Cedula, N'-', N''), N' ', N''), N'.', N''), N'_', N'') AS Limpia) x
 WHERE LEN(x.Limpia) = 11 AND x.Limpia COLLATE Latin1_General_BIN2 NOT LIKE N'%[^0-9]%'
   AND DATALENGTH(t.Cedula) <> DATALENGTH(x.Limpia);
PRINT CONCAT('envRecibos.Cedula: ', @@ROWCOUNT);

COMMIT TRANSACTION;
GO
