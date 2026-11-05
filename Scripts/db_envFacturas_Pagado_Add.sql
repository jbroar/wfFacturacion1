/*
============================================================================
 Ajuste: se agrega dbo.envFacturas.Pagado (bit, NOT NULL, default 0) para
 indicar si quien envia ya pago el envio al momento de registrarlo. En
 en_EnviosFac.aspx se marca con un checkbox; en el recibo impreso
 (Class_POSPrint.GenerarEnvioHtml / PrintEnvio) se muestra "PAGADO" o
 "PENDIENTE" segun este valor.

 Cambios:
   1) ALTER TABLE envFacturas: nueva columna Pagado bit NOT NULL DEFAULT(0).
      Aplicado directamente via sqlcmd -- este script documenta el cambio,
      se puede re-ejecutar sin error (chequea si la columna ya existe).
   2) sp_env_Facturas_List / sp_env_Facturas_Pendientes: se agrega t.Pagado
      al SELECT.
   3) sp_env_Facturas_Mant: se agrega @Pagado y se persiste en el
      INSERT/UPDATE.
============================================================================
*/

USE [dbAsodumiha3]
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.envFacturas') AND name = 'Pagado')
BEGIN
    ALTER TABLE dbo.envFacturas ADD Pagado bit NOT NULL DEFAULT(0);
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
                THEN 'S' ELSE 'N' END AS Entregado
      FROM [dbo].[envFacturas] t
           LEFT JOIN dbo.Agencias po ON po.IdAgencia = t.IdAgencia
           LEFT JOIN dbo.Agencias pd ON pd.IdAgencia = t.IdAgenciaDestino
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
           'N' AS Entregado
      FROM [dbo].[envFacturas] t
           LEFT JOIN dbo.Agencias po ON po.IdAgencia = t.IdAgencia
           LEFT JOIN dbo.Agencias pd ON pd.IdAgencia = t.IdAgenciaDestino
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
    @Estado           nchar(1)
)
AS
BEGIN

    IF @IdFactura = 0
    BEGIN
        INSERT INTO [dbo].[envFacturas]
              (NumFactura, FecFactura, IdCompania, TipFactura, Importe, IdAgencia, IdAgenciaDestino,
               QuienEnvia, Cedula, QuienRecibe, Comentario, Estado, TelEnvia, TelRecibe, CedulaRecibe, Pagado)
        VALUES (@NumFactura, @FecFactura, @IdCompania, @TipFactura, @Importe, @IdAgencia, @IdAgenciaDestino,
               @QuienEnvia, @Cedula, @QuienRecibe, @Comentario, @Estado, @TelEnvia, @TelRecibe, @CedulaRecibe, @Pagado);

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
               Estado           = @Estado
         WHERE IdCompania = @IdCompania
           AND IdFactura = @IdFactura;
    END

    SELECT @IdFactura;

END;
GO
