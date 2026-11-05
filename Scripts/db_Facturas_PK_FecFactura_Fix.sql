/*
============================================================================
 Fix: PK de dbo.Facturas y dbo.FacturasDetalle ahora incluye FecFactura
      (IdCompania, IdFactura, FecFactura, IdFicha[, IdParte])

 Este script corrige los stored procedures que localizaban filas de
 Facturas / FacturasDetalle usando la llave anterior (IdCompania,
 IdFactura, IdFicha) sin FecFactura, lo cual ya no identifica una fila
 unica y puede traer resultados incorrectos o multiples filas.

 Generado a partir de una auditoria completa de todos los procedures que
 referencian Facturas/FacturasDetalle en dbAsodumiha3.

 IMPORTANTE:
 - spRpt_Facturas y spSelect_FacturasDetalle reciben un NUEVO parametro
   @pFecFactura. No se encontraron llamadas a estos dos procs en el
   codigo VB.NET actual (paginas aspx.vb, App_Code) ni en los .rdlc
   activos, por lo que el cambio de firma no rompe nada dentro de este
   repositorio. Si existe algun consumidor externo (reporte antiguo,
   integracion, etc.) debe actualizarse para enviar @pFecFactura.
 - El resto de los procs corregidos NO cambian de firma: ya recibian
   (o podian derivar) la fecha de factura necesaria.
============================================================================
*/

--------------------------------------------------------------------------
-- 1) sp_RecibosDetalle
--    JOIN a Facturas solo por IdFactura+IdCompania -> agrega FecFactura
--------------------------------------------------------------------------
ALTER PROCEDURE [dbo].[sp_RecibosDetalle]
    (
        @pCompania int,
        @pFicha nvarchar(6),
        @pRecibo int,
        @pFecRecibo date
    )
AS

      SELECT RecibosDetalle.IdCompania, RecibosDetalle.IdRecibo, RecibosDetalle.FecRecibo, RecibosDetalle.Seq,
             Codigos.DescCodigo AS Descripcion, Facturas.Chofer, RecibosDetalle.IdFactura, RecibosDetalle.FecFactura,
             RecibosDetalle.Cobrado, RecibosDetalle.Estado
      FROM   RecibosDetalle INNER JOIN
             Codigos ON RecibosDetalle.TipFactura = Codigos.IdCodigo AND Codigos.IdMCodigo = 2 INNER JOIN
             Facturas ON RecibosDetalle.IdFactura = Facturas.IdFactura AND RecibosDetalle.IdCompania = Facturas.IdCompania
                      AND RecibosDetalle.FecFactura = Facturas.FecFactura
      WHERE (Facturas.estado = 'A')
          AND (Facturas.IdFicha = @pFicha)
          AND (RecibosDetalle.FecRecibo = @pFecRecibo)
          AND (RecibosDetalle.IdRecibo = @pRecibo)
          AND (RecibosDetalle.IdCompania = @pCompania)
GO

--------------------------------------------------------------------------
-- 2) spMant_AnularRecibos
--    UPDATE Facturas por IdFactura+IdCompania -> ya trae @pFecFactura
--    del cursor (RecibosDetalle.FecFactura), solo falta usarlo en el WHERE
--------------------------------------------------------------------------
ALTER PROCEDURE [dbo].[spMant_AnularRecibos]
(
    @Opcion       nchar(1),
    @Programa     nvarchar(50),
    @usuario      nvarchar(50),
    @IdCompania   int,
    @IdRecibo     int,
    @FecRecibo	  datetime,
    @IdFicha      nvarchar(6),
    @Estado       nchar(1)
)
AS
BEGIN
  BEGIN TRY
    BEGIN TRANSACTION

 	SET NOCOUNT ON
    DECLARE @ErrorCode Int, @Aplicado Decimal(12,2), @pIdFactura Int, @pFecFactura Datetime,
	        @pImporte Decimal(12,2), @Pago Decimal(12,2), @Seq Int, @EstAct nchar(1)

    SET @ErrorCode = 0

	IF (SELECT count(*) FROM [dbo].[Recibos] WHERE [IdRecibo] = @IdRecibo and [IdCompania] = @idCompania) > 0 BEGIN

	    SELECT @EstAct = Estado, @pImporte = Importe FROM [dbo].[Recibos]
		 WHERE [IdRecibo] = @IdRecibo and [IdCompania] = @idCompania

         UPDATE [dbo].[Recibos]
	        SET [Usuario] = @Usuario
		      , [Programa] = @Programa
		      , [FechaUdt] = Getdate()
	          , [Estado] = @Estado
          WHERE ([IdRecibo] = @IdRecibo and [IdCompania] = @idCompania)

           UPDATE [dbo].[Fichas]
	          SET [Usuario] = @Usuario
		        , [Programa] = @Programa
	            , [FechaUdt] = Getdate()
            WHERE IdFicha = @IdFicha and IdCompania = @IdCompania

			DECLARE crsRecibos CURSOR for
		 	        SELECT IdFactura, FecFactura, Importe
                  FROM RecibosDetalle
				     WHERE IdRecibo = @IdRecibo
                   and IdCompania = @IdCompania
                   and fecrecibo = @FecRecibo
                   and idficha = @IdFicha

        	OPEN crsRecibos

            FETCH NEXT FROM crsRecibos INTO @pIdFactura, @pFecFactura, @pImporte
            WHILE (@@FETCH_STATUS = 0)
            BEGIN

                UPDATE [dbo].[Facturas]
	               SET [Usuario] = @Usuario
		             , [Programa] = @Programa
	                 , [FechaUdt] = Getdate()
	                 , [Cobrado] = [Cobrado] - @pImporte
                 WHERE IdFactura = @pIdFactura
                   and IdCompania = @IdCompania
                   and FecFactura = @pFecFactura

                FETCH NEXT FROM crsRecibos INTO @pIdFactura, @pFecFactura, @pImporte
            END
            CLOSE crsRecibos
            DEALLOCATE crsRecibos

	    COMMIT TRANSACTION

	END

   END TRY
   BEGIN CATCH
        INSERT INTO Mensajes
           values (USER, GETDATE(), '[spMant_AnularRecibos]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')
        RETURN @ErrorCode

   END CATCH

    RETURN @ErrorCode
