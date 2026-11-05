/*
============================================================================
 Ajuste: se agrega la cedula de "quien recibe" en dbo.envFacturas (solo
 existia Cedula para quien envia; faltaba el equivalente del lado del
 receptor, tal como aparece en el ticket fisico "Ced/Rnc" de ambos lados).

 Cambios:
   1) ALTER TABLE envFacturas: nueva columna CedulaRecibe nvarchar(25) NULL
      (mismo tipo que la columna Cedula existente). Aplicado directamente
      via sqlcmd -- este script documenta el cambio, se puede re-ejecutar
      sin error (chequea si la columna ya existe).
   2) sp_env_Facturas_List / sp_env_Facturas_Pendientes: se agrega
      t.CedulaRecibe al SELECT.
   3) sp_env_Facturas_Mant: se agrega @CedulaRecibe y se persiste en el
      INSERT/UPDATE.
============================================================================
*/

USE [dbAsodumiha3]
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.envFacturas') AND name = 'CedulaRecibe')
BEGIN
    ALTER TABLE dbo.envFacturas ADD CedulaRecibe nvarchar(25) NULL;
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
           p.Nombre AS DescParada,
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
           LEFT JOIN dbo.Paradas p ON p.IdParada = t.IdParada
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
           p.Nombre AS DescParada,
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
           LEFT JOIN dbo.Paradas p ON p.IdParada = t.IdParada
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
    @IdFactura     int,
    @NumFactura    int,
    @FecFactura    datetime,
    @IdCompania    int,
    @TipFactura    int,
    @Importe       decimal(18, 2),
    @IdParada      int,
    @QuienEnvia    nvarchar(128),
    @Cedula        nvarchar(25),
    @TelEnvia      nvarchar(20),
    @QuienRecibe   nvarchar(128),
    @TelRecibe     nvarchar(20),
    @CedulaRecibe  nvarchar(25),
    @Comentario    nvarchar(256),
    @Estado        nchar(1)
)
AS
BEGIN

    IF @IdFactura = 0
    BEGIN
        INSERT INTO [dbo].[envFacturas]
              (NumFactura, FecFactura, IdCompania, TipFactura, Importe, IdParada,
               QuienEnvia, Cedula, QuienRecibe, Comentario, Estado, TelEnvia, TelRecibe, CedulaRecibe)
        VALUES (@NumFactura, @FecFactura, @IdCompania, @TipFactura, @Importe, @IdParada,
               @QuienEnvia, @Cedula, @QuienRecibe, @Comentario, @Estado, @TelEnvia, @TelRecibe, @CedulaRecibe);

        SET @IdFactura = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE [dbo].[envFacturas]
           SET NumFactura   = @NumFactura,
               FecFactura   = @FecFactura,
               TipFactura   = @TipFactura,
               Importe      = @Importe,
               IdParada     = @IdParada,
               QuienEnvia   = @QuienEnvia,
               Cedula       = @Cedula,
               TelEnvia     = @TelEnvia,
               QuienRecibe  = @QuienRecibe,
               TelRecibe    = @TelRecibe,
               CedulaRecibe = @CedulaRecibe,
               Comentario   = @Comentario,
               Estado       = @Estado
         WHERE IdCompania = @IdCompania
           AND IdFactura = @IdFactura;
    END

    SELECT @IdFactura;

END;
GO
