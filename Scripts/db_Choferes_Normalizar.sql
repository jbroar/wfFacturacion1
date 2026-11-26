-- ============================================================================
-- Registro de choferes (Pages\FC\fc_Choferes): normalizacion
--   1) Los choferes activos quedan con sangre A+ y "Licencia profesional de choferes"
--   2) Se desactiva la opcion "Tipo Licencia" de la lista de tipos
--   3) sp_Choferes_Mant  valida, devuelve el IdChofer y reporta los errores
--   4) sp_Choferes_est   al activar completa sangre y tipo si no son validos
-- Codigos: IdMCodigo 60 = tipo de sangre (1 = A+); 61 = tipo de licencia (6 = profesional)
-- Ejecutar con: sqlcmd -I -b -i db_Choferes_Normalizar.sql   (idempotente)
--
-- OJO: sp_ActualizarChoferesNew borra y recarga los choferes con codigos 9.
-- ============================================================================
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

UPDATE dbo.Choferes
   SET IdSangre = 1, IdCategoria = 6
 WHERE Estado = N'A'
   AND (IdSangre <> 1 OR IdCategoria <> 6);
PRINT CONCAT('Choferes activos normalizados: ', @@ROWCOUNT);

UPDATE dbo.Codigos
   SET Estado = N'I'
 WHERE IdMCodigo = 61 AND IdCodigo = 0 AND Estado <> N'I';
PRINT CONCAT('Opcion "Tipo Licencia" desactivada: ', @@ROWCOUNT);

COMMIT TRANSACTION;
GO

-- Crea (@IdChofer = 0, o un codigo que no existe) o modifica un chofer.
-- La fecha 2999-12-31 significa "sin dato". Devuelve el IdChofer.
CREATE OR ALTER PROCEDURE dbo.sp_Choferes_Mant
(
    @IdChofer       int,
    @Apodo          nvarchar(40),
    @IdCompania     int,
    @Cedula         nvarchar(15),
    @Nombre         nvarchar(40),
    @IdSangre       int,
    @FecNacimiento  date,
    @IdCategoria    int,
    @Licencia_FE    date,
    @Licencia_FV    date,
    @Licencia_PE    date,
    @Licencia_RE    nvarchar(50),
    @Salud          nvarchar(128),
    @Direccion      nvarchar(80),
    @Telefono       nvarchar(15),
    @Celular        nvarchar(15),
    @Correo         nvarchar(50),
    @Estado         nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @SinFecha date = '29991231';

    SET @Apodo  = LTRIM(RTRIM(ISNULL(@Apodo, N'')));
    SET @Nombre = LTRIM(RTRIM(ISNULL(@Nombre, N'')));
    SET @Cedula = REPLACE(REPLACE(ISNULL(@Cedula, N''), N'-', N''), N' ', N'');
    SET @Licencia_FE = ISNULL(@Licencia_FE, @SinFecha);
    SET @Licencia_FV = ISNULL(@Licencia_FV, @SinFecha);
    SET @Licencia_PE = ISNULL(@Licencia_PE, @SinFecha);

    IF @Apodo = N''
        THROW 50001, 'Debe indicar el apodo del chofer.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Choferes
                WHERE IdCompania = @IdCompania AND Apodo = @Apodo AND IdChofer <> @IdChofer)
        THROW 50002, 'Ya existe un chofer con ese apodo.', 1;

    IF @Nombre = N''
        THROW 50003, 'Debe indicar el nombre del chofer.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Codigos
                    WHERE IdMCodigo = 60 AND IdCodigo = @IdSangre AND IdCodigo > 0 AND Estado = N'A')
        THROW 50004, 'Debe seleccionar el tipo de sangre.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Codigos
                    WHERE IdMCodigo = 61 AND IdCodigo = @IdCategoria AND IdCodigo > 0 AND Estado = N'A')
        THROW 50005, 'Debe seleccionar el tipo de licencia.', 1;

    IF @Cedula <> N'' AND (LEN(@Cedula) <> 11 OR @Cedula COLLATE Latin1_General_BIN2 LIKE N'%[^0-9]%')
        THROW 50006, 'La cedula debe tener 11 digitos.', 1;

    IF @Licencia_FE <> @SinFecha AND @Licencia_FV <> @SinFecha AND @Licencia_FV < @Licencia_FE
        THROW 50007, 'El vencimiento de la licencia no puede ser anterior a la emision.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Choferes WHERE IdChofer = @IdChofer AND IdCompania <> @IdCompania)
        THROW 50008, 'El chofer pertenece a otra compania.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Choferes WHERE IdChofer = @IdChofer)
        BEGIN
            INSERT INTO dbo.Choferes
                   (Apodo, IdCompania, Cedula, Nombre, IdSangre, FecNacimiento,
                    IdCategoria, Licencia_FE, Licencia_FV, Licencia_PE, Licencia_RE,
                    Salud, Direccion, Telefono, Celular, Correo, Estado)
            VALUES (@Apodo, @IdCompania, @Cedula, @Nombre, @IdSangre, @FecNacimiento,
                    @IdCategoria, @Licencia_FE, @Licencia_FV, @Licencia_PE, @Licencia_RE,
                    @Salud, @Direccion, @Telefono, @Celular, @Correo, @Estado);

            SET @IdChofer = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            UPDATE dbo.Choferes
               SET Apodo         = @Apodo,
                   Cedula        = @Cedula,
                   Nombre        = @Nombre,
                   IdSangre      = @IdSangre,
                   FecNacimiento = @FecNacimiento,
                   IdCategoria   = @IdCategoria,
                   Licencia_FE   = @Licencia_FE,
                   Licencia_FV   = @Licencia_FV,
                   Licencia_PE   = @Licencia_PE,
                   Licencia_RE   = @Licencia_RE,
                   Salud         = @Salud,
                   Direccion     = @Direccion,
                   Telefono      = @Telefono,
                   Celular       = @Celular,
                   Correo        = @Correo,
                   Estado        = @Estado
             WHERE IdChofer   = @IdChofer
               AND IdCompania = @IdCompania;
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), 'sp_Choferes_Mant', ERROR_PROCEDURE(), ERROR_PROCEDURE(),
                ERROR_NUMBER(), ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');
        THROW;
    END CATCH;

    SELECT @IdChofer AS IdChofer;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Choferes_est
(
    @IdCompania int,
    @IdChofer   int,
    @pEstado    char(1)
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @pEstado IS NULL OR @pEstado NOT IN ('A', 'I')
        THROW 50009, 'Estado no valido.', 1;

    UPDATE c
       SET Estado      = @pEstado,
           IdSangre    = CASE WHEN @pEstado = 'A' AND NOT EXISTS
                                   (SELECT 1 FROM dbo.Codigos k WHERE k.IdMCodigo = 60 AND k.IdCodigo = c.IdSangre AND k.IdCodigo > 0)
                              THEN 1 ELSE c.IdSangre END,
           IdCategoria = CASE WHEN @pEstado = 'A' AND NOT EXISTS
                                   (SELECT 1 FROM dbo.Codigos k WHERE k.IdMCodigo = 61 AND k.IdCodigo = c.IdCategoria AND k.IdCodigo > 0)
                              THEN 6 ELSE c.IdCategoria END
      FROM dbo.Choferes c
     WHERE c.IdCompania = @IdCompania
       AND c.IdChofer   = @IdChofer;

    IF @@ROWCOUNT = 0
        THROW 50010, 'El chofer indicado no existe.', 1;
END;
GO
