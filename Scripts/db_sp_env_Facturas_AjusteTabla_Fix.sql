/*
============================================================================
 Ajuste: dbo.envFacturas fue modificada -- ya NO tiene las columnas
         IdFicha, IdChofer, PagoChofer, Hora (ver CREATE TABLE compartido
         por el usuario). El envio de factura dejo de asociarse a una
         Ficha/Chofer/PagoChofer/Hora propios.

 Se actualizan los stored procedures que leen/escriben dbo.envFacturas para
 que coincidan con la estructura nueva:

    IdFactura, NumFactura, FecFactura, IdCompania, TipFactura, Importe,
    IdParada, QuienEnvia, Cedula, QuienRecibe, Comentario, Estado,
    TelEnvia, TelRecibe

 Se ajustan:
   - sp_env_Facturas_List        (usada por en_EnviosFac.aspx.vb / en_EnviosRec.aspx.vb)
   - sp_env_Facturas_Pendientes  (usada por en_EnviosRec.aspx.vb)
   - sp_env_Facturas_Mant        (usada por en_EnviosFac.aspx.vb)
   - sp_env_Facturas_Est         (usada por en_EnviosFac.aspx.vb)

 IMPORTANTE: No se tuvo acceso al cuerpo actual de estos procedures en la
 base de datos (no estan versionados en este repositorio), asi que este
 script fue reconstruido a partir del uso real en el codigo .vb (nombres y
 orden de parametros) y del patron de otros procedures de este proyecto
 (join contra viE_Estados para DescEstado, etc.). Revisar y probar en un
 ambiente de prueba antes de correrlo contra produccion, y comparar contra
 el cuerpo real de cada procedure si se puede obtener (sp_helptext).
============================================================================
*/

USE [dbAsodumiha3]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================================
-- sp_env_Facturas_List
--   @IdFactura = 0  -> lista completa de envios de la compania
--   @IdFactura <> 0 -> el envio puntual (usado para editar / pre-cargar recibo)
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
--   Envios activos que aun no tienen un recibo de entrega activo.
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
--   @IdFactura = 0 -> INSERT (retorna el IdFactura generado)
--   @IdFactura <> 0 -> UPDATE (retorna el mismo IdFactura)
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_env_Facturas_Mant]
(
    @IdFactura    int,
    @NumFactura   int,
    @FecFactura   datetime,
    @IdCompania   int,
    @TipFactura   int,
    @Importe      decimal(18, 2),
    @IdParada     int,
    @QuienEnvia   nvarchar(128),
    @Cedula       nvarchar(25),
    @TelEnvia     nvarchar(20),
    @QuienRecibe  nvarchar(128),
    @TelRecibe    nvarchar(20),
    @Comentario   nvarchar(256),
    @Estado       nchar(1)
)
AS
BEGIN

    IF @IdFactura = 0
    BEGIN
        INSERT INTO [dbo].[envFacturas]
              (NumFactura, FecFactura, IdCompania, TipFactura, Importe, IdParada,
               QuienEnvia, Cedula, QuienRecibe, Comentario, Estado, TelEnvia, TelRecibe)
        VALUES (@NumFactura, @FecFactura, @IdCompania, @TipFactura, @Importe, @IdParada,
               @QuienEnvia, @Cedula, @QuienRecibe, @Comentario, @Estado, @TelEnvia, @TelRecibe);

        SET @IdFactura = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE [dbo].[envFacturas]
           SET NumFactura  = @NumFactura,
               FecFactura  = @FecFactura,
               TipFactura  = @TipFactura,
               Importe     = @Importe,
               IdParada    = @IdParada,
               QuienEnvia  = @QuienEnvia,
               Cedula      = @Cedula,
               TelEnvia    = @TelEnvia,
               QuienRecibe = @QuienRecibe,
               TelRecibe   = @TelRecibe,
               Comentario  = @Comentario,
               Estado      = @Estado
         WHERE IdCompania = @IdCompania
           AND IdFactura = @IdFactura;
    END

    SELECT @IdFactura;

END;
GO

-- ============================================================================
-- sp_env_Facturas_Est
--   Activa / Inactiva un envio.
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_env_Facturas_Est]
(
    @IdCompania  int,
    @IdFactura   int,
    @Estado      nchar(1)
)
AS
BEGIN

    UPDATE [dbo].[envFacturas]
       SET Estado = @Estado
     WHERE IdCompania = @IdCompania
       AND IdFactura = @IdFactura;

END;
GO
