/*
============================================================================
 Ajuste: dbo.envFacturas.IdParada pasa a significar la PARADA ORIGEN (de
 donde sale el envio). Se agrega IdParadaDestino: la parada donde se
 recibira/entregara el envio.

 Cambios:
   1) ALTER TABLE envFacturas: nueva columna IdParadaDestino int NULL.
      Aplicado directamente via sqlcmd -- este script documenta el cambio,
      se puede re-ejecutar sin error (chequea si la columna ya existe).
   2) sp_env_Facturas_List / sp_env_Facturas_Pendientes: se agrega
      t.IdParadaDestino y el join contra Paradas para traer
      DescParadaDestino (ademas de DescParada, que ahora es explicitamente
      la parada de origen).
   3) sp_env_Facturas_Mant: se agrega @IdParadaDestino y se persiste en el
      INSERT/UPDATE.
============================================================================
*/

USE [dbAsodumiha3]
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.envFacturas') AND name = 'IdParadaDestino')
BEGIN
    ALTER TABLE dbo.envFacturas ADD IdParadaDestino int NULL;
END
GO

-- ============================================================================
-- sp_env_Facturas_List
-- ============================================================================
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
           t.IdParada,
           po.Nombre AS DescParada,
           t.IdParadaDestino,
           pd.Nombre AS DescParadaDestino,
           t.QuienEnvia,
           t.Cedula,
           t.TelEnvia,
           t.QuienRecibe,
           t.TelRecibe,
           t.CedulaRecibe,
           t.Comentario,
           t.Estado,
           e.DescEstado,
           CASE WHEN EXISTS (SELECT 1 FROM dbo.envRecibos r
                               WHERE r.IdEnvioFac = t.IdFactura
                                 AND r.Estado = 'A')
                THEN 'S' ELSE 'N' END AS Entregado
      FROM [dbo].[envFacturas] t
           LEFT JOIN dbo.Paradas po ON po.IdParada = t.IdParada
           LEFT JOIN dbo.Paradas pd ON pd.IdParada = t.IdParadaDestino
           LEFT JOIN viE_Estados e ON t.Estado = e.IdEstado
     WHERE t.IdCompania = @IdCompania
       AND (@IdFactura = 0 OR t.IdFactura = @IdFactura)
     ORDER BY t.IdFactura DESC;

END;
GO

-- ============================================================================
-- sp_env_Facturas_Pendientes
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_env_Facturas_Pendientes]
(
    @IdCompania  int
)
AS
BEGIN

    SELECT t.IdFactura,
           t.NumFactura,
           t.FecFactura,
           t.IdCompania,
           t.TipFactura,
           t.Importe,
           t.IdParada,
           po.Nombre AS DescParada,
           t.IdParadaDestino,
           pd.Nombre AS DescParadaDestino,
           t.QuienEnvia,
           t.Cedula,
           t.TelEnvia,
           t.QuienRecibe,
           t.TelRecibe,
           t.CedulaRecibe,
           t.Comentario,
           t.Estado,
           e.DescEstado,
           'N' AS Entregado
      FROM [dbo].[envFacturas] t
           LEFT JOIN dbo.Paradas po ON po.IdParada = t.IdParada
           LEFT JOIN dbo.Paradas pd ON pd.IdParada = t.IdParadaDestino
           LEFT JOIN viE_Estados e ON t.Estado = e.IdEstado
     WHERE t.IdCompania = @IdCompania
       AND t.Estado = 'A'
       AND NOT EXISTS (SELECT 1 FROM dbo.envRecibos r
                         WHERE r.IdEnvioFac = t.IdFactura
                           AND r.Estado = 'A')
     ORDER BY t.IdFactura DESC;

END;
GO

-- ============================================================================
-- sp_env_Facturas_Mant
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_env_Facturas_Mant]
(
    @IdFactura        int,
    @NumFactura       int,
    @FecFactura       datetime,
    @IdCompania       int,
    @TipFactura       int,
    @Importe          decimal(18, 2),
    @IdParada         int,
    @IdParadaDestino  int,
    @QuienEnvia       nvarchar(128),
    @Cedula           nvarchar(25),
    @TelEnvia         nvarchar(20),
    @QuienRecibe      nvarchar(128),
    @TelRecibe        nvarchar(20),
    @CedulaRecibe     nvarchar(25),
    @Comentario       nvarchar(256),
    @Estado           nchar(1)
)
AS
BEGIN

    IF @IdFactura = 0
    BEGIN
        INSERT INTO [dbo].[envFacturas]
              (NumFactura, FecFactura, IdCompania, TipFactura, Importe, IdParada, IdParadaDestino,
               QuienEnvia, Cedula, QuienRecibe, Comentario, Estado, TelEnvia, TelRecibe, CedulaRecibe)
        VALUES (@NumFactura, @FecFactura, @IdCompania, @TipFactura, @Importe, @IdParada, @IdParadaDestino,
               @QuienEnvia, @Cedula, @QuienRecibe, @Comentario, @Estado, @TelEnvia, @TelRecibe, @CedulaRecibe);

        SET @IdFactura = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE [dbo].[envFacturas]
           SET NumFactura      = @NumFactura,
               FecFactura      = @FecFactura,
               TipFactura      = @TipFactura,
               Importe         = @Importe,
               IdParada        = @IdParada,
               IdParadaDestino = @IdParadaDestino,
               QuienEnvia      = @QuienEnvia,
               Cedula          = @Cedula,
               TelEnvia        = @TelEnvia,
               QuienRecibe     = @QuienRecibe,
               TelRecibe       = @TelRecibe,
               CedulaRecibe    = @CedulaRecibe,
               Comentario      = @Comentario,
               Estado          = @Estado
         WHERE IdCompania = @IdCompania
           AND IdFactura = @IdFactura;
    END

    SELECT @IdFactura;

END;
GO
