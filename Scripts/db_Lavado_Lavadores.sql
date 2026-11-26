-- ============================================================================
-- Modulo de lavado de vehiculos (WebForms, Pages\LV): mantenimiento de lavadores
--   * ServLavadores           tabla de lavadores
--   * sp_ServLavadores_list   lista todos
--   * sp_ServLavadores_edit   consulta uno por Id
--   * sp_ServLavadores_mant   crea (Id = 0) o modifica
--   * sp_ServLavadores_est    activa (A) / inactiva (I). No hay borrado fisico.
-- Ejecutar con: sqlcmd -I -b -i db_Lavado_Lavadores.sql   (idempotente)
-- ============================================================================

-- 1) Tabla --------------------------------------------------------------------
IF OBJECT_ID(N'dbo.ServLavadores', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ServLavadores
    (
        Id        int IDENTITY(1,1) NOT NULL CONSTRAINT PK_ServLavadores PRIMARY KEY,
        Nombre    nvarchar(80) NOT NULL,
        Documento nvarchar(15) NOT NULL CONSTRAINT UQ_ServLavadores_Documento UNIQUE,
        Estado    nchar(1)     NOT NULL CONSTRAINT DF_ServLavadores_Estado DEFAULT (N'A')
                               CONSTRAINT CK_ServLavadores_Estado CHECK (Estado IN (N'A', N'I'))
    );
END;
GO

-- 2) Lista --------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_ServLavadores_list
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,
           Nombre,
           Documento,
           Estado,
           CASE Estado WHEN N'A' THEN 'Activo' ELSE 'Inactivo' END AS DescEstado
      FROM dbo.ServLavadores
     ORDER BY Nombre;
END;
GO

-- 3) Consulta de un lavador ---------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_ServLavadores_edit
(
    @Id int
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,
           Nombre,
           Documento,
           Estado,
           CASE Estado WHEN N'A' THEN 'Activo' ELSE 'Inactivo' END AS DescEstado
      FROM dbo.ServLavadores
     WHERE Id = @Id;
END;
GO

-- 4) Crear / modificar. Devuelve el Id (nuevo o existente). -------------------
-- Los parametros son mas anchos que las columnas para rechazar, y no truncar,
-- los valores demasiado largos. El estado solo se cambia con sp_ServLavadores_est.
CREATE OR ALTER PROCEDURE dbo.sp_ServLavadores_mant
(
    @Id        int,
    @Nombre    nvarchar(200),
    @Documento nvarchar(50)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Nombre sin espacios sobrantes
    SET @Nombre = LTRIM(RTRIM(ISNULL(@Nombre, N'')));
    WHILE CHARINDEX(N'  ', @Nombre) > 0
        SET @Nombre = REPLACE(@Nombre, N'  ', N' ');

    -- El documento siempre es la cedula: se guarda sin guiones ni espacios
    SET @Documento = REPLACE(REPLACE(ISNULL(@Documento, N''), N'-', N''), N' ', N'');

    IF LEN(@Nombre) < 3 OR LEN(@Nombre) > 80
        THROW 50001, 'El nombre debe tener entre 3 y 80 caracteres.', 1;

    IF @Documento = N''
        THROW 50002, 'Debe indicar la cedula del lavador.', 1;

    IF LEN(@Documento) <> 11 OR @Documento COLLATE Latin1_General_BIN2 LIKE N'%[^0-9]%'
        THROW 50003, 'La cedula debe tener 11 digitos.', 1;

    IF EXISTS (SELECT 1 FROM dbo.ServLavadores WHERE Documento = @Documento AND Id <> @Id)
        THROW 50006, 'Ya existe un lavador con esa cedula.', 1;

    IF @Id > 0
    BEGIN
        UPDATE dbo.ServLavadores
           SET Nombre = @Nombre, Documento = @Documento
         WHERE Id = @Id;

        IF @@ROWCOUNT = 0
            THROW 50007, 'El lavador indicado no existe.', 1;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.ServLavadores (Nombre, Documento)
        VALUES (@Nombre, @Documento);

        SET @Id = SCOPE_IDENTITY();
    END;

    SELECT @Id AS Id;
END;
GO

-- 5) Activar / inactivar ------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_ServLavadores_est
(
    @Id     int,
    @Estado nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @Estado IS NULL OR @Estado NOT IN (N'A', N'I')
        THROW 50008, 'Estado no valido.', 1;

    UPDATE dbo.ServLavadores
       SET Estado = @Estado
     WHERE Id = @Id;

    IF @@ROWCOUNT = 0
        THROW 50007, 'El lavador indicado no existe.', 1;
END;
GO
