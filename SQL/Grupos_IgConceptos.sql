-- ============================================================================
-- Grupos de conceptos (Ingresos y Gastos)
--   1. Tabla IgGrupos
--   2. Columna IdGrupo (nullable) + FK en IgConceptos
--   3. Procedimientos de IgGrupos (mantenimiento y combo)
--   4. Procedimientos de IgConceptos actualizados para IdGrupo / DescGrupo
-- Es re-ejecutable (idempotente). El respaldo de los SP originales de IgConceptos
-- esta en Backup_spIgConceptos_originales.sql
-- ============================================================================
USE dbAsodumiha3;
GO

-- 1. Tabla -------------------------------------------------------------------
IF OBJECT_ID('dbo.IgGrupos', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.IgGrupos
    (
        IdGrupo     int IDENTITY(1,1) NOT NULL CONSTRAINT Pk_IgGrupos PRIMARY KEY,
        IdCompania  int          NOT NULL,
        Descripcion nvarchar(40) NOT NULL,
        Estado      nchar(1)     NOT NULL CONSTRAINT DF_IgGrupos_Estado DEFAULT ('A')
    );
END
GO

-- 2. IdGrupo en IgConceptos ----------------------------------------------------
IF COL_LENGTH('dbo.IgConceptos', 'IdGrupo') IS NULL
    ALTER TABLE dbo.IgConceptos ADD IdGrupo int NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_IgConceptos_IgGrupos')
    ALTER TABLE dbo.IgConceptos
        ADD CONSTRAINT FK_IgConceptos_IgGrupos FOREIGN KEY (IdGrupo) REFERENCES dbo.IgGrupos (IdGrupo);
GO

-- 3. Procedimientos de IgGrupos ------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.spIgGrupos_list
(
    @IdCompania int
)
AS
    SELECT g.IdCompania, g.IdGrupo, g.Descripcion, g.Estado,
           DescEstado = e.DescEstado
      FROM dbo.IgGrupos g
           INNER JOIN dbo.viE_estados e ON e.IdEstado = g.Estado
     WHERE g.IdCompania = @IdCompania
     ORDER BY g.Descripcion;
GO

CREATE OR ALTER PROCEDURE dbo.spIgGrupos_Edit
(
    @IdCompania int,
    @IdGrupo    int
)
AS
    SELECT g.IdCompania, g.IdGrupo, g.Descripcion, g.Estado,
           DescEstado = e.DescEstado
      FROM dbo.IgGrupos g
           INNER JOIN dbo.viE_estados e ON e.IdEstado = g.Estado
     WHERE g.IdCompania = @IdCompania AND g.IdGrupo = @IdGrupo;
GO

-- Combo de grupos para ig_Conceptos: los activos, mas el grupo actual del concepto
-- aunque este inactivo (para no perder el valor al editar).
CREATE OR ALTER PROCEDURE dbo.spIgGrupos_Combo
(
    @IdCompania   int,
    @IdGrupoActual int = 0
)
AS
    SELECT g.IdGrupo,
           Descripcion = CASE WHEN g.Estado = 'A' THEN g.Descripcion
                              ELSE g.Descripcion + N' (inactivo)' END
      FROM dbo.IgGrupos g
     WHERE g.IdCompania = @IdCompania
       AND (g.Estado = 'A' OR g.IdGrupo = @IdGrupoActual)
     ORDER BY g.Descripcion;
GO

-- Devuelve: 0 = ok, 2 = descripcion duplicada, otro = error (registrado en Mensajes)
CREATE OR ALTER PROCEDURE dbo.spIgGrupos_Insert
(
    @IdGrupo     int,
    @IdCompania  int,
    @Descripcion nvarchar(40),
    @Estado      nchar(1)
)
AS
BEGIN
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM dbo.IgGrupos
                    WHERE IdCompania = @IdCompania AND Descripcion = @Descripcion)
            RETURN 2;

        INSERT INTO dbo.IgGrupos (IdCompania, Descripcion, Estado)
        VALUES (@IdCompania, @Descripcion, @Estado);
    END TRY
    BEGIN CATCH
        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), '[spIgGrupos_Insert]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');
        RETURN ERROR_NUMBER();
    END CATCH

    RETURN 0;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgGrupos_Update
