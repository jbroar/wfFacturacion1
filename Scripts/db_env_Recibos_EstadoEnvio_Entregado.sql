/*
============================================================================
 en_EnviosRec.aspx: al registrar el recibo de ENTREGA de un envio
 (sp_env_Recibos_Mant, alta), el envio (dbo.envFacturas) pasa a
 EstadoEnvio = 4 (Entregado, grupo Codigos 62). Si en la entrega se cobro
 algo (@Cobrado > 0, envio con pago a la entrega) tambien queda Pagado = 1.
============================================================================
*/

USE [dbAsodumiha3]
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_env_Recibos_Mant]
(
    @IdRecibo     int,
    @NumRecibo    int,
    @FecRecibo    date,
    @IdEnvioFac   int,
    @IdAgencia    int,
    @Hora         nvarchar(5),
    @Recibe       nvarchar(128),
    @Cedula       nvarchar(25),
    @TelRecibe    nvarchar(20),
    @Despacha     nvarchar(128),
    @Cobrado      decimal(18,2),
    @Comentario   nvarchar(128),
    @Estado       nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.envFacturas WHERE IdFactura = @IdEnvioFac)
        BEGIN
            RAISERROR('El envio indicado no existe.', 16, 1);
        END
        IF @IdRecibo = 0 AND EXISTS (SELECT 1 FROM dbo.envRecibos WHERE IdEnvioFac = @IdEnvioFac AND Estado = 'A')
        BEGIN
            RAISERROR('Este envio ya fue entregado previamente.', 16, 1);
        END
        IF (SELECT COUNT(1) FROM dbo.envRecibos WHERE IdRecibo = @IdRecibo) = 0
        BEGIN
            -- envRecibos.IdFactura es NOT NULL y redundante con IdEnvioFac.
            INSERT INTO dbo.envRecibos
                (NumRecibo, FecRecibo, IdEnvioFac, IdFactura, IdAgencia, Hora, Recibe, Cedula, TelRecibe, Despacha, Cobrado, Comentario, Estado)
            VALUES
                (@NumRecibo, @FecRecibo, @IdEnvioFac, @IdEnvioFac, @IdAgencia, @Hora, @Recibe, @Cedula, @TelRecibe, @Despacha, @Cobrado, @Comentario, @Estado);
            SELECT CAST(SCOPE_IDENTITY() AS int) AS IdRecibo;

            IF @Estado = 'A'
                UPDATE dbo.envFacturas
                   SET EstadoEnvio = 4,
                       Pagado = CASE WHEN ISNULL(@Cobrado, 0) > 0 THEN 1 ELSE Pagado END
                 WHERE IdFactura = @IdEnvioFac;
        END
        ELSE
        BEGIN
            UPDATE dbo.envRecibos
               SET NumRecibo = @NumRecibo
                 , FecRecibo = @FecRecibo
                 , IdEnvioFac = @IdEnvioFac
                 , IdFactura = @IdEnvioFac
                 , IdAgencia = @IdAgencia
                 , Hora = @Hora
                 , Recibe = @Recibe
                 , Cedula = @Cedula
                 , TelRecibe = @TelRecibe
                 , Despacha = @Despacha
                 , Cobrado = @Cobrado
                 , Comentario = @Comentario
                 , Estado = @Estado
             WHERE IdRecibo = @IdRecibo;
            SELECT @IdRecibo AS IdRecibo;
        END
    END TRY
    BEGIN CATCH
        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), 'sp_env_Recibos_Mant', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');
        THROW;
    END CATCH
END
GO
