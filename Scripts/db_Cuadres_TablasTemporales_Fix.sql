/*
============================================================================
 Mejora: spRpt_Cuadrecontroles, spRpt_CuadrePartes y spRpt_CuadrePartesRecibos
         ya no usan las tablas fisicas dbo.tmpPartes / dbo.tmpRodajes /
         dbo.tmpCombustibles. Se aplica el mismo patron de spRpt_CuadreRodajes:
         tablas temporales locales (#Partes / #Rodajes / #Combustibles).

 Problemas de la version anterior:
 1) Concurrencia: las tablas fisicas son compartidas por todas las sesiones
    (solo separadas por IdCompania); dos ejecuciones simultaneas de la misma
    compania se pisaban entre si.
 2) Cursor sin DEALLOCATE (fuga) y sin proteccion en el CATCH.
 3) En spRpt_Cuadrecontroles, @pAhorro/@pOperativa sin proteccion de NULL.

 La logica de negocio se mantiene igual. Los demas procedures que mencionaban
 estas tablas (spRpt_CuadreRodajes, spRpt_CuadreRodajesTotal,
 spRpt_CuadreTiposFacturas(Total), spRpt_CuadreCombustibles,
 sp_Rpt_CuadreCombustibles) ya fueron migrados; solo las citan en comentarios.
 Las tablas fisicas se dejan sin tocar.
============================================================================
*/

