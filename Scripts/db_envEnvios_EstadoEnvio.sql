/*
============================================================================
 env_envios.aspx + dbo.envFacturas.EstadoEnvio (grupo Codigos 62)

   - sp_envEnvios_Facturas_Pendientes: ahora lista solo los envios de la
     agencia origen con EstadoEnvio = 1 (Espera).
   - sp_envEnvios_Facturas_Procesados (nuevo): envios de la agencia origen
     con EstadoEnvio <> 1, para identificarlos en la pantalla.
   - sp_envEnviosDetalle_Mant: al incluir una factura en un recibo de
     traslado activo (Estado = 'A') marca envFacturas.EstadoEnvio = 2
     (Transito), en la misma llamada que inserta el detalle.
============================================================================
*/

USE [dbAsodumiha3]
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_envEnvios_Facturas_Pendientes]
(
    @IdCompania int,
    @IdAgencia  int
)
AS
BEGIN

    SELECT f.IdFactura,
           f.NumFactura,
           f.FecFactura,
           f.QuienEnvia,
           f.QuienRecibe,
           f.Importe,
           f.Pagado,
           a.Nombre AS DescParadaDestino,
           f.EstadoEnvio,
           c.DescCodigo AS DescEstadoEnvio
      FROM dbo.envFacturas f
           LEFT JOIN dbo.Agencias a ON a.IdAgencia = f.IdAgenciaDestino
           LEFT JOIN dbo.Codigos c ON c.IdMCodigo = 62 AND c.IdCodigo = f.EstadoEnvio
     WHERE f.IdCompania = @IdCompania
       AND f.IdAgencia = @IdAgencia
       AND f.Estado = 'A'
       AND f.EstadoEnvio = 1
     ORDER BY f.NumFactura;

END;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_envEnvios_Facturas_Procesados]
(
    @IdCompania int,
    @IdAgencia  int
)
AS
BEGIN

    SELECT f.IdFactura,
           f.NumFactura,
           f.FecFactura,
           f.QuienEnvia,
           f.QuienRecibe,
           f.Importe,
           f.Pagado,
           a.Nombre AS DescParadaDestino,
           f.EstadoEnvio,
           c.DescCodigo AS DescEstadoEnvio
      FROM dbo.envFacturas f
           LEFT JOIN dbo.Agencias a ON a.IdAgencia = f.IdAgenciaDestino
           LEFT JOIN dbo.Codigos c ON c.IdMCodigo = 62 AND c.IdCodigo = f.EstadoEnvio
     WHERE f.IdCompania = @IdCompania
       AND f.IdAgencia = @IdAgencia
       AND f.Estado = 'A'
       AND f.EstadoEnvio <> 1
     ORDER BY f.NumFactura DESC;

END;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_envEnviosDetalle_Mant]
(
    @IdEnvio   int,
    @IdFactura int,
    @Estado    nchar(1)
)
AS
BEGIN

    IF EXISTS (SELECT 1 FROM dbo.envEnviosDetalle WHERE IdEnvio = @IdEnvio AND IdFactura = @IdFactura)
    BEGIN
        UPDATE dbo.envEnviosDetalle
           SET Estado = @Estado
         WHERE IdEnvio = @IdEnvio
           AND IdFactura = @IdFactura;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.envEnviosDetalle (IdEnvio, IdFactura, Estado)
        VALUES (@IdEnvio, @IdFactura, @Estado);
    END

    IF @Estado = 'A'
        UPDATE dbo.envFacturas
           SET EstadoEnvio = 2
         WHERE IdFactura = @IdFactura;

END;
GO
