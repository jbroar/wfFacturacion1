/*
============================================================================
 Nuevo programa en_rpt_CuadreEnvios.aspx: cierre (cuadre) de envios por
 usuario y fecha, con columnas Cobrado y Pendiente para las dos oficinas
 (ORIGEN y DESTINO).

   - envFacturas.IdUsuario / envRecibos.IdUsuario (nuevas, NULL en los
     registros anteriores): usuario que registra el envio / que entrega.
     Los registros sin usuario no aparecen en ningun cierre.
   - sp_env_Facturas_Mant y sp_env_Recibos_Mant reciben @IdUsuario (opcional,
     por defecto NULL) y lo guardan solo en el alta.
   - sp_Rpt_CuadreEnvios:
       ORIGEN  = envios que el usuario registro en la fecha.
                 Cobrado   = pagados al enviar.
                 Pendiente = por cobrar en destino (no pagados al enviar,
                             aunque luego se hayan cobrado a la entrega).
       DESTINO = entregas que el usuario hizo en la fecha.
                 Cobrado   = cobrado a la entrega (envRecibos.Cobrado).
                 Pendiente = envios recibidos en la agencia aun sin pagar
                             (saldo de la oficina; no depende del usuario
                             ni de la fecha).
============================================================================
*/

USE [dbAsodumiha3]
GO

IF COL_LENGTH('dbo.envFacturas', 'IdUsuario') IS NULL
    ALTER TABLE dbo.envFacturas ADD IdUsuario int NULL;
GO
IF COL_LENGTH('dbo.envRecibos', 'IdUsuario') IS NULL
    ALTER TABLE dbo.envRecibos ADD IdUsuario int NULL;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_env_Facturas_Mant]
(
    @IdFactura        int,
    @NumFactura       int,
    @FecFactura       datetime,
    @IdCompania       int,
    @TipFactura       int,
    @Importe          decimal(18, 2),
    @IdAgencia        int,
    @IdAgenciaDestino int,
    @QuienEnvia       nvarchar(128),
    @Cedula           nvarchar(25),
    @TelEnvia         nvarchar(20),
    @QuienRecibe      nvarchar(128),
    @TelRecibe        nvarchar(20),
    @CedulaRecibe     nvarchar(25),
    @Pagado           bit,
    @Comentario       nvarchar(256),
    @Estado           nchar(1),
    @EstadoEnvio      int,
    @IdUsuario        int = NULL
)
AS
BEGIN
    IF @IdFactura = 0
    BEGIN
        INSERT INTO [dbo].[envFacturas]
              (NumFactura, FecFactura, IdCompania, TipFactura, Importe, IdAgencia, IdAgenciaDestino,
               QuienEnvia, Cedula, QuienRecibe, Comentario, Estado, TelEnvia, TelRecibe, CedulaRecibe, Pagado, EstadoEnvio, IdUsuario)
        VALUES (@NumFactura, @FecFactura, @IdCompania, @TipFactura, @Importe, @IdAgencia, @IdAgenciaDestino,
               @QuienEnvia, @Cedula, @QuienRecibe, @Comentario, @Estado, @TelEnvia, @TelRecibe, @CedulaRecibe, @Pagado, @EstadoEnvio, @IdUsuario);
        SET @IdFactura = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE [dbo].[envFacturas]
           SET NumFactura       = @NumFactura,
               FecFactura       = @FecFactura,
               TipFactura       = @TipFactura,
               Importe          = @Importe,
               IdAgencia        = @IdAgencia,
               IdAgenciaDestino = @IdAgenciaDestino,
               QuienEnvia       = @QuienEnvia,
               Cedula           = @Cedula,
               TelEnvia         = @TelEnvia,
               QuienRecibe      = @QuienRecibe,
               TelRecibe        = @TelRecibe,
               CedulaRecibe     = @CedulaRecibe,
               Pagado           = @Pagado,
               Comentario       = @Comentario,
               Estado           = @Estado,
               EstadoEnvio      = @EstadoEnvio
         WHERE IdCompania = @IdCompania
           AND IdFactura = @IdFactura;
    END
    SELECT @IdFactura;
END;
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
    @Estado       nchar(1),
    @IdUsuario    int = NULL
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
                (NumRecibo, FecRecibo, IdEnvioFac, IdFactura, IdAgencia, Hora, Recibe, Cedula, TelRecibe, Despacha, Cobrado, Comentario, Estado, IdUsuario)
            VALUES
                (@NumRecibo, @FecRecibo, @IdEnvioFac, @IdEnvioFac, @IdAgencia, @Hora, @Recibe, @Cedula, @TelRecibe, @Despacha, @Cobrado, @Comentario, @Estado, @IdUsuario);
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

CREATE OR ALTER PROCEDURE [dbo].[sp_Rpt_CuadreEnvios]
(
    @IdCompania int,
    @Fecha      date,
    @IdUsuario  int,
    @IdAgencia  int
)
AS
BEGIN
    SET NOCOUNT ON;

    -- ORIGEN: envios registrados por el usuario en la fecha.
    SELECT 'ORIGEN' AS Oficina,
           'REGISTRADO' AS Concepto,
           f.IdFactura,
           f.NumFactura,
           CAST(f.FecFactura AS date) AS Fecha,
           f.QuienEnvia,
           f.QuienRecibe,
           f.Importe,
           CASE WHEN f.Pagado = 1 AND pe.CobradoEntrega = 0 THEN f.Importe ELSE 0 END AS Cobrado,
           CASE WHEN f.Pagado = 1 AND pe.CobradoEntrega = 0 THEN 0 ELSE f.Importe END AS Pendiente
      FROM dbo.envFacturas f
           CROSS APPLY (SELECT CASE WHEN EXISTS (SELECT 1 FROM dbo.envRecibos r
                                                  WHERE r.IdEnvioFac = f.IdFactura
                                                    AND r.Estado = 'A'
                                                    AND ISNULL(r.Cobrado, 0) > 0)
                                    THEN 1 ELSE 0 END AS CobradoEntrega) pe
     WHERE f.IdCompania = @IdCompania
       AND f.Estado = 'A'
       AND f.IdUsuario = @IdUsuario
       AND CAST(f.FecFactura AS date) = @Fecha

    UNION ALL

    -- DESTINO: entregas que el usuario hizo en la fecha.
    SELECT 'DESTINO', 'ENTREGADO',
           f.IdFactura, f.NumFactura, CAST(f.FecFactura AS date),
           f.QuienEnvia, f.QuienRecibe, f.Importe,
           ISNULL(r.Cobrado, 0), 0
      FROM dbo.envRecibos r
           INNER JOIN dbo.envFacturas f ON f.IdFactura = r.IdEnvioFac
     WHERE f.IdCompania = @IdCompania
       AND r.Estado = 'A'
       AND r.IdUsuario = @IdUsuario
       AND f.IdAgenciaDestino = @IdAgencia
       AND r.FecRecibo = @Fecha

    UNION ALL

    -- DESTINO: envios recibidos en la agencia que aun no se han pagado.
    SELECT 'DESTINO', 'PENDIENTE DE COBRO',
           f.IdFactura, f.NumFactura, CAST(f.FecFactura AS date),
           f.QuienEnvia, f.QuienRecibe, f.Importe,
           0, f.Importe
      FROM dbo.envFacturas f
     WHERE f.IdCompania = @IdCompania
       AND f.Estado = 'A'
       AND f.IdAgenciaDestino = @IdAgencia
       AND f.EstadoEnvio = 3
       AND f.Pagado = 0

    ORDER BY 1, 2, 4;
END;
GO
