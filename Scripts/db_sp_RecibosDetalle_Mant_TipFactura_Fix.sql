/*
============================================================================
 Fix: sp_RecibosDetalle_Mant nunca guardaba RecibosDetalle.TipFactura.

 Causa: el procedure no recibia @TipFactura como parametro ni lo incluia
 en el INSERT/UPDATE, asi que la columna quedaba siempre en NULL (columna
 nullable, sin default). Esto rompe cualquier reporte que agrupe o filtre
 por RecibosDetalle.TipFactura -- por ejemplo sp_Rpt_CuadreCombustibles_Credito,
 que hace JOIN Facturas f ON ... AND f.TipFactura = r.TipFactura: con
 r.TipFactura en NULL esa condicion nunca cruza y el reporte sale vacio.

 Se agrega @TipFactura int = NULL (parametro opcional, no rompe llamadas
 existentes que no lo envien) y se persiste en el INSERT/UPDATE.
============================================================================
*/
CREATE OR ALTER PROCEDURE [dbo].[sp_RecibosDetalle_Mant]
(
    @Usuario     nvarchar(50),
    @Programa    nvarchar(50),
    @FechaUdt    datetime,
    @IdCompania  int,
    @idRecibo    int,
    @FecRecibo   date,
    @Seq         int,
    @IdFicha     nvarchar(6),
    @idFactura   int,
    @FecFactura  date,
    @Cobrado     numeric(18,2),
    @Estado      nchar(1),
    @TipFactura  int = NULL
)
AS
BEGIN
   SET NOCOUNT ON;

   BEGIN TRY
      BEGIN TRANSACTION;

      IF (SELECT COUNT(1) FROM [dbo].[RecibosDetalle]
           WHERE idRecibo = @idRecibo AND FecRecibo = @FecRecibo
             AND Seq = @Seq AND idcompania = @IdCompania) = 0
      BEGIN
         INSERT INTO [dbo].[RecibosDetalle]
                (Usuario, Programa, FechaUdt, [IdCompania], [idRecibo], [FecRecibo], [Seq],
                 [IdFicha], [idFactura], [FecFactura], [Cobrado], [Estado], [TipFactura])
         VALUES (@Usuario, @Programa, @FechaUdt, @IdCompania, @idRecibo, @FecRecibo, @Seq,
                 @IdFicha, @idFactura, @FecFactura, @Cobrado, @Estado, @TipFactura);
      END
      ELSE
      BEGIN
         UPDATE [dbo].[RecibosDetalle]
            SET [idFactura]  = @idFactura
              , [FecFactura] = @FecFactura
              , [Cobrado]    = @Cobrado
              , [Estado]     = @Estado
              , [IdFicha]    = @IdFicha
              , [TipFactura] = @TipFactura
          WHERE idRecibo   = @idRecibo
            AND FecRecibo  = @FecRecibo
            AND [Seq]      = @Seq
            AND idcompania = @IdCompania;
      END

      UPDATE dbo.Facturas
         SET Cobrado = (SELECT SUM(Cobrado) FROM dbo.RecibosDetalle
                         WHERE idcompania  = @IdCompania
                           AND [idFactura] = @idFactura
                           AND [FecFactura] = @FecFactura
                           AND IdFicha     = @IdFicha
                           AND estado      = 'A')
           , FecPago = @FecRecibo
       WHERE idcompania  = @IdCompania
         AND [idFactura] = @idFactura
         AND [FecFactura] = @FecFactura;

      COMMIT TRANSACTION;
      RETURN 0;
   END TRY
   BEGIN CATCH
      IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

      INSERT INTO Mensajes
      VALUES (USER, GETDATE(), 'sp_RecibosDetalle_Mant', ERROR_PROCEDURE(), ERROR_PROCEDURE(),
              ERROR_NUMBER(), ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');

      RETURN @@ERROR;
   END CATCH
END
GO
PRINT 'OK: sp_RecibosDetalle_Mant ahora persiste TipFactura.';