CREATE OR ALTER PROCEDURE [dbo].[spRpt_Cuadrecontroles]
(
		@pCompania int,
		@pFecha datetime,
		@pLineas int,
		@pIdUsuario int,
		@pIdAgencia int
)
AS
   SET NOCOUNT ON
   DECLARE @Linea int, @Importe Decimal(12,2), @g int,
           @pAhorro Decimal(12,2), @pOperativa Decimal(12,2),
           @tipFactura int, @IdParte nvarchar (5), @IdRecibo int

   BEGIN TRY

        select @pAhorro    = descCodigo from Codigos Where IdCodigo = 1 And IdMCodigo = 12
		select @pOperativa = descCodigo from Codigos Where IdCodigo = 2 And IdMCodigo = 12

		set @pAhorro    = ISNULL(@pAhorro, 0)
		set @pOperativa = ISNULL(@pOperativa, 0)

        CREATE TABLE #Partes
        (
            IdCompania int,
            TipFactura int,
            IdParte    nvarchar(5),
            IdRecibo   int,
            IdFactura  int,
            Cobrado    numeric(12,2)
        );

        CREATE TABLE #Rodajes
        (
            IdCompania int,
            IdLinea    int,
            Ficha1   nvarchar(5), Recibo1 int, Importe1 numeric(10,2),
            Ficha2   nvarchar(5), Recibo2 int, Importe2 numeric(10,2),
            Ficha3   nvarchar(5), Recibo3 int, Importe3 numeric(10,2),
            Ficha4   nvarchar(5), Recibo4 int, Importe4 numeric(10,2)
        );

		insert into #Partes
		 SELECT distinct r.idcompania, f.TipFactura, f.idficha, R.IdRecibo, r.idFactura, R.cobrado
	  	   FROM recibosdetalle R
		  INNER JOIN facturas F ON F.IdCompania = R.IdCompania AND F.idfactura = R.idfactura AND F.fecfactura = R.fecfactura AND F.TipFactura = R.TipFactura
     	  INNER JOIN recibos c ON c.IdCompania = R.IdCompania AND c.idrecibo = R.idRecibo AND c.fecRecibo = R.fecRecibo
	      where f.TipFactura = 3
            and c.IdUsuario = @pIdUsuario
            and c.IdAgencia = @pIdAgencia
		    and R.estado = 'A'
	    	and R.FecRecibo = @pFecha
    		and R.IdCompania = @pCompania

		insert into #Partes
		 SELECT distinct f.idcompania, 3, f.idficha, 0, 0, 0
	  	   FROM fichas f
	      where not exists (select 1 from #Partes r
		                     where r.idParte = f.idficha and r.IdCompania = @pCompania)
            AND IdFicha between 'F-01' and 'F-60'

 	    DECLARE crsFichas CURSOR LOCAL FAST_FORWARD for
                SELECT tipFactura, IdParte, IdRecibo, cobrado
                  FROM #Partes
                 where IdCompania = @pCompania
                ORDER BY tipFactura, IdParte, IdRecibo

        set @Linea = 1
        set @g = 1
        OPEN crsFichas
        FETCH NEXT FROM crsFichas INTO  @tipFactura, @IdParte, @IdRecibo, @Importe
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
	         if @Linea > @pLineas begin
		        SET @Linea = 1
			    SET @g = @g + 1
    		 end

			 if @importe is null begin
				set @importe = 0
             end
			 if @importe > 0 begin
			    set @importe = @importe - (@pAhorro + @pOperativa)
			 end

	         if (select count(1) from #Rodajes where IdLinea = @Linea and idCompania = @pCompania) = 0 begin
			     insert into #Rodajes
				 values (@pCompania, @Linea, @IdParte, @IdRecibo, @Importe, ' ', 0, 0, ' ', 0, 0, ' ', 0, 0)
			 end
			 else begin
			     if @g = 2 begin
    				update #Rodajes
		      		   set Ficha2 = @IdParte
                         , Recibo2 = @IdRecibo
                         , Importe2 = @Importe
                     WHERE IdLinea = @Linea and IdCompania = @pCompania
				 end
			     if @g = 3 begin
				     update #Rodajes
					    set Ficha3 = @IdParte
                          , Recibo3 = @IdRecibo
                          , Importe3 = @Importe
                      WHERE IdLinea = @Linea and IdCompania = @pCompania
				 end
			     if @g = 4 begin
				     update #Rodajes
					    set Ficha4 = @IdParte
                          , Recibo4 = @IdRecibo
                          , Importe4 = @Importe
                      WHERE IdLinea = @Linea and IdCompania = @pCompania
				 end
			 end

			 set @linea = @linea + 1

             FETCH NEXT FROM crsFichas INTO  @tipFactura, @IdParte, @IdRecibo, @Importe
        END
        CLOSE crsFichas
		DEALLOCATE crsFichas

        SELECT IdCompania, IdLinea, Ficha1, Recibo1, Importe1, Ficha2, Recibo2, Importe2, Ficha3, Recibo3, Importe3, Ficha4, Recibo4, Importe4
          FROM #Rodajes
         WHERE (IdCompania = @pCompania)

		DROP TABLE #Partes
		DROP TABLE #Rodajes

   END TRY
   BEGIN CATCH

        IF OBJECT_ID('tempdb..#Partes') IS NOT NULL DROP TABLE #Partes
        IF OBJECT_ID('tempdb..#Rodajes') IS NOT NULL DROP TABLE #Rodajes

        INSERT INTO Mensajes
        VALUES (USER, GETDATE(), 'spRpt_Cuadrecontroles', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
GO

CREATE OR ALTER PROCEDURE [dbo].[spRpt_CuadrePartes]
(
		@IdCompania int,
		@Condicion  int,
		@FecCorte   date
)
AS
   SET NOCOUNT ON
   DECLARE @idParteAnt nvarchar(5), @Linea int, @g int,
           @tipFactura int, @IdParte nvarchar (5), @IdRecibo int, @cobrado numeric (12,2)

   BEGIN TRY

        CREATE TABLE #Partes
        (
            IdCompania int,
            TipFactura int,
            IdParte    nvarchar(5),
            IdRecibo   int,
            IdFactura  int,
            Cobrado    numeric(12,2)
        );

        CREATE TABLE #Combustibles
        (
            IdCompania int,
            IdLinea    int,
            Recibo1 int, Importe1 numeric(10,2),
            Recibo2 int, Importe2 numeric(10,2),
            Recibo3 int, Importe3 numeric(10,2),
            Recibo4 int, Importe4 numeric(10,2),
            Recibo5 int, Importe5 numeric(10,2),
            Recibo6 int, Importe6 numeric(10,2),
            Recibo7 int, Importe7 numeric(10,2)
        );

		insert into #Partes
         select r.idcompania, f.tipFactura, d.IdParte , R.IdRecibo, R.Idfactura, d.Importe
           from recibosDetalle r
		  INNER JOIN facturas F ON F.IdCompania = R.IdCompania AND F.idfactura = R.idfactura
	        	    	       AND F.fecfactura = R.fecfactura AND F.IdFicha = R.IdFicha
		  INNER JOIN facturasDetalle D ON F.IdCompania = d.IdCompania AND F.idfactura = d.idfactura
	        	    	       AND F.fecfactura = d.fecfactura AND F.IdFicha = d.IdFicha
	      where f.TipFactura = 2 and (R.estado in ('A','P'))
	    	and f.condicion  = @Condicion
			and R.FecRecibo  = @FecCorte
    		and R.IdCompania = @IdCompania

 	    DECLARE crsFichas CURSOR LOCAL FAST_FORWARD for
                SELECT tipFactura, IdParte, IdRecibo, SUM(cobrado)
                  FROM #Partes
                 where IdCompania = @IdCompania
                 GROUP BY tipFactura, IdParte, IdRecibo
				 ORDER BY tipFactura, IdParte, IdRecibo

        set @Linea = 1
        set @g = 0
		set @idParteAnt = ' '

        OPEN crsFichas
        FETCH NEXT FROM crsFichas INTO @tipFactura, @IdParte, @IdRecibo, @cobrado
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
	         if @IdParte <> @idParteAnt begin
		        SET @Linea = 1
			    SET @g = @g + 1
	            set @idParteAnt = @IdParte
    		 end

	         if (select count(*) from #Combustibles where IdLinea = @Linea and idCompania = @IdCompania) = 0 begin
			     insert into #Combustibles
				 values (@IdCompania, @Linea, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
			 end

			 if @IdParte >= '2001' and @IdParte <= '2999' begin
    			UPDATE #Combustibles
		      	   SET Recibo1 = @idRecibo
                     , Importe1 = @cobrado
                 WHERE IdLinea = @Linea and IdCompania = @IdCompania
			 end
			 if @IdParte >= '3001' and @IdParte <= '3999' begin
    			UPDATE #Combustibles
		      	   SET Recibo2 = @idRecibo
                     , Importe2 = @cobrado
                 WHERE IdLinea = @Linea and IdCompania = @IdCompania
			 end
			 if @IdParte >= '4001' and @IdParte <= '4999' begin
				UPDATE #Combustibles
				   SET Recibo3 = @idRecibo
                     , Importe3 = @cobrado
                 WHERE IdLinea = @Linea and IdCompania = @IdCompania
			 end
			 if @IdParte >= '5001' and @IdParte <= '5999' begin
				UPDATE #Combustibles
				   SET Recibo4 = @idRecibo
                     , Importe4 = @cobrado
                 WHERE IdLinea = @Linea and IdCompania = @IdCompania
			 end
			 if @IdParte >= '6001' and @IdParte <= '6999' begin
				UPDATE #Combustibles
				   SET Recibo5 = @idRecibo
                     , Importe5 = @cobrado
                 WHERE IdLinea = @Linea and IdCompania = @IdCompania
			 end
			 if @IdParte >= '7001' and @IdParte <= '7999' begin
				UPDATE #Combustibles
				   SET Recibo6 = @idRecibo
                     , Importe6 = @cobrado
                 WHERE IdLinea = @Linea and IdCompania = @IdCompania
			 end
			 if @IdParte >= '8001' and @IdParte <= '8999' begin
				UPDATE #Combustibles
				   SET Recibo7 = @idRecibo
                     , Importe7 = @cobrado
                 WHERE IdLinea = @Linea and IdCompania = @IdCompania
			 end

			 set @linea = @linea + 1

             FETCH NEXT FROM crsFichas INTO @tipFactura, @IdParte, @IdRecibo, @cobrado
        END
        CLOSE crsFichas
		DEALLOCATE crsFichas

        SELECT IdCompania, IdLinea, Recibo1, Importe1, Recibo2, Importe2, Recibo3, Importe3, Recibo4, Importe4, Recibo5, Importe5, Recibo6, Importe6, Recibo7, Importe7
          FROM #Combustibles
         WHERE (IdCompania = @IdCompania)

		DROP TABLE #Partes
		DROP TABLE #Combustibles

   END TRY
   BEGIN CATCH

        IF OBJECT_ID('tempdb..#Partes') IS NOT NULL DROP TABLE #Partes
        IF OBJECT_ID('tempdb..#Combustibles') IS NOT NULL DROP TABLE #Combustibles

        INSERT INTO Mensajes
        VALUES (USER, GETDATE(), 'spRpt_CuadrePartes', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
GO

CREATE OR ALTER PROCEDURE [dbo].[spRpt_CuadrePartesRecibos]
(
		@IdCompania   int,
		@Condicion   int,
		@FecCorte     date
)
AS
   SET NOCOUNT ON
   DECLARE @idParteAnt nvarchar(5), @Linea int, @g int,
           @tipFactura int, @IdParte nvarchar (5), @IdRecibo int, @cobrado numeric (12,2)

   BEGIN TRY

        CREATE TABLE #Partes
        (
            IdCompania int,
            TipFactura int,
            IdParte    nvarchar(5),
            IdRecibo   int,
            IdFactura  int,
            Cobrado    numeric(12,2)
        );

        CREATE TABLE #Combustibles
        (
            IdCompania int,
            IdLinea    int,
            Recibo1 int, Importe1 numeric(10,2),
            Recibo2 int, Importe2 numeric(10,2),
            Recibo3 int, Importe3 numeric(10,2),
            Recibo4 int, Importe4 numeric(10,2),
            Recibo5 int, Importe5 numeric(10,2),
            Recibo6 int, Importe6 numeric(10,2),
            Recibo7 int, Importe7 numeric(10,2)
        );

		insert into #Partes
         select r.idcompania, f.tipFactura, '9999' IdParte , R.IdRecibo, R.Idfactura, R.cobrado
           from recibosDetalle r
		  INNER JOIN facturas F ON F.IdCompania = R.IdCompania AND F.idfactura = R.idfactura
	        	    	       AND F.fecfactura = R.fecfactura AND F.IdFicha = R.IdFicha
	      where f.TipFactura = 2 and (R.estado in ('A','P'))
	    	and f.condicion = @Condicion
	    	and R.FecRecibo = @FecCorte
    		and R.IdCompania = @IdCompania

  	    DECLARE crsFichas CURSOR LOCAL FAST_FORWARD for
                SELECT tipFactura, IdParte, IdRecibo, SUM(cobrado)
                  FROM #Partes
                 where IdCompania = @IdCompania
                 GROUP BY tipFactura, IdParte, IdRecibo
				 ORDER BY tipFactura, IdParte, IdRecibo

        set @Linea = 1
        set @g = 0
		set @idParteAnt = ' '

        OPEN crsFichas
        FETCH NEXT FROM crsFichas INTO @tipFactura, @IdParte, @IdRecibo, @cobrado
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
	         if @IdParte <> @idParteAnt begin
		        SET @Linea = 1
			    SET @g = @g + 1
	            set @idParteAnt = @IdParte
    		 end

	         if (select count(*) from #Combustibles where IdLinea = @Linea and idCompania = @IdCompania) = 0 begin
			     insert into #Combustibles
				 values (@IdCompania, @Linea, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
			 end

    			UPDATE #Combustibles
		      	   SET Recibo1 = @idRecibo
                     , Importe1 = @cobrado
                 WHERE IdLinea = @Linea and IdCompania = @IdCompania

			 set @linea = @linea + 1

             FETCH NEXT FROM crsFichas INTO @tipFactura, @IdParte, @IdRecibo, @cobrado
        END
        CLOSE crsFichas
		DEALLOCATE crsFichas

        SELECT IdCompania, IdLinea, Recibo1, Importe1, Recibo2, Importe2, Recibo3, Importe3, Recibo4, Importe4, Recibo5, Importe5, Recibo6, Importe6, Recibo7, Importe7
          FROM #Combustibles
         WHERE (IdCompania = @IdCompania)

		DROP TABLE #Partes
		DROP TABLE #Combustibles

   END TRY
   BEGIN CATCH

        IF OBJECT_ID('tempdb..#Partes') IS NOT NULL DROP TABLE #Partes
        IF OBJECT_ID('tempdb..#Combustibles') IS NOT NULL DROP TABLE #Combustibles

        INSERT INTO Mensajes
        VALUES (USER, GETDATE(), 'spRpt_CuadrePartesRecibos', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
GO
