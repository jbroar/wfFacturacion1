/*
============================================================================
 Estado del envio (dbo.envFacturas.EstadoEnvio)

 Usa el grupo IdMCodigo = 62 (Estado Envios) de dbo.Codigos:
   1 Espera, 2 Transito, 3 Recibido, 4 Entregado, 5 Cancelado.

   - Columna EstadoEnvio int NOT NULL, default 1 (Espera). Los envios ya
     existentes quedan en 1.
   - sp_env_Facturas_List devuelve EstadoEnvio y DescEstadoEnvio.
   - sp_env_Facturas_Mant recibe @EstadoEnvio (alta y edicion).
   - sp_env_Facturas_EstadoEnvio_Upd cambia solo el estado del envio
     (para registros que ya salieron de Espera y no se pueden modificar).
============================================================================
*/

USE [dbAsodumiha3]
GO

IF COL_LENGTH('dbo.envFacturas', 'EstadoEnvio') IS NULL
    ALTER TABLE dbo.envFacturas ADD EstadoEnvio int NOT NULL CONSTRAINT DF_envFacturas_EstadoEnvio DEFAULT (1);
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_env_Facturas_List]
(
    @IdCompania  int,
    @IdFactura   int
)
AS
BEGIN

    SELECT t.IdFactura,
           t.NumFactura,
           t.FecFactura,
           t.IdCompania,
           t.TipFactura,
           t.Importe,
           t.IdAgencia,
           po.Nombre AS DescParada,
           t.IdAgenciaDestino,
           pd.Nombre AS DescParadaDestino,
           t.QuienEnvia,
           t.Cedula,
           t.TelEnvia,
           t.QuienRecibe,
           t.TelRecibe,
           t.CedulaRecibe,
           t.Pagado,
           t.Comentario,
           t.Estado,
           e.DescEstado,
           CASE WHEN EXISTS (SELECT 1 FROM dbo.envRecibos r
                               WHERE r.IdEnvioFac = t.IdFactura
                                 AND r.Estado = 'A')
                THEN 'S' ELSE 'N' END AS Entregado,
           t.EstadoEnvio,
           ce.DescCodigo AS DescEstadoEnvio
      FROM [dbo].[envFacturas] t
           LEFT JOIN dbo.Agencias po ON po.IdAgencia = t.IdAgencia
           LEFT JOIN dbo.Agencias pd ON pd.IdAgencia = t.IdAgenciaDestino
           LEFT JOIN viE_Estados e ON t.Estado = e.IdEstado
           LEFT JOIN dbo.Codigos ce ON ce.IdMCodigo = 62 AND ce.IdCodigo = t.EstadoEnvio
     WHERE t.IdCompania = @IdCompania
       AND (@IdFactura = 0 OR t.IdFactura = @IdFactura)
     ORDER BY t.IdFactura DESC;

END;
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
    @EstadoEnvio      int
)
AS
BEGIN

    IF @IdFactura = 0
    BEGIN
        INSERT INTO [dbo].[envFacturas]
              (NumFactura, FecFactura, IdCompania, TipFactura, Importe, IdAgencia, IdAgenciaDestino,
               QuienEnvia, Cedula, QuienRecibe, Comentario, Estado, TelEnvia, TelRecibe, CedulaRecibe, Pagado, EstadoEnvio)
        VALUES (@NumFactura, @FecFactura, @IdCompania, @TipFactura, @Importe, @IdAgencia, @IdAgenciaDestino,
               @QuienEnvia, @Cedula, @QuienRecibe, @Comentario, @Estado, @TelEnvia, @TelRecibe, @CedulaRecibe, @Pagado, @EstadoEnvio);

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

CREATE OR ALTER PROCEDURE [dbo].[sp_env_Facturas_EstadoEnvio_Upd]
(
    @IdCompania  int,
    @IdFactura   int,
    @EstadoEnvio int
)
AS
BEGIN

    UPDATE dbo.envFacturas
       SET EstadoEnvio = @EstadoEnvio
     WHERE IdCompania = @IdCompania
       AND IdFactura = @IdFactura;

END;
GO
