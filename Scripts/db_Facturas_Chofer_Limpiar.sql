/*
============================================================================
 Limpieza de dbo.Facturas.Chofer: elimina numeros y caracteres especiales.

 Reemplaza los UPDATE separados (replace de 0-9, '-', '.', '/', '>', '¨',
 Ltrim, Rtrim) por una sola pasada que deja UNICAMENTE letras (A-Z, a-z, con
 acentos, u y n con tilde/dieresis) y espacios. Asi tambien se eliminan los
 caracteres especiales que no estaban en la lista original (, ; : # ( ) etc.).

 - Idempotente: se puede ejecutar mas de una vez; solo toca filas que tengan
   algun caracter no permitido, o espacios sobrantes al inicio/final.
 - La comparacion es binaria (Latin1_General_BIN) para que el rango A-Z no
   dependa de la collation de la base.
 - Los caracteres acentuados se arman con NCHAR para que el script no
   dependa de la codificacion del archivo.
 - Ejecutar con: sqlcmd -I -b -i db_Facturas_Chofer_Limpiar.sql
   (cambiar la base con -d). Se recomienda respaldar o revisar la vista
   previa (paso 1) antes de aplicar el paso 2.
============================================================================
*/
SET NOCOUNT ON;

DECLARE @patron nvarchar(200) =
    N'%[^A-Za-z ' +
    NCHAR(193) + NCHAR(201) + NCHAR(205) + NCHAR(211) + NCHAR(218) + NCHAR(220) + NCHAR(209) +   -- A E I O U U(dieresis) N con tilde, mayusculas
    NCHAR(225) + NCHAR(233) + NCHAR(237) + NCHAR(243) + NCHAR(250) + NCHAR(252) + NCHAR(241) +   -- idem minusculas
    N']%';

-- 1) Vista previa: cuantas facturas se veran afectadas y ejemplos del antes/despues
SELECT COUNT(*) AS FacturasConCaracteresInvalidos
  FROM dbo.Facturas
 WHERE PATINDEX(@patron, Chofer COLLATE Latin1_General_BIN) > 0;

SELECT TOP (50) Chofer AS Antes
  FROM dbo.Facturas
 WHERE PATINDEX(@patron, Chofer COLLATE Latin1_General_BIN) > 0
 GROUP BY Chofer;

-- 2) Limpieza. Cada vuelta quita el primer caracter invalido de cada fila
--    (Chofer mide maximo 60, asi que termina en 60 vueltas como mucho).
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @filas int = 1;
    WHILE @filas > 0
    BEGIN
        UPDATE dbo.Facturas
           SET Chofer = STUFF(Chofer, PATINDEX(@patron, Chofer COLLATE Latin1_General_BIN), 1, N'')
         WHERE PATINDEX(@patron, Chofer COLLATE Latin1_General_BIN) > 0;
        SET @filas = @@ROWCOUNT;
    END

    -- Espacios sobrantes al inicio y al final (equivale a Ltrim/Rtrim de los scripts originales)
    UPDATE dbo.Facturas
       SET Chofer = LTRIM(RTRIM(Chofer))
     WHERE Chofer <> LTRIM(RTRIM(Chofer));

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH

-- 3) Verificacion: debe devolver 0
SELECT COUNT(*) AS FacturasConCaracteresInvalidos_Despues
  FROM dbo.Facturas
 WHERE PATINDEX(@patron, Chofer COLLATE Latin1_General_BIN) > 0;
