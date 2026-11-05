/*
============================================================================
 Nuevo programa env_envios.aspx: recibo de TRASLADO que agrupa varios
 envios (dbo.envFacturas) de la agencia ORIGEN del usuario en sesion
 (Class_Seccion.IdAgencia) para que viajen juntos en una ficha/chofer.

   dbo.envEnvios        = cabecera del recibo de traslado
                           (Fecha, IdFicha, IdChofer, Importe, PagoChofer,
                           IdAgencia = agencia origen, Estado)
   dbo.envEnviosDetalle = las facturas (envFacturas) incluidas en ese recibo

 Ambas tablas ya existian en la base (creadas por el usuario, sin stored
 procedures ni codigo que las usara todavia). Este script agrega los
 procedures necesarios para el programa:

   - sp_envEnvios_Facturas_Pendientes  Lista de envios de la agencia origen
                                        que aun no estan en un recibo de
                                        traslado activo (para el checklist).
   - sp_envEnvios_Mant                 Alta/edicion de la cabecera.
   - sp_envEnviosDetalle_Mant          Alta/edicion de una linea de detalle.
   - sp_envEnvios_edit                 Cabecera + joins (Ficha/Chofer/
                                        Agencia) para mostrar/imprimir.
   - sp_envEnviosDetalle_list          Detalle + join a envFacturas
                                        (NumFactura, QuienRecibe, Importe,
                                        Pagado) para el recibo impreso.
============================================================================
*/

USE [dbAsodumiha3]
GO

-- ============================================================================
-- sp_envEnvios_Facturas_Pendientes
-- ============================================================================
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
           a.Nombre AS DescParadaDestino
      FROM dbo.envFacturas f
           LEFT JOIN dbo.Agencias a ON a.IdAgencia = f.IdAgenciaDestino
     WHERE f.IdCompania = @IdCompania
       AND f.IdAgencia = @IdAgencia
       AND f.Estado = 'A'
       AND NOT EXISTS (
                SELECT 1
                  FROM dbo.envEnviosDetalle ed
                  INNER JOIN dbo.envEnvios e ON e.IdEnvio = ed.IdEnvio
                 WHERE ed.IdFactura = f.IdFactura
                   AND ed.Estado = 'A'
                   AND e.Estado = 'A'
           )
     ORDER BY f.NumFactura;

END;
GO

-- ============================================================================
-- sp_envEnvios_Mant
--   @IdEnvio = 0  -> INSERT (retorna el IdEnvio generado)
--   @IdEnvio <> 0 -> UPDATE (retorna el mismo IdEnvio)
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_envEnvios_Mant]
(
    @IdEnvio    int,
    @Fecha      datetime,
    @IdCompania int,
    @IdFicha    nchar(6),
    @IdChofer   int,
    @Importe    decimal(18,2),
    @PagoChofer decimal(18,2),
    @IdAgencia  int,
    @Estado     nchar(1)
)
AS
BEGIN

    IF @IdEnvio = 0
    BEGIN
        INSERT INTO dbo.envEnvios
              (Fecha, IdCompania, IdFicha, IdChofer, Importe, PagoChofer, IdAgencia, Estado)
        VALUES (@Fecha, @IdCompania, @IdFicha, @IdChofer, @Importe, @PagoChofer, @IdAgencia, @Estado);

        SET @IdEnvio = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE dbo.envEnvios
           SET Fecha      = @Fecha,
               IdFicha    = @IdFicha,
               IdChofer   = @IdChofer,
               Importe    = @Importe,
               PagoChofer = @PagoChofer,
               IdAgencia  = @IdAgencia,
               Estado     = @Estado
         WHERE IdEnvio = @IdEnvio
           AND IdCompania = @IdCompania;
    END

    SELECT @IdEnvio;

END;
GO

-- ============================================================================
-- sp_envEnviosDetalle_Mant (upsert: la PK es compuesta IdEnvio+IdFactura)
-- ============================================================================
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

END;
GO

-- ============================================================================
-- sp_envEnvios_edit
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_envEnvios_edit]
(
    @IdCompania int,
    @IdEnvio    int
)
AS
BEGIN

    SELECT e.IdEnvio,
           e.Fecha,
           e.IdCompania,
           e.IdFicha,
           e.IdChofer,
           c.Apodo,
           e.Importe,
           e.PagoChofer,
           e.IdAgencia,
           a.Nombre AS DescAgencia,
           e.Estado,
           ee.DescEstado
      FROM dbo.envEnvios e
           LEFT JOIN dbo.Choferes c ON c.IdChofer = e.IdChofer AND c.IdCompania = e.IdCompania
           LEFT JOIN dbo.Agencias a ON a.IdAgencia = e.IdAgencia
           LEFT JOIN viE_Estados ee ON e.Estado = ee.IdEstado
     WHERE e.IdCompania = @IdCompania
       AND e.IdEnvio = @IdEnvio;

END;
GO

-- ============================================================================
-- sp_envEnviosDetalle_list
-- ============================================================================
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
           d.Estado
      FROM dbo.envEnviosDetalle d
           INNER JOIN dbo.envFacturas f ON f.IdFactura = d.IdFactura
     WHERE d.IdEnvio = @IdEnvio
       AND d.Estado = 'A'
     ORDER BY f.NumFactura;

END;
GO