(
    @IdGrupo     int,
    @IdCompania  int,
    @Descripcion nvarchar(40),
    @Estado      nchar(1)
)
AS
BEGIN
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM dbo.IgGrupos
                    WHERE IdCompania = @IdCompania AND Descripcion = @Descripcion AND IdGrupo <> @IdGrupo)
            RETURN 2;

        UPDATE dbo.IgGrupos
           SET Descripcion = @Descripcion,
               Estado      = @Estado
         WHERE IdGrupo = @IdGrupo AND IdCompania = @IdCompania;
    END TRY
    BEGIN CATCH
        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), '[spIgGrupos_Update]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');
        RETURN ERROR_NUMBER();
    END CATCH

    RETURN 0;
END
GO

-- Activar / inactivar. No deja inactivar un grupo que tenga conceptos activos (devuelve 3).
CREATE OR ALTER PROCEDURE dbo.spIgGrupos_est
(
    @IdCompania int,
    @IdGrupo    int,
    @Estado     nvarchar(1)
)
AS
BEGIN
    BEGIN TRY
        IF @Estado <> 'A' AND EXISTS (SELECT 1 FROM dbo.IgConceptos
                                       WHERE IdGrupo = @IdGrupo AND IdCompania = @IdCompania AND Estado = 'A')
            RETURN 3;

        UPDATE dbo.IgGrupos
           SET Estado = @Estado
         WHERE IdGrupo = @IdGrupo AND IdCompania = @IdCompania;
    END TRY
    BEGIN CATCH
        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), 'spIgGrupos_est', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');
        RETURN ERROR_NUMBER();
    END CATCH

    RETURN 0;
END
GO

-- 4. Procedimientos de IgConceptos (misma logica que los originales + IdGrupo) ------
CREATE OR ALTER PROCEDURE dbo.spIgConceptos_list
(
    @IdCompania int
)
AS
    SELECT c.IdCompania, c.IdConcepto, c.Descripcion, c.Origen, o.DescOrigen, c.Estado,
           DescEstado = e.DescEstado,
           c.IdGrupo,
           DescGrupo = g.Descripcion
      FROM dbo.IgConceptos c
           INNER JOIN dbo.viE_estados  e ON c.Estado = e.IdEstado
           INNER JOIN dbo.viC_Origenes o ON c.Origen = o.IdOrigen
           LEFT  JOIN dbo.IgGrupos     g ON g.IdGrupo = c.IdGrupo
     WHERE c.IdCompania = @IdCompania
     ORDER BY c.Origen, c.IdConcepto;
GO

CREATE OR ALTER PROCEDURE dbo.spIgConceptos_Edit
(
    @IdCompania int,
    @IdConcepto int
)
AS
    SELECT c.IdCompania, c.IdConcepto, c.Descripcion, c.Origen, o.DescOrigen, c.Estado,
           DescEstado = e.DescEstado,
           c.IdGrupo,
           DescGrupo = g.Descripcion
      FROM dbo.IgConceptos c
           INNER JOIN dbo.viE_estados  e ON c.Estado = e.IdEstado
           INNER JOIN dbo.viC_Origenes o ON c.Origen = o.IdOrigen
           LEFT  JOIN dbo.IgGrupos     g ON g.IdGrupo = c.IdGrupo
     WHERE c.IdCompania = @IdCompania AND c.IdConcepto = @IdConcepto
     ORDER BY c.Origen, c.IdConcepto;
GO

CREATE OR ALTER PROCEDURE dbo.spIgConceptos_Insert
(
    @IdConcepto  int,
    @IdCompania  int,
    @Descripcion nvarchar(40),
    @Origen      int,
    @Estado      nchar(1),
    @IdGrupo     int = NULL
)
AS
BEGIN
    BEGIN TRY
        INSERT INTO dbo.IgConceptos
               (IdCompania, Descripcion, Origen, Estado, IdGrupo)
        VALUES (@IdCompania, @Descripcion, @Origen, @Estado, @IdGrupo);
    END TRY
    BEGIN CATCH
        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), '[spIgConceptos_Insert]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');
        RETURN @@ERROR;
    END CATCH

    RETURN 0;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgConceptos_Update
(
    @IdConcepto  int,
    @IdCompania  int,
    @Descripcion nvarchar(40),
    @Origen      int,
    @Estado      nchar(1),
    @IdGrupo     int = NULL
)
AS
BEGIN
    BEGIN TRY
        UPDATE dbo.IgConceptos
           SET Descripcion = @Descripcion,
               Origen      = @Origen,
               Estado      = @Estado,
               IdGrupo     = @IdGrupo
         WHERE IdConcepto = @IdConcepto;
    END TRY
    BEGIN CATCH
        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), '[spIgConceptos_Update]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');
        RETURN @@ERROR;
    END CATCH

    RETURN 0;
END
GO
-- spIgConceptos_est no cambia (solo activa/inactiva por IdConcepto).
