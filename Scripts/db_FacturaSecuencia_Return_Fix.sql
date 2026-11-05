-- ============================================================================
-- Corrige el numero de factura 0 en sp_ServFacturas_POS_FinalizarVenta y
-- sp_ServFacturasConsolidacion_Generar.
--
-- Causa: ambos hacen  EXEC @NumFactura = sp_FacturaSecuenciaMensual_next, pero _next entregaba
-- el numero solo en un result set (sin RETURN), asi que @NumFactura quedaba en 0. Ademas ese
-- result set salia al cliente antes del resultado propio de la factura.
--
-- Solucion:
--   * _next ahora tambien hace RETURN @Numero y acepta @SinResultado (por defecto 0, asi que
--     Class_Consultas.Secuencia y los demas llamadores que leen el result set no cambian).
--   * Los dos procedimientos de factura lo llaman con @SinResultado = 1.
-- Idempotente. Ejecutar con: sqlcmd -I -b -i db_FacturaSecuencia_Return_Fix.sql
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_FacturaSecuenciaMensual_next
(
    @IdCompania    INT,
    @Modulo        VARCHAR(30),
    @FechaFactura  DATE,
    @Usuario       NVARCHAR(256) = NULL,
    @SinResultado  BIT = 0
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @InicioTran INT = @@TRANCOUNT,
            @Anio SMALLINT = FORMAT(@FechaFactura, 'yy'),
            @Mes TINYINT = MONTH(@FechaFactura),
            @Secuencia INT,
            @Numero INT;

    BEGIN TRY

        IF @InicioTran = 0
            BEGIN TRANSACTION;

        -- Incrementar la secuencia existente
        DECLARE @NuevaSecuencia TABLE (Secuencia INT);

        UPDATE dbo.FacturaSecuenciasMensuales
           SET UltimaSecuencia = UltimaSecuencia + 1,
               FechaModifica = GETDATE(),
               UsuarioModifica = @Usuario
        OUTPUT INSERTED.UltimaSecuencia
          INTO @NuevaSecuencia
         WHERE IdCompania = @IdCompania
           AND Modulo = @Modulo
           AND Anio = @Anio
           AND Mes = @Mes;

        -- Si no existe el registro, crearlo con secuencia 1
        IF @@ROWCOUNT = 0
        BEGIN
            SET @Secuencia = 1;

            INSERT INTO dbo.FacturaSecuenciasMensuales
                (IdCompania, Modulo, Anio, Mes, UltimaSecuencia, FechaModifica, UsuarioModifica)
            VALUES
                (@IdCompania, @Modulo, @Anio, @Mes, @Secuencia, GETDATE(), @Usuario);
        END
        ELSE
        BEGIN
            SELECT TOP (1) @Secuencia = Secuencia FROM @NuevaSecuencia;
        END

        -- Validar limite
        IF @Secuencia > 9999
        BEGIN
            THROW 51001, 'No hay secuencia mensual disponible para facturas.', 1;
        END

        -- Construir numero YYMM####
        SET @Numero =
            CAST(
                CONCAT(
                    @Anio,
                    RIGHT('00' + CAST(@Mes AS VARCHAR(2)), 2),
                    RIGHT('0000' + CAST(@Secuencia AS VARCHAR(4)), 4)
                ) AS INT
            );

        IF @InicioTran = 0
            COMMIT TRANSACTION;

        IF ISNULL(@SinResultado, 0) = 0
        BEGIN
            SELECT Numero = @Numero,
                   Secuencia = @Secuencia;
        END

        RETURN @Numero;

    END TRY
    BEGIN CATCH

        IF @InicioTran = 0
           AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        INSERT INTO dbo.Mensajes
        VALUES
        (
            USER,
            GETDATE(),
            'sp_FacturaSecuenciaMensual_next',
            ERROR_PROCEDURE(),
            ERROR_PROCEDURE(),
            ERROR_NUMBER(),
            ERROR_SEVERITY(),
            ERROR_STATE(),
            ERROR_LINE(),
            ERROR_MESSAGE(),
            'A'
        );

        THROW;

    END CATCH
END;
GO

-- Los dos procedimientos que usan EXEC @NumFactura = ..._next pasan @SinResultado = 1.
DECLARE @nombres TABLE (n sysname);
INSERT @nombres VALUES (N'sp_ServFacturas_POS_FinalizarVenta'), (N'sp_ServFacturasConsolidacion_Generar');

DECLARE @n sysname, @d nvarchar(max);
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT n FROM @nombres;
OPEN c;
FETCH NEXT FROM c INTO @n;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @d = OBJECT_DEFINITION(OBJECT_ID(N'dbo.' + @n));

    IF @d IS NOT NULL
       AND @d NOT LIKE N'%@SinResultado%'
       AND @d LIKE N'%@Modulo = ''SERVICIO'',%'
    BEGIN
        SET @d = REPLACE(@d, N'@Modulo = ''SERVICIO'',', N'@Modulo = ''SERVICIO'', @SinResultado = 1,');
        SET @d = STUFF(@d, CHARINDEX(N'CREATE', @d), 6, N'CREATE OR ALTER');
        EXEC sys.sp_executesql @d;
        PRINT N'Corregido: ' + @n;
    END
    ELSE
        PRINT N'Sin cambios: ' + @n;

    FETCH NEXT FROM c INTO @n;
END
CLOSE c;
DEALLOCATE c;
GO