END
GO

--------------------------------------------------------------------------
-- 3) spRpt_CobrosDia
--    JOIN a Facturas solo por IdFactura+IdCompania -> agrega FecFactura
--------------------------------------------------------------------------
ALTER PROCEDURE [dbo].[spRpt_CobrosDia]
	(
		@pCompania int,
		@pFecha datetime
	)
AS
   BEGIN TRY
	 SET NOCOUNT ON

         SELECT Fichas.IdFicha, Socios.Nombre, RecibosDetalle.IdRecibo, Facturas.IdFactura, Facturas.FecFactura,
		        Facturas.Importe, RecibosDetalle.Cobrado, (Facturas.Importe - Facturas.Cobrado) as Pendiente
           FROM RecibosDetalle INNER JOIN
                Facturas ON RecibosDetalle.IdCompania = Facturas.IdCompania AND RecibosDetalle.IdFactura = Facturas.IdFactura
                         AND RecibosDetalle.FecFactura = Facturas.FecFactura INNER JOIN
                Fichas ON Facturas.IdCompania = Fichas.IdCompania AND Facturas.IdFicha = Fichas.IdFicha INNER JOIN
                Socios ON Fichas.IdCompania = Socios.IdCompania AND Fichas.IdSocio = Socios.IdSocio
          WHERE Facturas.estado = 'A' and RecibosDetalle.Estado = 'A'
			AND RecibosDetalle.FecRecibo = @pFecha
			AND RecibosDetalle.IdCompania = @pCompania

   END TRY
   BEGIN CATCH
        INSERT INTO Mensajes
           values (USER, GETDATE(), 'spRpt_CobrosDia', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')
   END CATCH
GO

--------------------------------------------------------------------------
-- 4) spRpt_CuadreCobro_bck
--    JOIN entre FacturasDetalle y RecibosDetalle solo por IdFactura -> agrega FecFactura
--------------------------------------------------------------------------
ALTER PROCEDURE [dbo].[spRpt_CuadreCobro_bck]
(
	@pCompania   int,
	@pFecCorte   datetime
)
AS

	 SELECT R.fecRecibo, F.idparte, P.Descripcion, R.idrecibo, R.tipFactura, R.cobrado
	   FROM FacturasDetalle F INNER JOIN
            Partes p ON F.IdCompania = P.IdCompania AND F.IdParte = P.IdParte INNER JOIN
            RecibosDetalle R ON F.IdCompania = R.IdCompania AND F.idfactura = R.idfactura
                             AND F.FecFactura = R.FecFactura
	  where R.TipFactura in (1, 2)
	    and F.estado = 'A'
		and R.FecRecibo = @pFecCorte
		and R.IdCompania = @pCompania
	  order by R.fecRecibo, F.idparte, R.idrecibo;
GO

