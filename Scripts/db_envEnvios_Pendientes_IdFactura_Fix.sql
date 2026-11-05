/*
============================================================================
 Fix sp_envEnvios_Facturas_Pendientes: la version desplegada en la base
 no devolvia la columna IdFactura ni unia el destino por IdAgenciaDestino
 (mostraba la agencia origen como destino). Sin IdFactura, en_envios.aspx
 grababa envEnviosDetalle con IdFactura = 0, y el recibo de traslado salia
 sin detalle ni total. Se restaura la definicion de
 db_envEnvios_EstadoEnvio.sql.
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
