/* Insert multiple en dbo.partes (base AsodumihaPro).
   PK: (IdCompania, IdParte). Estructura verificada en la base en vivo. */
USE AsodumihaPro;
GO

/* ---------- Opcion 1: INSERT con varias filas (script directo) ---------- */
-- Descomentar y ajustar los valores; falla si algun (IdCompania, IdParte) ya existe.
/*
INSERT INTO dbo.partes
    (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado)
VALUES
    (1, N'3001', N'FILTRO ACEITE', 1, 150.00, 250.00, 10.0, 20.0, 0.0, N'A'),
    (1, N'3002', N'FILTRO AIRE',   1, 200.00, 320.00, 10.0, 20.0, 0.0, N'A'),
    (1, N'3003', N'FILTRO DIESEL', 1, 220.00, 350.00, 10.0, 20.0, 0.0, N'A');
*/
GO

/* ---------- Opcion 2: procedure con parametro tipo tabla (desde la aplicacion) ---------- */
IF TYPE_ID(N'dbo.PartesType') IS NULL
    CREATE TYPE dbo.PartesType AS TABLE
    (
        IdParte       nvarchar(8)   NOT NULL PRIMARY KEY,
        Descripcion   nvarchar(80)  NULL,
        TipMedida     int           NULL,
        PrecioCompra  numeric(18,2) NULL,
        PrecioVenta   numeric(18,2) NULL,
        CantMinima    numeric(18,1) NULL,
        CantReorden   numeric(18,1) NULL,
        CantExistente numeric(18,1) NULL,
        Estado        nchar(2)      NULL
    );
GO

CREATE OR ALTER PROCEDURE dbo.sp_Partes_InsertMultiple
    @IdCompania int,
    @Partes     dbo.PartesType READONLY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        -- Partes que ya existen: se rechaza todo el lote para no insertar a medias
        IF EXISTS (SELECT 1 FROM dbo.partes p JOIN @Partes t ON t.IdParte = p.IdParte WHERE p.IdCompania = @IdCompania)
        BEGIN
            DECLARE @dup nvarchar(max) =
                (SELECT STRING_AGG(CAST(t.IdParte AS nvarchar(max)), N', ')
                   FROM dbo.partes p JOIN @Partes t ON t.IdParte = p.IdParte
                  WHERE p.IdCompania = @IdCompania);
            THROW 50001, N'Ya existen las partes: ' + @dup, 1;
        END

        INSERT INTO dbo.partes
            (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado)
        SELECT @IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente,
               ISNULL(Estado, N'A')
          FROM @Partes;

        SELECT @@ROWCOUNT AS Insertadas;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* Ejemplo de uso:
DECLARE @p dbo.PartesType;
INSERT INTO @p (IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado)
VALUES (N'3001', N'FILTRO ACEITE', 1, 150, 250, 10, 20, 0, N'A'),
       (N'3002', N'FILTRO AIRE',   1, 200, 320, 10, 20, 0, N'A');
EXEC dbo.sp_Partes_InsertMultiple @IdCompania = 1, @Partes = @p;
*/
