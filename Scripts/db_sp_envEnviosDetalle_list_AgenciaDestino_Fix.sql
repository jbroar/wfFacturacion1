/*
============================================================================
 en_envios.aspx: el recibo de traslado debe especificar la agencia ORIGEN
 (envEnvios.IdAgencia, ya devuelta por sp_envEnvios_edit) y la agencia
 DESTINO. El destino vive por factura (envFacturas.IdAgenciaDestino), asi
 que sp_envEnviosDetalle_list ahora devuelve IdAgenciaDestino y
 DescAgenciaDestino para que el recibo lo muestre.
============================================================================
*/

USE [dbAsodumiha3]
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_envEnviosDetalle_list]
(
    @IdEnvio int
)
AS
BEGIN

    SELECT d.IdEnvio,
           d.IdFactura,
           f.NumFactura,
           f.QuienRecibe,
           f.Importe,
           f.Pagado,
           d.Estado,
           f.IdAgenciaDestino,
           ad.Nombre AS DescAgenciaDestino
      FROM dbo.envEnviosDetalle d
           INNER JOIN dbo.envFacturas f ON f.IdFactura = d.IdFactura
           LEFT JOIN dbo.Agencias ad ON ad.IdAgencia = f.IdAgenciaDestino
     WHERE d.IdEnvio = @IdEnvio
       AND d.Estado = 'A'
     ORDER BY f.NumFactura;

END;
GO