--------------------------------------------------------------------------
-- 5) spRpt_Facturas
--    JOIN + WHERE por IdFactura sin FecFactura -> requiere NUEVO parametro
--    @pFecFactura (no se encontraron llamadas activas en el repo)
--------------------------------------------------------------------------
ALTER PROCEDURE [dbo].[spRpt_Facturas]
(
		@pCompania int,
		@pFactura int,
		@pFecFactura date,
		@pTipFactura int
)
AS
   SET NOCOUNT ON
   BEGIN TRY

        SELECT distinct FacturasDetalle.IdCompania, FacturasDetalle.IdFactura, FacturasDetalle.FecFactura, FacturasDetalle.IdParte,
	             Partes.Descripcion, FacturasDetalle.Cantidad, FacturasDetalle.Precio,
               FacturasDetalle.Importe, FacturasDetalle.Estado
          FROM FacturasDetalle INNER JOIN
               Facturas ON FacturasDetalle.IdCompania = Facturas.IdCompania AND FacturasDetalle.IdFactura = Facturas.IdFactura
                        AND FacturasDetalle.FecFactura = Facturas.FecFactura INNER JOIN
               Partes ON FacturasDetalle.IdCompania = Partes.IdCompania AND FacturasDetalle.IdParte = Partes.IdParte
         WHERE (Facturas.TipFactura = @pTipFactura) AND Facturas.Estado = 'A'
           AND (FacturasDetalle.IdFactura = @pFactura) AND (FacturasDetalle.FecFactura = @pFecFactura)
           AND (FacturasDetalle.IdCompania = @pCompania)

   END TRY
   BEGIN CATCH

        INSERT INTO Mensajes
        VALUES (USER, GETDATE(), 'spRpt_Facturas', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
GO

--------------------------------------------------------------------------
-- 6) spRpt_FacturasDia
--    JOIN a Facturas por IdCompania+IdFicha+IdFactura sin FecFactura
--------------------------------------------------------------------------
ALTER PROCEDURE [dbo].[spRpt_FacturasDia]
	(
		@pCompania int,
		@pFecha datetime,
		@pTipFactura as integer
	)
AS
   BEGIN TRY
	 SET NOCOUNT ON

         SELECT Fichas.IdFicha, Socios.Nombre, Facturas.IdFactura, Facturas.FecFactura, Facturas.Chofer, FacturasDetalle.Cantidad,
                Facturas.Importe, Facturas.FecPago, Facturas.Cobrado, (Facturas.Importe - Facturas.Cobrado) as Balance
           FROM FacturasDetalle INNER JOIN
                Facturas ON FacturasDetalle.IdCompania = Facturas.IdCompania AND FacturasDetalle.IdFicha = Facturas.IdFicha
                               AND FacturasDetalle.IdFactura = Facturas.IdFactura
                               AND FacturasDetalle.FecFactura = Facturas.FecFactura INNER JOIN
                Fichas ON Facturas.IdCompania = Fichas.IdCompania AND Facturas.IdFicha = Fichas.IdFicha INNER JOIN
                Socios ON Fichas.IdCompania = Socios.IdCompania AND Fichas.IdSocio = Socios.IdSocio
          WHERE Facturas.tipFactura = @pTipFactura AND Facturas.Estado = 'A' and Facturas.FecFactura = @pFecha and Facturas.IdCompania = @pCompania

   END TRY
   BEGIN CATCH
        INSERT INTO Mensajes
           values (USER, GETDATE(), 'spRpt_FacturasDia', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')
   END CATCH
GO

--------------------------------------------------------------------------
-- 7) spRpt_ResumenCobro
--    JOIN entre FacturasDetalle y RecibosDetalle solo por IdFactura -> agrega FecFactura
--------------------------------------------------------------------------
ALTER PROCEDURE [dbo].[spRpt_ResumenCobro]
(
 @pCompania   int,
 @pFecCorte   datetime
)
AS

  BEGIN TRY

  SELECT F.IdFicha,
         sum(CASE WHEN (f.IdParte = '1001' AND f.IdParte = '1999') THEN R.IdRecibo  ELSE 0 END) AS A1,
            sum(CASE WHEN (f.IdParte = '1001' AND f.IdParte = '1999') THEN R.Cobrado   ELSE 0 END) AS A2,
            sum(CASE WHEN (f.IdParte = '2001' AND f.IdParte = '2999') THEN R.IdRecibo  ELSE 0 END) AS A3,
            sum(CASE WHEN (f.IdParte = '2001' AND f.IdParte = '2999') THEN R.Cobrado   ELSE 0 END) AS A4,
            sum(CASE WHEN (f.IdParte = '3001' AND f.IdParte = '3999') THEN R.IdRecibo  ELSE 0 END) AS A5,
            sum(CASE WHEN (f.IdParte = '3001' AND f.IdParte = '3999') THEN R.Cobrado   ELSE 0 END) AS A6,
            sum(CASE WHEN (f.IdParte = '4001' AND f.IdParte = '4999') THEN R.IdRecibo  ELSE 0 END) AS A7,
            sum(CASE WHEN (f.IdParte = '4001' AND f.IdParte = '4999') THEN R.Cobrado   ELSE 0 END) AS A8,
            sum(CASE WHEN (f.IdParte = '5001' AND f.IdParte = '5999') THEN R.IdRecibo  ELSE 0 END) AS A9,
            sum(CASE WHEN (f.IdParte = '5001' AND f.IdParte = '5999') THEN R.Cobrado   ELSE 0 END) AS A10,
            sum(CASE WHEN (f.IdParte = '6001' AND f.IdParte = '6999') THEN R.IdRecibo  ELSE 0 END) AS A11,
            sum(CASE WHEN (f.IdParte = '6001' AND f.IdParte = '6999') THEN R.Cobrado   ELSE 0 END) AS A12,
            sum(CASE WHEN (f.IdParte = '7001' AND f.IdParte = '7999') THEN R.IdRecibo  ELSE 0 END) AS A13,
            sum(CASE WHEN (f.IdParte = '7001' AND f.IdParte = '7999') THEN R.Cobrado   ELSE 0 END) AS A14
    FROM FacturasDetalle F INNER JOIN
            RecibosDetalle R ON F.IdCompania = R.IdCompania AND F.idfactura = R.idfactura
                             AND F.FecFactura = R.FecFactura
   --where R.TipFactura <> 4
   where R.TipFactura in (1, 2)
     and R.estado = 'A'
  and R.FecRecibo = @pFecCorte
  and R.IdCompania = @pCompania
      group by F.IdFicha

  END TRY
  BEGIN CATCH
        INSERT INTO Mensajes
           values (USER, GETDATE(), 'spRpt_ResumenCobro', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')
       Return -1

  END CATCH

  Return 0
GO

--------------------------------------------------------------------------
-- 8) spRpt_ResumenCobrosDia
--    JOIN a Facturas solo por IdFactura+IdCompania -> agrega FecFactura
--------------------------------------------------------------------------
ALTER PROCEDURE [dbo].[spRpt_ResumenCobrosDia]
	(
		@pCompania int,
		@pFecha datetime
	)
