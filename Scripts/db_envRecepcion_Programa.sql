/*
============================================================================
 Nuevo programa en_recepcion.aspx: la agencia DESTINO valida los envios que
 vienen en transito (recibos de traslado dbo.envEnvios).

 El destino no vive en envEnvios sino por factura
 (envFacturas.IdAgenciaDestino), asi que un traslado aparece en la lista de
 una agencia si tiene al menos una factura con destino a esa agencia y con
 EstadoEnvio = 2 (Transito, grupo Codigos 62). Al grabar, esas facturas
 pasan a EstadoEnvio = 3 (Recibido) y quedan disponibles para la entrega
 (en_EnviosRec.aspx).

   - sp_envRecepcion_Envios_List    Traslados en transito hacia la agencia,
                                     orden descendente.
   - sp_envRecepcion_Detalle_List   Facturas en transito de un traslado con
                                     destino a la agencia.
   - sp_envRecepcion_Recibir        Marca esas facturas como Recibido.
============================================================================
*/

USE [dbAsodumiha3]
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_envRecepcion_Envios_List]
(
    @IdCompania int,
    @IdAgencia  int
)
AS
BEGIN

    SELECT e.IdEnvio,
           e.NumEnvio,
           e.Fecha,
           e.IdFicha,
           c.Apodo,
           e.IdAgencia,
           ao.Nombre AS DescAgenciaOrigen,
           COUNT(f.IdFactura) AS Cantidad,
           SUM(f.Importe)     AS Importe
      FROM dbo.envEnvios e
           INNER JOIN dbo.envEnviosDetalle d ON d.IdEnvio = e.IdEnvio AND d.Estado = 'A'
           INNER JOIN dbo.envFacturas f ON f.IdFactura = d.IdFactura
           LEFT JOIN dbo.Choferes c ON c.IdChofer = e.IdChofer AND c.IdCompania = e.IdCompania
           LEFT JOIN dbo.Agencias ao ON ao.IdAgencia = e.IdAgencia
     WHERE e.IdCompania = @IdCompania
       AND e.Estado = 'A'
       AND f.IdAgenciaDestino = @IdAgencia
       AND f.EstadoEnvio = 2
     GROUP BY e.IdEnvio, e.NumEnvio, e.Fecha, e.IdFicha, c.Apodo, e.IdAgencia, ao.Nombre
     ORDER BY e.IdEnvio DESC;

END;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_envRecepcion_Detalle_List]
(
    @IdEnvio   int,
    @IdAgencia int
)
AS
BEGIN

    SELECT d.IdEnvio,
           f.IdFactura,
           f.NumFactura,
           f.FecFactura,
           f.QuienEnvia,
           f.QuienRecibe,
           f.Importe,
           f.Pagado
      FROM dbo.envEnviosDetalle d
           INNER JOIN dbo.envFacturas f ON f.IdFactura = d.IdFactura
     WHERE d.IdEnvio = @IdEnvio
       AND d.Estado = 'A'
       AND f.IdAgenciaDestino = @IdAgencia
       AND f.EstadoEnvio = 2
     ORDER BY f.NumFactura;

END;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_envRecepcion_Recibir]
(
    @IdEnvio   int,
    @IdAgencia int
)
AS
BEGIN

    UPDATE f
       SET f.EstadoEnvio = 3
      FROM dbo.envFacturas f
           INNER JOIN dbo.envEnviosDetalle d ON d.IdFactura = f.IdFactura AND d.Estado = 'A'
     WHERE d.IdEnvio = @IdEnvio
       AND f.IdAgenciaDestino = @IdAgencia
       AND f.EstadoEnvio = 2;

    SELECT @@ROWCOUNT;

END;
GO