AS
   BEGIN TRY
	 SET NOCOUNT ON

         SELECT Fichas.IdFicha, Socios.Nombre, sum(Facturas.Importe) as Importe, sum(Facturas.Cobrado - RecibosDetalle.Cobrado) as Pendiente,
		        sum(RecibosDetalle.Cobrado) as Cobrado, sum(Facturas.Importe - Facturas.Cobrado) as Balance
           FROM RecibosDetalle INNER JOIN
                Facturas ON RecibosDetalle.IdCompania = Facturas.IdCompania AND RecibosDetalle.IdFactura = Facturas.IdFactura
                         AND RecibosDetalle.FecFactura = Facturas.FecFactura INNER JOIN
                Fichas ON Facturas.IdCompania = Fichas.IdCompania AND Facturas.IdFicha = Fichas.IdFicha INNER JOIN
                Socios ON Fichas.IdCompania = Socios.IdCompania AND Fichas.IdSocio = Socios.IdSocio
          WHERE RecibosDetalle.FecRecibo = @pFecha
		    AND facturas.estado = 'A'
			AND RecibosDetalle.IdCompania = @pCompania
		  GROUP BY Fichas.IdFicha, Socios.Nombre

   END TRY
   BEGIN CATCH
        INSERT INTO Mensajes
           values (USER, GETDATE(), 'spRpt_ResumenCobrosDia', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')
   END CATCH
GO

--------------------------------------------------------------------------
-- 9) spSelect_FacturasDetalle
--    EXISTS + WHERE por IdFactura sin FecFactura -> requiere NUEVO
--    parametro @pFecFactura (no se encontraron llamadas activas en el repo)
--------------------------------------------------------------------------
ALTER PROCEDURE [dbo].[spSelect_FacturasDetalle]
	(
		@pCompania int,
		@pFicha nvarchar(6),
		@pFactura int,
		@pFecFactura date
	)
AS
   BEGIN TRY
	  SET NOCOUNT ON

      IF (EXISTS(SELECT * FROM FacturasDetalle WHERE IdFactura = @pFactura AND FecFactura = @pFecFactura AND IdFicha = @pFicha AND IdCompania = @pCompania)) BEGIN

          SELECT Partes.IdParte, Partes.Descripcion, FacturasDetalle.Precio, FacturasDetalle.Cantidad, FacturasDetalle.Importe
            FROM FacturasDetalle
	       INNER JOIN Partes ON FacturasDetalle.IdCompania = Partes.IdCompania AND FacturasDetalle.IdParte = Partes.IdParte
           WHERE IdFactura = @pFactura
		     AND FecFactura = @pFecFactura
		     AND IdFicha = @pFicha
		     AND FacturasDetalle.Estado = 'A'
             AND FacturasDetalle.IdCompania = @pCompania
           ORDER BY Partes.Descripcion

      END

   END TRY
   BEGIN CATCH

        INSERT INTO Mensajes
        VALUES (USER, GETDATE(), 'spSelect_FacturasDetalle', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
GO
