/*
  RESPALDO de objetos legados del modulo Ingresos y Gastos eliminados en la Fase 6.
  Dejaron de funcionar al normalizar IgOperaciones / IgConceptos / IgGrupos / igTiposDocumentos / IgCuentas
  (columnas IdCompania, IdTipDoc, NoCuenta, Comentario... ya no existen) y ninguna pagina activa los llama.
  Para restaurar uno: ejecutar su CREATE y adaptarlo al modelo nuevo.
*/

-- ============================================================
-- fn_Secuencia  (FN)
-- ============================================================


CREATE FUNCTION [dbo].[fn_Secuencia]
(
		@pCompania  int, 
		@TipDoc     nvarchar(2)
)
RETURNS integer 
AS
BEGIN

    DECLARE @Secuencia int
	set @Secuencia = 0

    select @Secuencia = isnull(max(Numero),0) + 1 from dbo.ig_Operaciones where idCompania =  @pCompania and idTipDoc = 'DP';

	RETURN @Secuencia

END

GO

-- ============================================================
-- fnTbl_ig_Periodos  (IF)
-- ============================================================

CREATE   FUNCTION [dbo].[fnTbl_ig_Periodos]
(
	@pCompania   int, 
	@pCuenta     nvarchar(12),
	@pDesde      date,
	@pHasta      date
)
RETURNS TABLE 
AS
RETURN 
(
     SELECT f.IdCompania, 
	        Year(f.fecha)  as IdAno, 
			Month(f.Fecha) as IdMes, 
			c.Descripcion  as concepto,   
			sum(CASE WHEN f.Origen = 1 THEN isnull(f.importe,0) ELSE 0 END) AS Ingresos, 
            sum(CASE WHEN f.Origen = 2 THEN isnull(f.importe,0) ELSE 0 END) AS Gastos 
	   FROM IgOperaciones f inner join IgConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania
	    and (f.NoCuenta =  @pCuenta or @pCuenta = 'T')
	    and f.Fecha between @pDesde and @pHasta 
		and f.IdCompania = @pCompania
      GROUP BY f.IdCompania,  Year(f.fecha), Month(f.Fecha), c.Descripcion
)

GO

-- ============================================================
-- fnTbl_ig_Resumen  (IF)
-- ============================================================

CREATE   FUNCTION [dbo].[fnTbl_ig_Resumen]
(
	@pCompania   int, 
	@pCuenta     nvarchar(12),
	@pDesde      date,
	@pHasta      date
)
RETURNS TABLE 
AS
RETURN 
(
     SELECT IdCompania, 
	        Year(fecha)  as IdAno, 
			Month(Fecha) as IdMes, 
			DAY(Fecha) as IdDia,
			Origen,
			COUNT(1) as Qty,
			sum(isnull(importe,0)) Importe 
	   FROM IgOperaciones f 
	  WHERE (NoCuenta =  @pCuenta or @pCuenta = 'T')
	    and Fecha between @pDesde and @pHasta 
		and IdCompania = @pCompania
      GROUP BY IdCompania, Year(fecha), Month(Fecha), DAY(Fecha), Origen
)

GO

-- ============================================================
-- sp_ActualizarConceptos  (P)
-- ============================================================



CREATE PROCEDURE [dbo].[sp_ActualizarConceptos]
(
	@IdCompania   int
)
AS
BEGIN

	UPDATE IG_CONCEPTOS
	   SET DESCRIPCION = 'INGRESO PRESTAMO'
		 , ORIGEN = 1
		 , CUENTAING = '165'
	 WHERE IDCONCEPTO = 6
	   AND IDCOMPANIA = 1

	UPDATE IG_CONCEPTOS
	   SET DESCRIPCION = 'OTROS INGRESOS'
		 , ORIGEN = 1
		 , CUENTAING = '165'
	 WHERE IDCONCEPTO IN (7, 8, 9, 10)
	   AND IDCOMPANIA = 1

	INSERT INTO IG_CONCEPTOS VALUES (1, 60, 'A D N CAASD', 2, 'A', '481') 
	INSERT INTO IG_CONCEPTOS VALUES (1, 61, 'ACCIDENTE EN LA RUTA', 2, 'A', '481') 
	INSERT INTO IG_CONCEPTOS VALUES (1, 62, 'ALQUILER', 2, 'A', '481') 
	INSERT INTO IG_CONCEPTOS VALUES (1, 63, 'ASOCHOCOHA 2018', 2, 'A', '481') 
	INSERT INTO IG_CONCEPTOS VALUES (1, 64, 'BASURA', 2, 'A', '481') 
    
	UPDATE IG_OPERACIONES  
	   SET IDCONCEPTO = 60
	 WHERE IDCONCEPTO = 6
	   AND IDCOMPANIA = 1

	UPDATE IG_OPERACIONES  
	   SET IDCONCEPTO = 61
	 WHERE IDCONCEPTO = 7
	   AND IDCOMPANIA = 1

	UPDATE IG_OPERACIONES  
	   SET IDCONCEPTO = 62
	 WHERE IDCONCEPTO = 8
	   AND IDCOMPANIA = 1

	UPDATE IG_OPERACIONES  
	   SET IDCONCEPTO = 63
	 WHERE IDCONCEPTO = 9
	   AND IDCOMPANIA = 1

	UPDATE IG_OPERACIONES  
	   SET IDCONCEPTO = 64
	 WHERE IDCONCEPTO = 10
	   AND IDCOMPANIA = 1

END

GO

-- ============================================================
-- sp_ig_conceptos  (P)
-- ============================================================

 
 
CREATE PROCEDURE [dbo].[sp_ig_conceptos]
(
        @IdCompania int,
        @Origen int
)
AS
 
BEGIN

  SELECT [IdConcepto], [Descripcion]
    FROM dbo.IgConceptos 
   WHERE Origen = @Origen 
     AND idCompania = @IdCompania
     AND estado = 'A'
   ORDER BY Descripcion

END

GO

-- ============================================================
-- sp_ig_conceptos_est  (P)
-- ============================================================






/****** Object:  StoredProcedure [dbo].[sp_ig_conceptos_est]    Script Date: 17/9/2025 11:56:38 p. m. ******/






 
CREATE PROCEDURE [dbo].[sp_ig_conceptos_est]
(
        @IdCompania int,
        @IdConcepto int,
        @Estado nvarchar(1)
)
AS
 
BEGIN
  BEGIN TRY
 
           UPDATE [dbo].[Igconceptos] 
              SET [Estado] = @Estado 
            WHERE [IdConcepto] = @IdConcepto
              AND idCompania = @IdCompania
 
   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), 'sp_ig_conceptos_est', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END

GO

-- ============================================================
-- sp_ig_conceptos_list_edit  (P)
-- ============================================================

 
CREATE PROCEDURE [dbo].[sp_ig_conceptos_list_edit]
(
        @IdCompania int,
        @IdConcepto int
)
AS
 
BEGIN
 
   SELECT [IdCompania], [IdConcepto], [Descripcion], [Origen], [DescOrigen], [Estado],
          DescEstado = viE_estados.DescEstado
     FROM [dbo].[Igconceptos] inner join viE_estados  on dbo.igconceptos.Estado = vie_estados.IdEstado
	                           inner join viC_Origenes on dbo.igconceptos.Origen = viC_Origenes.IdOrigen	                           
    WHERE idCompania = @IdCompania and  ([IdConcepto] = @IdConcepto or @IdConcepto = 0) 
	order by origen, IdConcepto
 
END 

GO

-- ============================================================
-- sp_ig_conceptos_Mant  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_ig_conceptos_Mant]
( 
      @IdCompania      int,
      @IdConcepto      int,
      @Descripcion     nvarchar(40),
      @Origen          int,
      @Estado          nchar(1)
)
AS
BEGIN
  BEGIN TRY
     if (select count(*) from [dbo].[Igconceptos]  where IdConcepto = @IdConcepto and idcompania = @IdCompania ) = 0 begin 
 
        INSERT INTO [dbo].[Igconceptos] 
               ([IdCompania], [IdConcepto], [Descripcion], [Origen], [Estado]) 
        VALUES (@IdCompania, @IdConcepto, @Descripcion, @Origen, @Estado)
   
     end 
     else begin 
 
        UPDATE [dbo].[Igconceptos]
            SET [Descripcion] = @Descripcion
              , [Origen] = @Origen
			  , [Estado] = @Estado
          where IdConcepto = @IdConcepto and idcompania = @IdCompania
 
     end 
   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), 'sp_ig_conceptos_Mant', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END

GO

-- ============================================================
-- sp_Ig_Cuentas_Est  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_Ig_Cuentas_Est]
(
        @IdCompania     int,
        @IdCuenta       int,
        @Estado         nvarchar(1)
)
AS
 
BEGIN
  BEGIN TRY
 
        UPDATE [dbo].[IgCuentas] 
           SET [Estado] = @Estado 
         WHERE [IdCuenta] = @IdCuenta
           AND idCompania = @IdCompania
 
   END TRY
   BEGIN CATCH 

        INSERT INTO [dbo].[Mensajes]
        VALUES (USER, GETDATE(), 'sp_Ig_Cuentas_Est', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END

GO

-- ============================================================
-- sp_Ig_Cuentas_Mant  (P)
-- ============================================================



CREATE PROCEDURE [dbo].[sp_Ig_Cuentas_Mant]
( 
        @IdCuenta      int,
        @IdCompania    int,
        @NumCuenta     nvarchar(40),
        @DescCuenta    nvarchar(128),
	    @Balance       decimal(18, 2),
        @Estado        nchar(1)

)
AS
BEGIN
  BEGIN TRY
     if (select count(*) from [dbo].[IgCuentas]  where IdCuenta = @IdCuenta and idcompania = @IdCompania ) = 0 begin 
 
         INSERT INTO [dbo].[IgCuentas] 
	  	        ([IdCompania], [IdCuenta], [NumCuenta], [DescCuenta], balance, [Estado]) 
         VALUES (@IdCompania, @IdCuenta, @NumCuenta, @DescCuenta, @balance, @Estado)
   
     end 
     else begin 
 
         UPDATE [dbo].[IgCuentas]
            SET [Balance] = @Balance
		      , [NumCuenta] = @NumCuenta
		 	  , [DescCuenta] = @DescCuenta
		 	  , [Estado] = @Estado
          WHERE IdCuenta = @IdCuenta 
		    AND idcompania = @IdCompania
 
     end 
   END TRY
   BEGIN CATCH

         INSERT INTO [dbo].[Mensajes]
         VALUES (USER, GETDATE(), 'sp_Ig_Cuentas_Mant', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                 ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END

GO

-- ============================================================
-- sp_ig_Ingresos  (P)
-- ============================================================

 

CREATE PROCEDURE [dbo].[sp_ig_Ingresos] 
( 
		@pCompania int,  
		@pFecha date   
) 
AS 
   SET NOCOUNT ON 
   declare @IdCompania integer, @FecRecibo date, @TipDeposito nvarchar(2), @Desc nvarchar(50), @importe decimal(18,2)
   declare @cuenta  nvarchar(16)

   BEGIN TRY 
        
		delete dbo.igoperaciones
  		 where idCompania = @pCompania 
		   AND IdTipDoc = 'DP' 
		   --AND IdConcepto in (1, 2)  
		   AND year(Fecha) = year(@pFecha) 
		   AND month(Fecha) = month(@pFecha)

		DECLARE crsRecibos CURSOR for 
             select IdCompania, FecRecibo, 1 TipPago, sum(importe) 
			   from dbo.recibos r
			  where TipPago in (1,2)
			    and estado <> 'I'
			    and idCompania = @pCompania 
				and year(fecrecibo) = year(@pFecha)  and month(fecrecibo) = month(@pFecha)
			  group by IdCompania, FecRecibo 
    		 union             
			 --select IdCompania, FecRecibo, 5 TipPago, sum(importe) from dbo.recibos r
			 -- where idCompania = @pCompania and year(fecrecibo) = year(@pFecha)  and month(fecrecibo) = month(@pFecha)
			 --   and estado <> 'I'
		 	--    and TipPago = 2 
			 -- group by IdCompania, FecRecibo 
    --		 union
             select IdCompania, FecRecibo, 2 TipPago, sum(importe) 
			   from dbo.recibos r
			  where idCompania = @pCompania and year(fecrecibo) = year(@pFecha)  and month(fecrecibo) = month(@pFecha)
			    and estado <> 'I'
			    and TipPago = 4
			  group by IdCompania, FecRecibo, TipPago
    		 union
             select IdCompania, Origen_envio, TipFactura, sum(importe) 
			   from dbo.ct_envios r
			  where idCompania = @pCompania and year(Origen_envio) = year(@pFecha)  and month(Origen_envio) = month(@pFecha)
			    and estado <> 'I'
			  group by IdCompania, Origen_envio, TipFactura
    		 union
             select r.IdCompania, r.FecRecibo, f.TipFactura, sum(r.Cobrado) 
			   from dbo.ct_recibos r 
			  inner join dbo.ct_Facturas f on r.idfactura = f.idFactura
			  where r.idCompania = @pCompania and year(r.FecRecibo) = year(@pFecha)  and month(r.FecRecibo) = month(@pFecha)
			    and r.estado <> 'I'
			  group by r.IdCompania, r.FecRecibo, f.TipFactura 
    	--	 union
     --        select r.IdCompania, r.FecPago, r.TipPago, sum(importe) 
			  -- from dbo.pre_Pagos r
			  --where idCompania = @pCompania and year(FecPago) = year(@pFecha)  and month(FecPago) = month(@pFecha) and estado <> 'I'
			  --group by r.IdCompania, r.FecPago, r.TipPago 
			  --order by r.IdCompania, r.FecPago, r.TipPago 
 
        OPEN crsRecibos

        FETCH NEXT FROM crsRecibos INTO @IdCompania, @FecRecibo, @TipDeposito, @importe
        WHILE (@@FETCH_STATUS = 0)
        BEGIN 
            select @desc = Descripcion, @cuenta = CuentaIng from dbo.igConceptos where IdConcepto = @TipDeposito and IdCompania = @pCompania;
			
			--set @cuenta = 481

			--if @TipDeposito = 2 begin 
			--     set @cuenta = 216
			--	 end
			--else begin
			     if @FecRecibo < '2023-10-01' begin
				     set @cuenta = 481
				 end
			--	 else begin 
			--	     set @cuenta = 165
			--	 end 
			--end 

            INSERT INTO dbo.igoperaciones 
     		  values (@IdCompania, [dbo].[fn_Secuencia](1, 'DP'), @FecRecibo, 'DP', 1,
			  @TipDeposito, @desc, @importe, @cuenta, 'A','');
			
            FETCH NEXT FROM crsRecibos INTO @IdCompania, @FecRecibo, @TipDeposito, @importe

        END 
        CLOSE crsRecibos 
        DEALLOCATE crsRecibos 

   END TRY 
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[sp_ig_Ingresos]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 

GO

-- ============================================================
-- sp_ig_Ingresos_Dia  (P)
-- ============================================================

 
CREATE PROCEDURE [dbo].[sp_ig_Ingresos_Dia] 
( 
		@pCompania int,  
		@pFecha date   
) 
AS 
   SET NOCOUNT ON 
   declare @IdCompania integer, @FecRecibo date, @TipDeposito nvarchar(2), @Desc nvarchar(50), @importe decimal(18,2)
   declare @cuenta  nvarchar(16)

   BEGIN TRY 
        
		delete dbo.igoperaciones
  		 where idCompania = @pCompania 
		   AND IdTipDoc = 'DP' 
		   AND IdConcepto in (1, 2)  
		   AND Fecha = @pFecha

		DECLARE crsRecibos CURSOR for 
             select IdCompania, FecRecibo, 1 TipPago, sum(importe) 
			   from dbo.recibos r
			  where TipPago in (1,2)
			    and estado <> 'I'
			    and idCompania = @pCompania 
				and fecrecibo  = @pFecha
			  group by IdCompania, FecRecibo 
    		 union             
             select IdCompania, FecRecibo, 2 TipPago, sum(importe) 
			   from dbo.recibos r
			  where idCompania = @pCompania and fecrecibo = @pFecha
			    and estado <> 'I'
			    and TipPago = 4
			  group by IdCompania, FecRecibo, TipPago
 
        OPEN crsRecibos

        FETCH NEXT FROM crsRecibos INTO @IdCompania, @FecRecibo, @TipDeposito, @importe
        WHILE (@@FETCH_STATUS = 0)
        BEGIN 
            select @desc = Descripcion, @cuenta = CuentaIng from dbo.IgConceptos where IdConcepto = @TipDeposito and IdCompania = @pCompania;
			
			set @cuenta = 481

			if @TipDeposito = 2 begin 
			     set @cuenta = 216
				 end
			else begin
			     if @FecRecibo < '2023-10-01' begin
				     set @cuenta = 481
				 end
				 else begin 
				     set @cuenta = 165
				 end 
			end 

            INSERT INTO dbo.igoperaciones 
     		  values (@IdCompania, dbo.fn_Secuencia(1, 'DP'), @FecRecibo, 'DP', 1,
			  @TipDeposito, @desc, @importe, @cuenta, 'A','');
			
            FETCH NEXT FROM crsRecibos INTO @IdCompania, @FecRecibo, @TipDeposito, @importe

        END 
        CLOSE crsRecibos 
        DEALLOCATE crsRecibos 

   END TRY 
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), 'sp_ig_Ingresos_Dia', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 

GO

-- ============================================================
-- sp_ig_Operaciones_Anu  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_ig_Operaciones_Anu]
( 
      @IdCompania      int,
      @Numero          int,
      @Fecha           date,
      @Comentario      nvarchar(250),
      @Estado          nchar(1) 
)
AS
BEGIN
  BEGIN TRY

         UPDATE [dbo].[IgOperaciones]
            SET [Comentario] = @Comentario
			  , [Estado] = @Estado 
          where Numero = @Numero 
		    and Fecha = @Fecha 
			and idcompania = @IdCompania

   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[sp_ig_Operaciones_Anu]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END


GO

-- ============================================================
-- sp_ig_Operaciones_ins  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_ig_Operaciones_ins]
( 
      @IdCompania      int,
      @Numero          int,
      @Fecha           date,
      @IdTipDoc        nchar(2),
      @Origen          int,
      @IdConcepto      int,
      @Comentario      nvarchar(250),
      @Importe         decimal(18,2),
      @NoCuenta        nvarchar(16),
      @Estado          nchar(1),
	  @Beneficiario    nvarchar(100)
)
AS
BEGIN
  BEGIN TRY
 
        INSERT INTO [dbo].[IgOperaciones] 
		       ([IdCompania], [Numero], [Fecha], [IdTipDoc], [Origen], [IdConcepto], [Comentario], [Importe], [NoCuenta], [Estado], Beneficiario) 
        VALUES (@IdCompania, @Numero, @Fecha, @IdTipDoc, @Origen, @IdConcepto, @Comentario, @Importe, @NoCuenta, @Estado, @Beneficiario)

   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), 'sp_ig_Operaciones_ins', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END


GO

-- ============================================================
-- sp_ig_Operaciones_list  (P)
-- ============================================================

 
 
CREATE PROCEDURE [dbo].[sp_ig_Operaciones_list]
(
        @IdCompania int,
        @IdTipDoc   nchar(2)
)
AS
BEGIN

       SELECT o.[IdCompania], o.[Numero], o.[Fecha],
			  Beneficiario, 
	          o.[Origen], DescOrigen, 
              o.[IdTipDoc], t.Descripcion as DescTipDoc, 
              o.[IdConcepto], c.Descripcion as Descripcion, o.[Comentario], 
		      IIF(o.origen = 1, o.importe, 0) as Ingresos, 
              IIF(o.origen = 2, o.importe, 0) as Gastos,
		      o.NoCuenta, o.[Estado], DescEstado
         FROM [dbo].[IgOperaciones] o inner join viE_estados  e     on o.Estado = e.IdEstado
                                      inner join viC_Origenes s     on o.Origen = s.IdOrigen 
		                              inner join igConceptos c      on c.IdCompania = o.idcompania and c.IdConcepto = o.idConcepto
		                              inner join igTipoDocumentos t on t.idCompania = o.idcompania and o.IdTipDoc = t.IdTipDoc 
        WHERE o.IdTipDoc = @IdTipDoc
		  and o.idCompania = @IdCompania 
		ORDER BY o.Fecha desc

	END
 

GO

-- ============================================================
-- sp_ig_Operaciones_list_edit  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_ig_Operaciones_list_edit]
(
        @IdCompania int,
        @Numero     int,
        @Fecha      date
)
AS
 
BEGIN

       SELECT o.[IdCompania], o.[Numero], o.[Fecha], o.[IdTipDoc], t.Descripcion as DescTipDoc, 
	          o.[Origen], o.[IdConcepto], c.Descripcion as DescConcepto, o.[Comentario], o.[Importe], o.NoCuenta, o.[Estado], 
              DescEstado = e.DescEstado, Beneficiario 
         FROM [dbo].[IgOperaciones] o inner join viE_estados      e on o.Estado = e.IdEstado
		                              inner join igConceptos      c on c.idCompania = o.idcompania and o.IdConcepto = c.IdConcepto 
		                              inner join igTipoDocumentos t on t.idCompania = o.idcompania and o.IdTipDoc = t.IdTipDoc 
        WHERE (o.[Numero] = @Numero or @Numero = 0) 
		  and (o.[Fecha] = @Fecha or @Fecha = '2999-12-31')
          and o.idCompania = @IdCompania 

END


GO

-- ============================================================
-- sp_ig_Operaciones_list_Periodo  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_ig_Operaciones_list_Periodo]
(
      @IdCompania  int, 
      @Ano         int, 
      @Mes         int, 
      @NoCuenta    nvarchar(16) 
)
AS
BEGIN

       SELECT o.[IdCompania], o.[Numero], o.[Fecha], 
	          o.[Origen], DescOrigen, 
              o.[IdTipDoc], t.Descripcion as DescTipDoc, 
              o.[IdConcepto], c.Descripcion as Descripcion, o.[Comentario], 
		      IIF(o.origen = 1, o.importe, 0) as Ingresos, 
              IIF(o.origen = 2, o.importe, 0) as Gastos,
		      o.NoCuenta, o.[Estado], DescEstado,
			  Beneficiario
         FROM [dbo].[IgOperaciones] o inner join viE_estados  e     on o.Estado = e.IdEstado
                                      inner join viC_Origenes s     on o.Origen = s.IdOrigen 
		                              inner join igConceptos c      on c.IdCompania = o.idcompania and c.IdConcepto = o.idConcepto
		                              inner join igTipoDocumentos t on t.idCompania = o.idcompania and o.IdTipDoc = t.IdTipDoc 
        WHERE (o.NoCuenta = @NoCuenta or @NoCuenta = 'T')
		  and (Month(o.fecha) = @Mes or @mes = 0)
		  and (Year(o.fecha) = @Ano or @Ano = 0)
		  and o.idCompania = @IdCompania 
		ORDER BY o.fecha, Numero, Origen

END
 

GO

-- ============================================================
-- sp_ig_Operaciones_Mant  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_ig_Operaciones_Mant]
( 
      @IdCompania      int,
      @Numero          int,
      @Fecha           date,
      @IdTipDoc        nchar(2),
      @Origen          int,
      @IdConcepto      int,
      @Comentario      nvarchar(250),
      @Importe         decimal(18,2),
      @NoCuenta        nvarchar(16),
      @Estado          nchar(1), 
	  @Beneficiario    nvarchar(100)
)
AS
BEGIN
  BEGIN TRY
     if (select count(*) from [dbo].[IgOperaciones]  where Numero = @Numero and Fecha = @Fecha  and idcompania = @IdCompania ) = 0 begin 
 
        INSERT INTO [dbo].[IgOperaciones] 
		       ([IdCompania], [Numero], [Fecha], [IdTipDoc], [Origen], [IdConcepto], [Comentario], [Importe], [NoCuenta], [Estado], Beneficiario) 
        VALUES (@IdCompania, @Numero, @Fecha, @IdTipDoc, @Origen, @IdConcepto, @Comentario, @Importe, @NoCuenta, @Estado, @Beneficiario)
   
     end 
     else begin 
 
         UPDATE [dbo].[IgOperaciones]
            SET [IdTipDoc] = @IdTipDoc
			  , [Origen] = @Origen
			  , [IdConcepto] = @IdConcepto
			  , [Comentario] = @Comentario
			  , [Importe] = @Importe
			  , [NoCuenta] = @NoCuenta
			  , [Estado] = @Estado 
			  , [Beneficiario] = @Beneficiario 
          where Numero = @Numero 
		    and Fecha = @Fecha 
			and idcompania = @IdCompania
 
     end 
   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[sp_ig_Operaciones_Mant]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END

GO

-- ============================================================
-- sp_ig_Operaciones_upd  (P)
-- ============================================================

 
CREATE PROCEDURE [dbo].[sp_ig_Operaciones_upd]
( 
      @IdCompania      int,
      @Numero          int,
      @Fecha           date,
      @IdTipDoc        nchar(2),
      @Origen          int,
      @IdConcepto      int,
      @Comentario      nvarchar(250),
      @Importe         decimal(18,2),
      @NoCuenta        nvarchar(16),
      @Estado          nchar(1), 
	  @Beneficiario    nvarchar(100)
)
AS
BEGIN
  BEGIN TRY

         UPDATE [dbo].[IgOperaciones]
            SET [IdTipDoc] = @IdTipDoc
			  , [Origen] = @Origen
			  , [IdConcepto] = @IdConcepto
			  , [Comentario] = @Comentario
			  , [Importe] = @Importe
			  , [NoCuenta] = @NoCuenta
			  , [Estado] = @Estado 
			  , [Beneficiario] = @Beneficiario 
          where Numero = @Numero 
		    and Fecha = @Fecha 
			and idcompania = @IdCompania

   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[sp_ig_Operaciones_upd]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END

GO

-- ============================================================
-- sp_ig_rpt_Dias  (P)
-- ============================================================

 
 CREATE PROCEDURE [dbo].[sp_ig_rpt_Dias]
(
	@pCompania int, 
	@pCuenta nvarchar(16), 
    @pFecha date 
)
AS

     SELECT f.idConcepto, tf.descripcion, 
	        sum(CASE WHEN day(f.Fecha) =  1 THEN f.importe ELSE 0 END) AS m01, 
	        sum(CASE WHEN day(f.Fecha) =  2 THEN f.importe ELSE 0 END) AS m02, 
	        sum(CASE WHEN day(f.Fecha) =  3 THEN f.importe ELSE 0 END) AS m03, 
	        sum(CASE WHEN day(f.Fecha) =  4 THEN f.importe ELSE 0 END) AS m04, 
	        sum(CASE WHEN day(f.Fecha) =  5 THEN f.importe ELSE 0 END) AS m05, 
	        sum(CASE WHEN day(f.Fecha) =  6 THEN f.importe ELSE 0 END) AS m06, 
	        sum(CASE WHEN day(f.Fecha) =  7 THEN f.importe ELSE 0 END) AS m07, 
	        sum(CASE WHEN day(f.Fecha) =  8 THEN f.importe ELSE 0 END) AS m08, 
	        sum(CASE WHEN day(f.Fecha) =  9 THEN f.importe ELSE 0 END) AS m09, 
	        sum(CASE WHEN day(f.Fecha) = 10 THEN f.importe ELSE 0 END) AS m10, 
	        sum(CASE WHEN day(f.Fecha) = 11 THEN f.importe ELSE 0 END) AS m11, 
	        sum(CASE WHEN day(f.Fecha) = 12 THEN f.importe ELSE 0 END) AS m12, 
	        sum(CASE WHEN day(f.Fecha) = 13 THEN f.importe ELSE 0 END) AS m13, 
	        sum(CASE WHEN day(f.Fecha) = 14 THEN f.importe ELSE 0 END) AS m14, 
	        sum(CASE WHEN day(f.Fecha) = 15 THEN f.importe ELSE 0 END) AS m15, 
	        sum(CASE WHEN day(f.Fecha) = 16 THEN f.importe ELSE 0 END) AS m16, 
	        sum(CASE WHEN day(f.Fecha) = 17 THEN f.importe ELSE 0 END) AS m17, 
	        sum(CASE WHEN day(f.Fecha) = 18 THEN f.importe ELSE 0 END) AS m18, 
	        sum(CASE WHEN day(f.Fecha) = 19 THEN f.importe ELSE 0 END) AS m19, 
	        sum(CASE WHEN day(f.Fecha) = 20 THEN f.importe ELSE 0 END) AS m20, 
	        sum(CASE WHEN day(f.Fecha) = 21 THEN f.importe ELSE 0 END) AS m21, 
	        sum(CASE WHEN day(f.Fecha) = 22 THEN f.importe ELSE 0 END) AS m22, 
	        sum(CASE WHEN day(f.Fecha) = 23 THEN f.importe ELSE 0 END) AS m23, 
	        sum(CASE WHEN day(f.Fecha) = 24 THEN f.importe ELSE 0 END) AS m24, 
	        sum(CASE WHEN day(f.Fecha) = 25 THEN f.importe ELSE 0 END) AS m25, 
	        sum(CASE WHEN day(f.Fecha) = 26 THEN f.importe ELSE 0 END) AS m26, 
	        sum(CASE WHEN day(f.Fecha) = 27 THEN f.importe ELSE 0 END) AS m27, 
	        sum(CASE WHEN day(f.Fecha) = 28 THEN f.importe ELSE 0 END) AS m28, 
	        sum(CASE WHEN day(f.Fecha) = 29 THEN f.importe ELSE 0 END) AS m29, 
	        sum(CASE WHEN day(f.Fecha) = 30 THEN f.importe ELSE 0 END) AS m30, 
	        sum(CASE WHEN day(f.Fecha) = 31 THEN f.importe ELSE 0 END) AS m31, 
	        sum(f.importe) as Total 
	   FROM igoperaciones f inner join igConceptos  tf on tf.IdConcepto  = f.IdConcepto 
	  where f.IdTipDoc = 'DP' 
	    and f.NoCuenta = @pCuenta
	    and Month(f.Fecha) = month(@pFecha)
	    and year(f.Fecha) = year(@pFecha) 
		and f.IdCompania = @pCompania
	  group by f.IdConcepto, tf.Descripcion
     UNION
	 SELECT f.idConcepto, tf.descripcion,
	        sum(CASE WHEN day(f.Fecha) =  1 THEN f.importe ELSE 0 END) AS m01, 
	        sum(CASE WHEN day(f.Fecha) =  2 THEN f.importe ELSE 0 END) AS m02, 
	        sum(CASE WHEN day(f.Fecha) =  3 THEN f.importe ELSE 0 END) AS m03, 
	        sum(CASE WHEN day(f.Fecha) =  4 THEN f.importe ELSE 0 END) AS m04, 
	        sum(CASE WHEN day(f.Fecha) =  5 THEN f.importe ELSE 0 END) AS m05, 
	        sum(CASE WHEN day(f.Fecha) =  6 THEN f.importe ELSE 0 END) AS m06, 
	        sum(CASE WHEN day(f.Fecha) =  7 THEN f.importe ELSE 0 END) AS m07, 
	        sum(CASE WHEN day(f.Fecha) =  8 THEN f.importe ELSE 0 END) AS m08, 
	        sum(CASE WHEN day(f.Fecha) =  9 THEN f.importe ELSE 0 END) AS m09, 
	        sum(CASE WHEN day(f.Fecha) = 10 THEN f.importe ELSE 0 END) AS m10, 
	        sum(CASE WHEN day(f.Fecha) = 11 THEN f.importe ELSE 0 END) AS m11, 
	        sum(CASE WHEN day(f.Fecha) = 12 THEN f.importe ELSE 0 END) AS m12, 
	        sum(CASE WHEN day(f.Fecha) = 13 THEN f.importe ELSE 0 END) AS m13, 
	        sum(CASE WHEN day(f.Fecha) = 14 THEN f.importe ELSE 0 END) AS m14, 
	        sum(CASE WHEN day(f.Fecha) = 15 THEN f.importe ELSE 0 END) AS m15, 
	        sum(CASE WHEN day(f.Fecha) = 16 THEN f.importe ELSE 0 END) AS m16, 
	        sum(CASE WHEN day(f.Fecha) = 17 THEN f.importe ELSE 0 END) AS m17, 
	        sum(CASE WHEN day(f.Fecha) = 18 THEN f.importe ELSE 0 END) AS m18, 
	        sum(CASE WHEN day(f.Fecha) = 19 THEN f.importe ELSE 0 END) AS m19, 
	        sum(CASE WHEN day(f.Fecha) = 20 THEN f.importe ELSE 0 END) AS m20, 
	        sum(CASE WHEN day(f.Fecha) = 21 THEN f.importe ELSE 0 END) AS m21, 
	        sum(CASE WHEN day(f.Fecha) = 22 THEN f.importe ELSE 0 END) AS m22, 
	        sum(CASE WHEN day(f.Fecha) = 23 THEN f.importe ELSE 0 END) AS m23, 
	        sum(CASE WHEN day(f.Fecha) = 24 THEN f.importe ELSE 0 END) AS m24, 
	        sum(CASE WHEN day(f.Fecha) = 25 THEN f.importe ELSE 0 END) AS m25, 
	        sum(CASE WHEN day(f.Fecha) = 26 THEN f.importe ELSE 0 END) AS m26, 
	        sum(CASE WHEN day(f.Fecha) = 27 THEN f.importe ELSE 0 END) AS m27, 
	        sum(CASE WHEN day(f.Fecha) = 28 THEN f.importe ELSE 0 END) AS m28, 
	        sum(CASE WHEN day(f.Fecha) = 29 THEN f.importe ELSE 0 END) AS m29, 
	        sum(CASE WHEN day(f.Fecha) = 30 THEN f.importe ELSE 0 END) AS m30, 
	        sum(CASE WHEN day(f.Fecha) = 31 THEN f.importe ELSE 0 END) AS m31, 
	        sum(f.importe) as Total 
	   FROM igoperaciones f inner join igConceptos  tf on tf.IdConcepto  = f.IdConcepto 
	  where f.IdTipDoc = 'DP' 
	    and f.NoCuenta = @pCuenta
	    and Month(f.Fecha) = month(@pFecha)
	    and year(f.Fecha) = year(@pFecha) 
		and f.IdCompania = @pCompania
	  group by f.IdConcepto, tf.Descripcion
	  	   	   

GO

-- ============================================================
-- sp_ig_rpt_Mes  (P)
-- ============================================================

 
CREATE PROCEDURE [dbo].[sp_ig_rpt_Mes]
(
	@pCompania int, 
	@pCuenta   nvarchar(16),
    @pDesde    date, 
    @pHasta    date 
)
AS
     SELECT 'A' as TIPO, ' ' as CHEQUE, ' ' as FECHA, f.IdConcepto as Concepto, tf.Descripcion as DESCRIPCION, sum(f.importe) INGRESOS, 0 GASTOS
	   FROM igoperaciones f inner join igConceptos  tf on tf.IdConcepto  = f.IdConcepto 
	  where f.IdTipDoc = 'DP'  
	    and (f.fecha between @pDesde and @pHasta) 
		and f.NoCuenta = @pCuenta 
		and f.IdCompania = @pCompania
	  group by f.IdConcepto, Descripcion
     UNION
	 SELECT 'G' as TIPO, f.Numero as CHEQUE, f.Fecha as FECHA, f.idConcepto as Concepto, tf.Descripcion as DESCRIPCION, 0 INGRESOS, f.importe GASTOS
	   FROM igoperaciones f inner join igConceptos  tf on tf.IdConcepto  = f.IdConcepto 
	  where f.IdTipDoc = 'CK'  
	    and (f.fecha between @pDesde and @pHasta) 
		and f.NoCuenta = @pCuenta 
		and f.IdCompania = @pCompania


GO

-- ============================================================
-- sp_ig_Tipodocumentos_est  (P)
-- ============================================================

 
CREATE PROCEDURE [dbo].[sp_ig_Tipodocumentos_est]
(
        @IdCompania int,
        @IdTipDoc   nchar(2),
        @Estado     nchar(1)
)
AS
 
BEGIN
  BEGIN TRY
 
           UPDATE [dbo].[IgTipodocumentos] 
              SET [Estado] = @Estado 
            WHERE [IdTipDoc] = @IdTipDoc
              AND idCompania = @IdCompania
 
   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[sp_ig_Tipodocumentos_est]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END

GO

-- ============================================================
-- sp_ig_Tipodocumentos_ins  (P)
-- ============================================================

 
CREATE PROCEDURE [dbo].[sp_ig_Tipodocumentos_ins]
( 
    @IdCompania   int, 
    @IdTipDoc     nchar(2), 
    @Descripcion  nvarchar(40), 
    @Estado       nchar(1) 
)
AS
BEGIN
  BEGIN TRY

        INSERT INTO [dbo].[IgTipodocumentos] 
		       ([IdCompania], [IdTipDoc], [Descripcion], [Estado]) 
        VALUES (@IdCompania, @IdTipDoc, @Descripcion, @Estado)

   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[sp_ig_Tipodocumentos_ins]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END

GO

-- ============================================================
-- sp_ig_Tipodocumentos_list_edit  (P)
-- ============================================================



CREATE PROCEDURE [dbo].[sp_ig_Tipodocumentos_list_edit]
(
        @IdCompania int,
        @IdTipDoc nchar(2)
)
AS
 
BEGIN
 
   SELECT [IdCompania], [IdTipDoc], [Descripcion], [Estado], DescEstado
     FROM [dbo].[IgTipodocumentos] inner join viE_estados on igTipodocumentos.Estado = vie_estados.IdEstado
    WHERE idCompania = @IdCompania 
	  and ([IdTipDoc] = @IdTipDoc or @IdTipDoc = 'T') 
 
END

GO

-- ============================================================
-- sp_ig_Tipodocumentos_Mant  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_ig_Tipodocumentos_Mant]
( 
    @IdCompania   int, 
    @IdTipDoc     nchar(2), 
    @Descripcion  nvarchar(40), 
    @Estado       nchar(1) 
)
AS
BEGIN
  BEGIN TRY
     if (select count(*) from [dbo].[IgTipodocumentos]  where IdTipDoc = @IdTipDoc and idcompania = @IdCompania ) = 0 begin 
 
        INSERT INTO [dbo].[IgTipodocumentos] 
		       ([IdCompania], [IdTipDoc], [Descripcion], [Estado]) 
        VALUES (@IdCompania, @IdTipDoc, @Descripcion, @Estado)
   
     end 
     else begin 
 
         UPDATE [dbo].[IgTipodocumentos]
            SET [Descripcion] = @Descripcion
			  , [Estado] = @Estado 
          WHERE IdTipDoc = @IdTipDoc 
		    AND idcompania = @IdCompania
 
     end 
   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[sp_ig_Tipodocumentos_Mant]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END

GO

-- ============================================================
-- sp_ig_Tipodocumentos_upd  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_ig_Tipodocumentos_upd]
( 
    @IdCompania   int, 
    @IdTipDoc     nchar(2), 
    @Descripcion  nvarchar(40), 
    @Estado       nchar(1) 
)
AS
BEGIN
  BEGIN TRY
 
         UPDATE [dbo].[IgTipodocumentos]
            SET [Descripcion] = @Descripcion
			  , [Estado] = @Estado 
          WHERE IdTipDoc = @IdTipDoc 
		    AND idcompania = @IdCompania

   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[sp_ig_Tipodocumentos_upd]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

   END CATCH
 
   RETURN @@ERROR 
 
END
 

GO

-- ============================================================
-- sp_igop_rpt_Anos_Rodaje  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_igop_rpt_Anos_Rodaje]
(
	@pCompania   int, 
	@pCuenta     nvarchar(16),
    @pDesde      date,
    @pHasta      date
)
AS

  --   SELECT 1 as grupo, 'RC' as Tipo, tf.DescCodigo as Descripcion, 
	        --sum(CASE WHEN Month(f.Fecha) = '01' THEN f.importe ELSE 0 END) AS ENERO, 
	        --sum(CASE WHEN Month(f.Fecha) = '02' THEN f.importe ELSE 0 END) AS FEBRERO, 
	        --sum(CASE WHEN Month(f.Fecha) = '03' THEN f.importe ELSE 0 END) AS MARZO, 
	        --sum(CASE WHEN Month(f.Fecha) = '04' THEN f.importe ELSE 0 END) AS ABRIL, 
	        --sum(CASE WHEN Month(f.Fecha) = '05' THEN f.importe ELSE 0 END) AS MAYO, 
	        --sum(CASE WHEN Month(f.Fecha) = '06' THEN f.importe ELSE 0 END) AS JUNIO, 
	        --sum(CASE WHEN Month(f.Fecha) = '07' THEN f.importe ELSE 0 END) AS JULIO, 
	        --sum(CASE WHEN Month(f.Fecha) = '08' THEN f.importe ELSE 0 END) AS AGOSTO, 
	        --sum(CASE WHEN Month(f.Fecha) = '09' THEN f.importe ELSE 0 END) AS SEPTIEMBRE, 
	        --sum(CASE WHEN Month(f.Fecha) = '10' THEN f.importe ELSE 0 END) AS OCTUBRE, 
	        --sum(CASE WHEN Month(f.Fecha) = '11' THEN f.importe ELSE 0 END) AS NOVIEMBRE, 
	        --sum(CASE WHEN Month(f.Fecha) = '12' THEN f.importe ELSE 0 END) AS DICIEMBRE, 
	 --       sum(f.importe) AS TOTAL
	 --  FROM recibos f inner join viTipoFacturas tf on tf.IdCodigo = f.TipPago  
	 -- where f.TipPago = 4
	 --   and year(f.FecRecibo) = @pAno 
		--and f.IdCompania = @pCompania
  --    group by tf.DescCodigo
  --   UNION
	 SELECT 2 as grupo, f.IdTipDoc as Tipo, c.Descripcion, 
	        sum(CASE WHEN Month(f.Fecha) = '01' THEN f.importe ELSE 0 END) AS ENERO, 
	        sum(CASE WHEN Month(f.Fecha) = '02' THEN f.importe ELSE 0 END) AS FEBRERO, 
	        sum(CASE WHEN Month(f.Fecha) = '03' THEN f.importe ELSE 0 END) AS MARZO, 
	        sum(CASE WHEN Month(f.Fecha) = '04' THEN f.importe ELSE 0 END) AS ABRIL, 
	        sum(CASE WHEN Month(f.Fecha) = '05' THEN f.importe ELSE 0 END) AS MAYO, 
	        sum(CASE WHEN Month(f.Fecha) = '06' THEN f.importe ELSE 0 END) AS JUNIO, 
	        sum(CASE WHEN Month(f.Fecha) = '07' THEN f.importe ELSE 0 END) AS JULIO, 
	        sum(CASE WHEN Month(f.Fecha) = '08' THEN f.importe ELSE 0 END) AS AGOSTO, 
	        sum(CASE WHEN Month(f.Fecha) = '09' THEN f.importe ELSE 0 END) AS SEPTIEMBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '10' THEN f.importe ELSE 0 END) AS OCTUBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '11' THEN f.importe ELSE 0 END) AS NOVIEMBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '12' THEN f.importe ELSE 0 END) AS DICIEMBRE, 
	        sum(f.importe) AS TOTAL
	   FROM igOperaciones f, igConceptos c 
	  where c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania
	    and f.Origen = 1
	    and (f.NoCuenta = @pCuenta or @pCuenta = 'T')
	    and f.Fecha between @pDesde and @pHasta 
		and f.IdCompania = @pCompania
      group by f.IdTipDoc, c.Descripcion
     UNION
	 SELECT 3 as grupo, f.IdTipDoc as Tipo, c.Descripcion, 
	        sum(CASE WHEN Month(f.Fecha) = '01' THEN f.importe ELSE 0 END) AS ENERO, 
	        sum(CASE WHEN Month(f.Fecha) = '02' THEN f.importe ELSE 0 END) AS FEBRERO, 
	        sum(CASE WHEN Month(f.Fecha) = '03' THEN f.importe ELSE 0 END) AS MARZO, 
	        sum(CASE WHEN Month(f.Fecha) = '04' THEN f.importe ELSE 0 END) AS ABRIL, 
	        sum(CASE WHEN Month(f.Fecha) = '05' THEN f.importe ELSE 0 END) AS MAYO, 
	        sum(CASE WHEN Month(f.Fecha) = '06' THEN f.importe ELSE 0 END) AS JUNIO, 
	        sum(CASE WHEN Month(f.Fecha) = '07' THEN f.importe ELSE 0 END) AS JULIO, 
	        sum(CASE WHEN Month(f.Fecha) = '08' THEN f.importe ELSE 0 END) AS AGOSTO, 
	        sum(CASE WHEN Month(f.Fecha) = '09' THEN f.importe ELSE 0 END) AS SEPTIEMBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '10' THEN f.importe ELSE 0 END) AS OCTUBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '11' THEN f.importe ELSE 0 END) AS NOVIEMBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '12' THEN f.importe ELSE 0 END) AS DICIEMBRE, 
	        sum(f.importe) AS TOTAL
	   FROM igOperaciones f, igConceptos c 
	  where c.idconcepto = f.IdConcepto 
	    and f.Origen = 2
	    and (f.NoCuenta = @pCuenta or @pCuenta = 'T')
	    and f.Fecha between @pDesde and @pHasta 
		and c.idcompania = f.idcompania
		and f.IdCompania = @pCompania
      group by f.IdTipDoc, c.Descripcion

GO

-- ============================================================
-- sp_igop_rpt_Dias  (P)
-- ============================================================

CREATE PROCEDURE [dbo].[sp_igop_rpt_Dias]
(
	@pCompania int, 
	@pCuenta   nvarchar(16),
    @pAno      int, 
    @pMes      int 
)
AS

	 SELECT 2 as grupo, f.IdTipDoc as Tipo, c.Descripcion,
	        sum(CASE WHEN day(f.Fecha) =  1 THEN f.importe ELSE 0 END) AS Dia_01, 
	        sum(CASE WHEN day(f.Fecha) =  2 THEN f.importe ELSE 0 END) AS Dia_02, 
	        sum(CASE WHEN day(f.Fecha) =  3 THEN f.importe ELSE 0 END) AS Dia_03, 
	        sum(CASE WHEN day(f.Fecha) =  4 THEN f.importe ELSE 0 END) AS Dia_04, 
	        sum(CASE WHEN day(f.Fecha) =  5 THEN f.importe ELSE 0 END) AS Dia_05, 
	        sum(CASE WHEN day(f.Fecha) =  6 THEN f.importe ELSE 0 END) AS Dia_06, 
	        sum(CASE WHEN day(f.Fecha) =  7 THEN f.importe ELSE 0 END) AS Dia_07, 
	        sum(CASE WHEN day(f.Fecha) =  8 THEN f.importe ELSE 0 END) AS Dia_08, 
	        sum(CASE WHEN day(f.Fecha) =  9 THEN f.importe ELSE 0 END) AS Dia_09, 
	        sum(CASE WHEN day(f.Fecha) = 10 THEN f.importe ELSE 0 END) AS Dia_10, 
	        sum(CASE WHEN day(f.Fecha) = 11 THEN f.importe ELSE 0 END) AS Dia_11, 
	        sum(CASE WHEN day(f.Fecha) = 12 THEN f.importe ELSE 0 END) AS Dia_12, 
	        sum(CASE WHEN day(f.Fecha) = 13 THEN f.importe ELSE 0 END) AS Dia_13, 
	        sum(CASE WHEN day(f.Fecha) = 14 THEN f.importe ELSE 0 END) AS Dia_14, 
	        sum(CASE WHEN day(f.Fecha) = 15 THEN f.importe ELSE 0 END) AS Dia_15, 
	        sum(CASE WHEN day(f.Fecha) = 16 THEN f.importe ELSE 0 END) AS Dia_16, 
	        sum(CASE WHEN day(f.Fecha) = 17 THEN f.importe ELSE 0 END) AS Dia_17, 
	        sum(CASE WHEN day(f.Fecha) = 18 THEN f.importe ELSE 0 END) AS Dia_18, 
	        sum(CASE WHEN day(f.Fecha) = 19 THEN f.importe ELSE 0 END) AS Dia_19, 
	        sum(CASE WHEN day(f.Fecha) = 20 THEN f.importe ELSE 0 END) AS Dia_20, 
	        sum(CASE WHEN day(f.Fecha) = 21 THEN f.importe ELSE 0 END) AS Dia_21, 
	        sum(CASE WHEN day(f.Fecha) = 22 THEN f.importe ELSE 0 END) AS Dia_22, 
	        sum(CASE WHEN day(f.Fecha) = 23 THEN f.importe ELSE 0 END) AS Dia_23, 
	        sum(CASE WHEN day(f.Fecha) = 24 THEN f.importe ELSE 0 END) AS Dia_24, 
	        sum(CASE WHEN day(f.Fecha) = 25 THEN f.importe ELSE 0 END) AS Dia_25, 
	        sum(CASE WHEN day(f.Fecha) = 26 THEN f.importe ELSE 0 END) AS Dia_26, 
	        sum(CASE WHEN day(f.Fecha) = 27 THEN f.importe ELSE 0 END) AS Dia_27, 
	        sum(CASE WHEN day(f.Fecha) = 28 THEN f.importe ELSE 0 END) AS Dia_28, 
	        sum(CASE WHEN day(f.Fecha) = 29 THEN f.importe ELSE 0 END) AS Dia_29, 
	        sum(CASE WHEN day(f.Fecha) = 30 THEN f.importe ELSE 0 END) AS Dia_30, 
	        sum(CASE WHEN day(f.Fecha) = 31 THEN f.importe ELSE 0 END) AS Dia_31, 
	        sum(f.importe) as Total 
		   FROM igOperaciones f, igConceptos c 
		  where c.idconcepto = f.IdConcepto and f.Origen = 1 and f.NoCuenta = @pCuenta
		    and year(f.Fecha) = @pAno 
		    and month(f.Fecha) = @pMes 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
     UNION
	 SELECT 3 as grupo, f.IdTipDoc as Tipo, c.Descripcion,
	        sum(CASE WHEN day(f.Fecha) =  1 THEN f.importe ELSE 0 END) AS Dia_01, 
	        sum(CASE WHEN day(f.Fecha) =  2 THEN f.importe ELSE 0 END) AS Dia_02, 
	        sum(CASE WHEN day(f.Fecha) =  3 THEN f.importe ELSE 0 END) AS Dia_03, 
	        sum(CASE WHEN day(f.Fecha) =  4 THEN f.importe ELSE 0 END) AS Dia_04, 
	        sum(CASE WHEN day(f.Fecha) =  5 THEN f.importe ELSE 0 END) AS Dia_05, 
	        sum(CASE WHEN day(f.Fecha) =  6 THEN f.importe ELSE 0 END) AS Dia_06, 
	        sum(CASE WHEN day(f.Fecha) =  7 THEN f.importe ELSE 0 END) AS Dia_07, 
	        sum(CASE WHEN day(f.Fecha) =  8 THEN f.importe ELSE 0 END) AS Dia_08, 
	        sum(CASE WHEN day(f.Fecha) =  9 THEN f.importe ELSE 0 END) AS Dia_09, 
	        sum(CASE WHEN day(f.Fecha) = 10 THEN f.importe ELSE 0 END) AS Dia_10, 
	        sum(CASE WHEN day(f.Fecha) = 11 THEN f.importe ELSE 0 END) AS Dia_11, 
	        sum(CASE WHEN day(f.Fecha) = 12 THEN f.importe ELSE 0 END) AS Dia_12, 
	        sum(CASE WHEN day(f.Fecha) = 13 THEN f.importe ELSE 0 END) AS Dia_13, 
	        sum(CASE WHEN day(f.Fecha) = 14 THEN f.importe ELSE 0 END) AS Dia_14, 
	        sum(CASE WHEN day(f.Fecha) = 15 THEN f.importe ELSE 0 END) AS Dia_15, 
	        sum(CASE WHEN day(f.Fecha) = 16 THEN f.importe ELSE 0 END) AS Dia_16, 
	        sum(CASE WHEN day(f.Fecha) = 17 THEN f.importe ELSE 0 END) AS Dia_17, 
	        sum(CASE WHEN day(f.Fecha) = 18 THEN f.importe ELSE 0 END) AS Dia_18, 
	        sum(CASE WHEN day(f.Fecha) = 19 THEN f.importe ELSE 0 END) AS Dia_19, 
	        sum(CASE WHEN day(f.Fecha) = 20 THEN f.importe ELSE 0 END) AS Dia_20, 
	        sum(CASE WHEN day(f.Fecha) = 21 THEN f.importe ELSE 0 END) AS Dia_21, 
	        sum(CASE WHEN day(f.Fecha) = 22 THEN f.importe ELSE 0 END) AS Dia_22, 
	        sum(CASE WHEN day(f.Fecha) = 23 THEN f.importe ELSE 0 END) AS Dia_23, 
	        sum(CASE WHEN day(f.Fecha) = 24 THEN f.importe ELSE 0 END) AS Dia_24, 
	        sum(CASE WHEN day(f.Fecha) = 25 THEN f.importe ELSE 0 END) AS Dia_25, 
	        sum(CASE WHEN day(f.Fecha) = 26 THEN f.importe ELSE 0 END) AS Dia_26, 
	        sum(CASE WHEN day(f.Fecha) = 27 THEN f.importe ELSE 0 END) AS Dia_27, 
	        sum(CASE WHEN day(f.Fecha) = 28 THEN f.importe ELSE 0 END) AS Dia_28, 
	        sum(CASE WHEN day(f.Fecha) = 29 THEN f.importe ELSE 0 END) AS Dia_29, 
	        sum(CASE WHEN day(f.Fecha) = 30 THEN f.importe ELSE 0 END) AS Dia_30, 
	        sum(CASE WHEN day(f.Fecha) = 31 THEN f.importe ELSE 0 END) AS Dia_31, 
	        sum(f.importe) as Total 
		   FROM igOperaciones f, igConceptos c 
		  where c.idconcepto = f.IdConcepto and f.Origen = 2 and f.NoCuenta = @pCuenta
		    and year(f.Fecha) = @pAno 
		    and month(f.Fecha) = @pMes 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
	  	   	   

GO

-- ============================================================
-- sp_igop_rpt_Gastos  (P)
-- ============================================================













/****** Object:  StoredProcedure [dbo].[sp_igop_rpt_Gastos]    Script Date: 14/10/2023 9:36:28 p. m. ******/
CREATE PROCEDURE [dbo].[sp_igop_rpt_Gastos]
(
	@pCompania  int, 
	@pCuenta    nvarchar(16), 
    @pFecDesde  date, 
    @pFecHasta  date
)
AS

    SELECT f.Origen, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, 0 INGRESOS, f.importe GASTOS
	  FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
	 where f.Origen = 2
	   and (f.Fecha BETWEEN @pFecDesde and  @pFecHasta) 
	   and f.IdCompania = @pCompania
	 order by f.Fecha, f.IdTipDoc, f.Numero


GO

-- ============================================================
-- sp_igop_rpt_IngGas_Anual  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_igop_rpt_IngGas_Anual]
(
	@pCompania int, 
	@pCuenta   nvarchar(16),
    @pDesde    date,
    @pHasta    date
)
AS

begin
     SELECT 0 as GRUPO, 'BA' as TIPO, 'BALANCE ANTERIOR' as DESCRIPCION,
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pDesde) as varchar(4)) + '-12-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe, 100.00)) ELSE 0 END) AS DICIEMBRE,
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-01-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ENERO, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-02-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS FEBRERO, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-03-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MARZO, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-04-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ABRIL, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-05-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MAYO, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-06-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JUNIO, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-07-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JULIO, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-08-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS AGOSTO, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-09-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS SEPTIEMBRE, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-10-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS OCTUBRE, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-11-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS NOVIEMBRE, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-11-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS BALANCE
	   FROM igOperaciones f, igConceptos c 
	  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
	    and f.NoCuenta =  @pCuenta
	    and f.Fecha between @pDesde and @pHasta 
		and f.IdCompania = @pCompania
      group by f.IdCompania
     UNION   
	 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
	        sum(CASE WHEN Month(f.Fecha) = '12' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS DICIEMBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '01' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ENERO, 
	        sum(CASE WHEN Month(f.Fecha) = '02' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS FEBRERO, 
	        sum(CASE WHEN Month(f.Fecha) = '03' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MARZO, 
	        sum(CASE WHEN Month(f.Fecha) = '04' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ABRIL, 
	        sum(CASE WHEN Month(f.Fecha) = '05' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MAYO, 
	        sum(CASE WHEN Month(f.Fecha) = '06' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JUNIO, 
	        sum(CASE WHEN Month(f.Fecha) = '07' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JULIO, 
	        sum(CASE WHEN Month(f.Fecha) = '08' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS AGOSTO, 
	        sum(CASE WHEN Month(f.Fecha) = '09' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS SEPTIEMBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '10' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS OCTUBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '11' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS NOVIEMBRE, 
	        sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
	   FROM igOperaciones f, igConceptos c 
	  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
	    and f.Origen = 1
	    and f.NoCuenta =  @pCuenta
	    and f.Fecha between @pDesde and @pHasta 
		and f.IdCompania = @pCompania
      group by f.IdTipDoc, c.Descripcion
	  UNION
	 SELECT 2 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
	        sum(CASE WHEN Month(f.Fecha) = '12' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS DICIEMBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '01' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ENERO, 
	        sum(CASE WHEN Month(f.Fecha) = '02' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS FEBRERO, 
	        sum(CASE WHEN Month(f.Fecha) = '03' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MARZO, 
	        sum(CASE WHEN Month(f.Fecha) = '04' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ABRIL, 
	        sum(CASE WHEN Month(f.Fecha) = '05' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MAYO, 
	        sum(CASE WHEN Month(f.Fecha) = '06' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JUNIO, 
	        sum(CASE WHEN Month(f.Fecha) = '07' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JULIO, 
	        sum(CASE WHEN Month(f.Fecha) = '08' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS AGOSTO, 
	        sum(CASE WHEN Month(f.Fecha) = '09' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS SEPTIEMBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '10' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS OCTUBRE, 
	        sum(CASE WHEN Month(f.Fecha) = '11' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS NOVIEMBRE, 
	        sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
	   FROM igOperaciones f, igConceptos c 
	  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
	    and f.Origen = 2
	    and f.NoCuenta =  @pCuenta
	    and f.Fecha between @pDesde and @pHasta 
		and f.IdCompania = @pCompania
      group by f.IdTipDoc, c.Descripcion
end 

GO

-- ============================================================
-- sp_igop_rpt_IngGas_semestral  (P)
-- ============================================================













/****** Object:  StoredProcedure [dbo].[sp_igop_rpt_IngGas_semestral]    Script Date: 14/10/2023 9:36:28 p. m. ******/
 
CREATE PROCEDURE [dbo].[sp_igop_rpt_IngGas_semestral]
(
	@pCompania   int, 
	@pCuenta     nvarchar(16),
    @pDesde      date,
    @pHasta      date,
	@pSem        int
)
AS

begin
	if @pSem = 1 begin

		 SELECT 0 as GRUPO, 'BA' as TIPO, 'BALANCE ANTERIOR' as DESCRIPCION,
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pDesde) as varchar(4)) + '-12-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe, 100.00)) ELSE 0 END) AS DICIEMBRE,
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-01-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ENERO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-02-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS FEBRERO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-03-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MARZO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-04-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ABRIL, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-05-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MAYO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-05-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS BALANCE
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdCompania
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '12' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS DICIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '01' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ENERO, 
				sum(CASE WHEN Month(f.Fecha) = '02' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS FEBRERO, 
				sum(CASE WHEN Month(f.Fecha) = '03' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MARZO, 
				sum(CASE WHEN Month(f.Fecha) = '04' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ABRIL, 
				sum(CASE WHEN Month(f.Fecha) = '05' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MAYO, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, 'RODAJE ' AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '12' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS DICIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '01' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS ENERO, 
				sum(CASE WHEN Month(f.Fecha) = '02' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS FEBRERO, 
				sum(CASE WHEN Month(f.Fecha) = '03' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS MARZO, 
				sum(CASE WHEN Month(f.Fecha) = '04' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS ABRIL, 
				sum(CASE WHEN Month(f.Fecha) = '05' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS MAYO, 
				sum(dbo.fn_origen(f.Origen, f.importe)) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.IdConcepto = 2
			and (year(f.Fecha) > 202)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		  UNION
		 SELECT 2 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '12' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS DICIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '01' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ENERO, 
				sum(CASE WHEN Month(f.Fecha) = '02' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS FEBRERO, 
				sum(CASE WHEN Month(f.Fecha) = '03' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MARZO, 
				sum(CASE WHEN Month(f.Fecha) = '04' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ABRIL, 
				sum(CASE WHEN Month(f.Fecha) = '05' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MAYO, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 2
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
	end 
	else begin

		 SELECT 0 as GRUPO, 'BA' as TIPO, 'BALANCE ANTERIOR' as DESCRIPCION,
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-06-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JUNIO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-07-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JULIO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-08-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS AGOSTO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-09-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS SEPTIEMBRE, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-10-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS OCTUBRE, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-11-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS NOVIEMBRE, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-11-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS BALANCE
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdCompania
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '06' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JUNIO, 
				sum(CASE WHEN Month(f.Fecha) = '07' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JULIO, 
				sum(CASE WHEN Month(f.Fecha) = '08' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS AGOSTO, 
				sum(CASE WHEN Month(f.Fecha) = '09' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS SEPTIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '10' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS OCTUBRE, 
				sum(CASE WHEN Month(f.Fecha) = '11' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS NOVIEMBRE, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, 'RODAJE' AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '06' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS JUNIO, 
				sum(CASE WHEN Month(f.Fecha) = '07' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS JULIO, 
				sum(CASE WHEN Month(f.Fecha) = '08' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS AGOSTO, 
				sum(CASE WHEN Month(f.Fecha) = '09' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS SEPTIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '10' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END)  AS OCTUBRE, 
				sum(CASE WHEN Month(f.Fecha) = '11' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END)  AS NOVIEMBRE, 
				sum(dbo.fn_origen(f.Origen, f.importe)) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.IdConcepto = 2
			and (year(f.Fecha) > 202)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		  UNION
		 SELECT 2 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '06' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JUNIO, 
				sum(CASE WHEN Month(f.Fecha) = '07' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JULIO, 
				sum(CASE WHEN Month(f.Fecha) = '08' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS AGOSTO, 
				sum(CASE WHEN Month(f.Fecha) = '09' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS SEPTIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '10' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS OCTUBRE, 
				sum(CASE WHEN Month(f.Fecha) = '11' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS NOVIEMBRE, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 2
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion

	end

end 


GO

-- ============================================================
-- sp_igop_rpt_IngGas_trimestral  (P)
-- ============================================================

CREATE PROCEDURE [dbo].[sp_igop_rpt_IngGas_trimestral]
(
	@pCompania   int, 
	@pCuenta     nvarchar(16),
    @pDesde      date,
    @pHasta      date,
	@pTri        int

)
AS

begin
	if @ptri = 1 begin

		 SELECT 0 as GRUPO, 'BA' as TIPO, 'BALANCE ANTERIOR' as DESCRIPCION,
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pDesde) as varchar(4)) + '-12-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe, 100.00)) ELSE 0 END) AS DICIEMBRE,
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-01-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ENERO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-02-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS FEBRERO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-02-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS BALANCE
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdCompania
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '12' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS DICIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '01' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ENERO, 
				sum(CASE WHEN Month(f.Fecha) = '02' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS FEBRERO, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, 'RODAJE ' AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '12' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS DICIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '01' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS ENERO, 
				sum(CASE WHEN Month(f.Fecha) = '02' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS FEBRERO, 
				sum(dbo.fn_origen(f.Origen, f.importe)) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.IdConcepto = 2
			and (year(f.Fecha) > 202)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		  UNION
		 SELECT 2 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '12' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS DICIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '01' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ENERO, 
				sum(CASE WHEN Month(f.Fecha) = '02' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS FEBRERO, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 2
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion

	end
	else if @ptri = 2 begin

		 SELECT 0 as GRUPO, 'BA' as TIPO, 'BALANCE ANTERIOR' as DESCRIPCION,
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-03-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MARZO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-04-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ABRIL, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-05-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MAYO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-05-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS BALANCE
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdCompania
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '03' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MARZO, 
				sum(CASE WHEN Month(f.Fecha) = '04' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ABRIL, 
				sum(CASE WHEN Month(f.Fecha) = '05' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MAYO, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, 'RODAJE ' AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '03' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS MARZO, 
				sum(CASE WHEN Month(f.Fecha) = '04' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS ABRIL, 
				sum(CASE WHEN Month(f.Fecha) = '05' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS MAYO, 
				sum(dbo.fn_origen(f.Origen, f.importe)) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.IdConcepto = 2
			and (year(f.Fecha) > 202)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		  UNION
		 SELECT 2 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '03' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MARZO, 
				sum(CASE WHEN Month(f.Fecha) = '04' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS ABRIL, 
				sum(CASE WHEN Month(f.Fecha) = '05' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS MAYO, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 2
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion

	end
	else if @ptri = 3 begin

		 SELECT 0 as GRUPO, 'BA' as TIPO, 'BALANCE ANTERIOR' as DESCRIPCION,
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-06-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JUNIO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-07-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JULIO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-08-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS AGOSTO, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-08-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS BALANCE
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdCompania
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '06' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JUNIO, 
				sum(CASE WHEN Month(f.Fecha) = '07' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JULIO, 
				sum(CASE WHEN Month(f.Fecha) = '08' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS AGOSTO, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, 'RODAJE' AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '06' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS JUNIO, 
				sum(CASE WHEN Month(f.Fecha) = '07' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS JULIO, 
				sum(CASE WHEN Month(f.Fecha) = '08' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS AGOSTO, 
				sum(dbo.fn_origen(f.Origen, f.importe)) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.IdConcepto = 2
			and (year(f.Fecha) > 202)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		  UNION
		 SELECT 2 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '06' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JUNIO, 
				sum(CASE WHEN Month(f.Fecha) = '07' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS JULIO, 
				sum(CASE WHEN Month(f.Fecha) = '08' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS AGOSTO, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 2
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion

	end
	else 

		 SELECT 0 as GRUPO, 'BA' as TIPO, 'BALANCE ANTERIOR' as DESCRIPCION,
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-09-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS SEPTIEMBRE, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-10-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS OCTUBRE, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-11-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS NOVIEMBRE, 
				sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, CAST(year(@pHasta) as varchar(4)) + '-11-01'),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS BALANCE
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdCompania
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '09' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS SEPTIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '10' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS OCTUBRE, 
				sum(CASE WHEN Month(f.Fecha) = '11' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS NOVIEMBRE, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		 UNION   
		 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, 'RODAJE' AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '09' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END) AS SEPTIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '10' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END)  AS OCTUBRE, 
				sum(CASE WHEN Month(f.Fecha) = '11' THEN dbo.fn_origen(f.Origen, f.importe) ELSE 0 END)  AS NOVIEMBRE, 
				sum(dbo.fn_origen(f.Origen, f.importe)) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 1
			and f.IdConcepto = 2
			and (year(f.Fecha) > 202)
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion
		  UNION
		 SELECT 2 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
				sum(CASE WHEN Month(f.Fecha) = '09' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS SEPTIEMBRE, 
				sum(CASE WHEN Month(f.Fecha) = '10' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS OCTUBRE, 
				sum(CASE WHEN Month(f.Fecha) = '11' THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS NOVIEMBRE, 
				sum(dbo.fn_origen(f.Origen, isnull(f.importe,0))) AS TOTAL
		   FROM igOperaciones f, igConceptos c 
		  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
			and f.Origen = 2
			and f.NoCuenta =  @pCuenta
			and f.Fecha between @pDesde and @pHasta 
			and f.IdCompania = @pCompania
		  group by f.IdTipDoc, c.Descripcion

	end


GO

-- ============================================================
-- sp_igop_rpt_Ingresos  (P)
-- ============================================================

CREATE PROCEDURE [dbo].[sp_igop_rpt_Ingresos]
(
	@pCompania  int, 
	@pCuenta    nvarchar(16), 
    @pFecDesde  date, 
    @pFecHasta  date
)
AS
	SELECT f.Origen, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, f.importe INGRESOS, 0 GASTOS
	  FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
	 where f.Origen = 1
	   and (f.Fecha BETWEEN @pFecDesde and  @pFecHasta) 
	   and f.IdCompania = @pCompania
          order by f.Origen, f.IdTipDoc, f.idConcepto


GO

-- ============================================================
-- sp_igop_rpt_Mes  (P)
-- ============================================================

CREATE PROCEDURE [dbo].[sp_igop_rpt_Mes]
(
	@pCompania int, 
	@pCuenta   nvarchar(16),
    @pAno      int, 
    @pMes      int 
)
AS

    if @pCuenta =  '216' begin 

	  --   SELECT 1 as grupo, 'IR' as TIPO, 0 as DOCUMENTO, Max(f.FecRecibo) as FECHA, 0 as Concepto, tf.DescCodigo as DESCRIPCION, sum(f.importe) INGRESOS, 0 GASTOS
		 --  FROM recibos f inner join viTipoFacturas tf on tf.IdCodigo = f.TipPago  
		 -- where f.TipPago = 4 
		 --   and (year(f.FecRecibo) = @pAno and month(f.FecRecibo) = @pMes) 
			--and f.IdCompania = @pCompania
		 -- group by tf.descCodigo
	  --   UNION
		 SELECT 2 as grupo, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, f.importe INGRESOS, 0 GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 1
		    and (year(f.Fecha) = @pAno and month(f.Fecha) = @pMes) 
			and f.IdCompania = @pCompania
	     UNION
		 SELECT 3 as grupo, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, 0 INGRESOS, f.importe GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 2
		    and (year(f.Fecha) = @pAno and month(f.Fecha) = @pMes) 
			and f.IdCompania = @pCompania
			order by f.fecha
     end
     else if @pCuenta = '481' begin

	  --   SELECT 1 as grupo, 'IC' as TIPO, ' ' as DOCUMENTO, max(f.FecRecibo) as FECHA, ' ' as Concepto, tf.DescCodigo as DESCRIPCION, sum(f.importe) INGRESOS, 0 GASTOS
		 --  FROM recibos f inner join viTipoFacturas tf on tf.IdCodigo = f.TipPago  
		 -- where f.TipPago = 1 
		 --   and (year(f.FecRecibo) = @pAno and month(f.FecRecibo) = @pMes) 
			--and f.IdCompania = @pCompania
			--group by tf.descCodigo
		 --UNION
	  --   SELECT 2 as grupo, 'IP' as TIPO, ' ' as DOCUMENTO, max(f.FecRecibo) as FECHA, ' ' as Concepto, tf.DescCodigo as DESCRIPCION, sum(f.importe) INGRESOS, 0 GASTOS
		 --  FROM recibos f inner join viTipoFacturas tf on tf.IdCodigo = f.TipPago  
		 -- where f.TipPago = 2 
		 --   and (year(f.FecRecibo) = @pAno and month(f.FecRecibo) = @pMes) 
			--and f.IdCompania = @pCompania
			--group by tf.descCodigo
		 --UNION
		 SELECT 3 as grupo, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, f.importe INGRESOS, 0 GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 1
		    and (year(f.Fecha) = @pAno and month(f.Fecha) = @pMes) 
			and f.IdCompania = @pCompania
	     UNION
		 SELECT 4 as grupo, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, 0 INGRESOS, f.importe GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 2
		    and (year(f.Fecha) = @pAno and month(f.Fecha) = @pMes) 
			and f.IdCompania = @pCompania
			order by f.fecha
    
	end 
	else begin 

	  --   SELECT 1 as grupo, 'IR' as TIPO, 0 as DOCUMENTO, Max(f.FecRecibo) as FECHA, 0 as Concepto, tf.DescCodigo as DESCRIPCION, sum(f.importe) INGRESOS, 0 GASTOS
		 --  FROM recibos f inner join viTipoFacturas tf on tf.IdCodigo = f.TipPago  
		 -- where f.TipPago not in (1,2,4)  
		 --   and (year(f.FecRecibo) = @pAno and month(f.FecRecibo) = @pMes) 
			--and f.IdCompania = @pCompania
			--group by tf.descCodigo
	  --   UNION
		 SELECT 2 as grupo, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, f.importe INGRESOS, 0 GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 1
		    and (year(f.Fecha) = @pAno and month(f.Fecha) = @pMes) 
			and f.IdCompania = @pCompania
	     UNION
		 SELECT 3 as grupo, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, 0 INGRESOS, f.importe GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 2
		    and (year(f.Fecha) = @pAno and month(f.Fecha) = @pMes) 
			and f.IdCompania = @pCompania
			order by f.fecha
	
	end 

GO

-- ============================================================
-- sp_igop_rpt_Mes_Comb  (P)
-- ============================================================

CREATE PROCEDURE [dbo].[sp_igop_rpt_Mes_Comb]
(
	@pCompania int, 
	@pCuenta   nvarchar(16),
    @pAno      int, 
    @pMes      int 
)
AS

     SELECT 1 as grupo, 'IC' as TIPO, ' ' as DOCUMENTO, max(f.FecRecibo) as FECHA, ' ' as Concepto, tf.DescCodigo as DESCRIPCION, sum(f.importe) INGRESOS, 0 GASTOS
	   FROM recibos f inner join viTipoFacturas tf on tf.IdCodigo = f.TipPago  
	  where f.TipPago = 1 
		AND f.Estado <> 'I' 
	    and (year(f.FecRecibo) = @pAno and month(f.FecRecibo) = @pMes) 
		and f.IdCompania = @pCompania
		group by tf.descCodigo
	 UNION
     SELECT 2 as grupo, 'IP' as TIPO, ' ' as DOCUMENTO, max(f.FecRecibo) as FECHA, ' ' as Concepto, tf.DescCodigo as DESCRIPCION, sum(f.importe) INGRESOS, 0 GASTOS
	   FROM recibos f inner join viTipoFacturas tf on tf.IdCodigo = f.TipPago  
	  where f.TipPago = 2 
		AND f.Estado <> 'I' 
	    and (year(f.FecRecibo) = @pAno and month(f.FecRecibo) = @pMes) 
		and f.IdCompania = @pCompania
		group by tf.descCodigo
	 UNION
	 SELECT 3 as grupo, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, f.importe INGRESOS, 0 GASTOS
	   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
	  where f.NoCuenta = @pCuenta
	    and f.Origen = 1
	    and (year(f.Fecha) = @pAno and month(f.Fecha) = @pMes) 
		and f.IdCompania = @pCompania
     UNION
	 SELECT 4 as grupo, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, 0 INGRESOS, f.importe GASTOS
	   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
	  where f.NoCuenta = @pCuenta
	    and f.Origen = 2
	    and (year(f.Fecha) = @pAno and month(f.Fecha) = @pMes) 
		and f.IdCompania = @pCompania

GO

-- ============================================================
-- sp_igop_rpt_Mes_Rodaje  (P)
-- ============================================================

CREATE PROCEDURE [dbo].[sp_igop_rpt_Mes_Rodaje]
(
	@pCompania int, 
	@pCuenta   nvarchar(16), 
    @pAno      int, 
    @pMes      int  
)
AS

  --   SELECT 1 as grupo, 'IR' as TIPO, 0 as DOCUMENTO, Max(f.FecRecibo) as FECHA, 0 as Concepto, tf.DescCodigo as DESCRIPCION, sum(f.importe) INGRESOS, 0 GASTOS
	 --  FROM recibos f inner join viTipoFacturas tf on tf.IdCodigo = f.TipPago  
	 -- where f.TipPago = 4 
	 --   and (year(f.FecRecibo) = @pAno and month(f.FecRecibo) = @pMes) 
		--and f.IdCompania = @pCompania
		--group by tf.descCodigo
  --   UNION
	 SELECT 2 as grupo, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, f.importe INGRESOS, 0 GASTOS
	   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
	  where f.NoCuenta = @pCuenta
	    and f.Origen = 1
	    and (year(f.Fecha) = @pAno and month(f.Fecha) = @pMes) 
		and f.IdCompania = @pCompania
     UNION
	 SELECT 3 as grupo, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, 0 INGRESOS, f.importe GASTOS
	   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
	  where f.NoCuenta = @pCuenta
	    and f.Origen = 2
	    and (year(f.Fecha) = @pAno and month(f.Fecha) = @pMes) 
		and f.IdCompania = @pCompania


GO

-- ============================================================
-- sp_igop_rpt_Operaciones_Mes  (P)
-- ============================================================

create PROCEDURE [dbo].[sp_igop_rpt_Operaciones_Mes]
(
	@pCompania int, 
	@pCuenta   nvarchar(16), 
    @pFecha    date 
)
AS

     SELECT f.idConcepto, tf.descripcion, 
	        sum(CASE WHEN day(f.Fecha) =  1 THEN f.importe ELSE 0 END) AS m01, 
	        sum(CASE WHEN day(f.Fecha) =  2 THEN f.importe ELSE 0 END) AS m02, 
	        sum(CASE WHEN day(f.Fecha) =  3 THEN f.importe ELSE 0 END) AS m03, 
	        sum(CASE WHEN day(f.Fecha) =  4 THEN f.importe ELSE 0 END) AS m04, 
	        sum(CASE WHEN day(f.Fecha) =  5 THEN f.importe ELSE 0 END) AS m05, 
	        sum(CASE WHEN day(f.Fecha) =  6 THEN f.importe ELSE 0 END) AS m06, 
	        sum(CASE WHEN day(f.Fecha) =  7 THEN f.importe ELSE 0 END) AS m07, 
	        sum(CASE WHEN day(f.Fecha) =  8 THEN f.importe ELSE 0 END) AS m08, 
	        sum(CASE WHEN day(f.Fecha) =  9 THEN f.importe ELSE 0 END) AS m09, 
	        sum(CASE WHEN day(f.Fecha) = 10 THEN f.importe ELSE 0 END) AS m10, 
	        sum(CASE WHEN day(f.Fecha) = 11 THEN f.importe ELSE 0 END) AS m11, 
	        sum(CASE WHEN day(f.Fecha) = 12 THEN f.importe ELSE 0 END) AS m12, 
	        sum(CASE WHEN day(f.Fecha) = 13 THEN f.importe ELSE 0 END) AS m13, 
	        sum(CASE WHEN day(f.Fecha) = 14 THEN f.importe ELSE 0 END) AS m14, 
	        sum(CASE WHEN day(f.Fecha) = 15 THEN f.importe ELSE 0 END) AS m15, 
	        sum(CASE WHEN day(f.Fecha) = 16 THEN f.importe ELSE 0 END) AS m16, 
	        sum(CASE WHEN day(f.Fecha) = 17 THEN f.importe ELSE 0 END) AS m17, 
	        sum(CASE WHEN day(f.Fecha) = 18 THEN f.importe ELSE 0 END) AS m18, 
	        sum(CASE WHEN day(f.Fecha) = 19 THEN f.importe ELSE 0 END) AS m19, 
	        sum(CASE WHEN day(f.Fecha) = 20 THEN f.importe ELSE 0 END) AS m20, 
	        sum(CASE WHEN day(f.Fecha) = 21 THEN f.importe ELSE 0 END) AS m21, 
	        sum(CASE WHEN day(f.Fecha) = 22 THEN f.importe ELSE 0 END) AS m22, 
	        sum(CASE WHEN day(f.Fecha) = 23 THEN f.importe ELSE 0 END) AS m23, 
	        sum(CASE WHEN day(f.Fecha) = 24 THEN f.importe ELSE 0 END) AS m24, 
	        sum(CASE WHEN day(f.Fecha) = 25 THEN f.importe ELSE 0 END) AS m25, 
	        sum(CASE WHEN day(f.Fecha) = 26 THEN f.importe ELSE 0 END) AS m26, 
	        sum(CASE WHEN day(f.Fecha) = 27 THEN f.importe ELSE 0 END) AS m27, 
	        sum(CASE WHEN day(f.Fecha) = 28 THEN f.importe ELSE 0 END) AS m28, 
	        sum(CASE WHEN day(f.Fecha) = 29 THEN f.importe ELSE 0 END) AS m29, 
	        sum(CASE WHEN day(f.Fecha) = 30 THEN f.importe ELSE 0 END) AS m30, 
	        sum(CASE WHEN day(f.Fecha) = 31 THEN f.importe ELSE 0 END) AS m31, 
	        sum(f.importe) as Total 
	   FROM igoperaciones f inner join igConceptos  tf on tf.IdConcepto  = f.IdConcepto 
	  where f.IdTipDoc = 'DP' 
	    and f.NoCuenta = @pCuenta
	    and Month(f.Fecha) = month(@pFecha)
	    and year(f.Fecha) = year(@pFecha) 
		and f.NoCuenta = @pCuenta 
		and f.IdCompania = @pCompania
	  group by f.IdConcepto, tf.Descripcion
     UNION
	 SELECT f.idConcepto, tf.descripcion,
	        sum(CASE WHEN day(f.Fecha) =  1 THEN f.importe ELSE 0 END) AS m01, 
	        sum(CASE WHEN day(f.Fecha) =  2 THEN f.importe ELSE 0 END) AS m02, 
	        sum(CASE WHEN day(f.Fecha) =  3 THEN f.importe ELSE 0 END) AS m03, 
	        sum(CASE WHEN day(f.Fecha) =  4 THEN f.importe ELSE 0 END) AS m04, 
	        sum(CASE WHEN day(f.Fecha) =  5 THEN f.importe ELSE 0 END) AS m05, 
	        sum(CASE WHEN day(f.Fecha) =  6 THEN f.importe ELSE 0 END) AS m06, 
	        sum(CASE WHEN day(f.Fecha) =  7 THEN f.importe ELSE 0 END) AS m07, 
	        sum(CASE WHEN day(f.Fecha) =  8 THEN f.importe ELSE 0 END) AS m08, 
	        sum(CASE WHEN day(f.Fecha) =  9 THEN f.importe ELSE 0 END) AS m09, 
	        sum(CASE WHEN day(f.Fecha) = 10 THEN f.importe ELSE 0 END) AS m10, 
	        sum(CASE WHEN day(f.Fecha) = 11 THEN f.importe ELSE 0 END) AS m11, 
	        sum(CASE WHEN day(f.Fecha) = 12 THEN f.importe ELSE 0 END) AS m12, 
	        sum(CASE WHEN day(f.Fecha) = 13 THEN f.importe ELSE 0 END) AS m13, 
	        sum(CASE WHEN day(f.Fecha) = 14 THEN f.importe ELSE 0 END) AS m14, 
	        sum(CASE WHEN day(f.Fecha) = 15 THEN f.importe ELSE 0 END) AS m15, 
	        sum(CASE WHEN day(f.Fecha) = 16 THEN f.importe ELSE 0 END) AS m16, 
	        sum(CASE WHEN day(f.Fecha) = 17 THEN f.importe ELSE 0 END) AS m17, 
	        sum(CASE WHEN day(f.Fecha) = 18 THEN f.importe ELSE 0 END) AS m18, 
	        sum(CASE WHEN day(f.Fecha) = 19 THEN f.importe ELSE 0 END) AS m19, 
	        sum(CASE WHEN day(f.Fecha) = 20 THEN f.importe ELSE 0 END) AS m20, 
	        sum(CASE WHEN day(f.Fecha) = 21 THEN f.importe ELSE 0 END) AS m21, 
	        sum(CASE WHEN day(f.Fecha) = 22 THEN f.importe ELSE 0 END) AS m22, 
	        sum(CASE WHEN day(f.Fecha) = 23 THEN f.importe ELSE 0 END) AS m23, 
	        sum(CASE WHEN day(f.Fecha) = 24 THEN f.importe ELSE 0 END) AS m24, 
	        sum(CASE WHEN day(f.Fecha) = 25 THEN f.importe ELSE 0 END) AS m25, 
	        sum(CASE WHEN day(f.Fecha) = 26 THEN f.importe ELSE 0 END) AS m26, 
	        sum(CASE WHEN day(f.Fecha) = 27 THEN f.importe ELSE 0 END) AS m27, 
	        sum(CASE WHEN day(f.Fecha) = 28 THEN f.importe ELSE 0 END) AS m28, 
	        sum(CASE WHEN day(f.Fecha) = 29 THEN f.importe ELSE 0 END) AS m29, 
	        sum(CASE WHEN day(f.Fecha) = 30 THEN f.importe ELSE 0 END) AS m30, 
	        sum(CASE WHEN day(f.Fecha) = 31 THEN f.importe ELSE 0 END) AS m31, 
	        sum(f.importe) as Total 
	   FROM igoperaciones f inner join igConceptos  tf on tf.IdConcepto  = f.IdConcepto 
	  where f.IdTipDoc = 'DP' 
	    and f.NoCuenta = @pCuenta
	    and Month(f.Fecha) = month(@pFecha)
	    and year(f.Fecha) = year(@pFecha) 
		and f.NoCuenta = @pCuenta 
 		and f.IdCompania = @pCompania
	  group by f.IdConcepto, tf.Descripcion
	  	   	   

GO

-- ============================================================
-- sp_igop_rpt_Periodo  (P)
-- ============================================================

CREATE PROCEDURE [dbo].[sp_igop_rpt_Periodo]
(
	@pCompania  int, 
	@pCuenta    nvarchar(16), 
    @pFecDesde  date, 
    @pFecHasta  date 
)
AS

    if @pCuenta =  '216' begin 

		 SELECT f.Origen, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, f.importe INGRESOS, 0 GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 1
		    and (f.Fecha BETWEEN @pFecDesde and  @pFecHasta) 
			and f.IdCompania = @pCompania
	     UNION 
		 SELECT f.Origen, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, 0 INGRESOS, f.importe GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 2
		    and (f.Fecha BETWEEN @pFecDesde and  @pFecHasta) 
			and f.IdCompania = @pCompania
          order by f.Fecha, f.IdTipDoc, f.Numero

     end
     else if @pCuenta = '481' begin

		 SELECT f.Origen, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, f.importe INGRESOS, 0 GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 1
		    and (f.Fecha BETWEEN @pFecDesde and  @pFecHasta) 
			and f.IdCompania = @pCompania
	     UNION 
		 SELECT f.Origen, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, 0 INGRESOS, f.importe GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 2
		    and (f.Fecha BETWEEN @pFecDesde and  @pFecHasta) 
			and f.IdCompania = @pCompania
          order by f.Fecha, f.IdTipDoc, f.Numero
    
	end 
	else begin 

		 SELECT f.Origen, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, f.importe INGRESOS, 0 GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 1
		    and (f.Fecha BETWEEN @pFecDesde and  @pFecHasta) 
			and f.IdCompania = @pCompania
	     UNION 
		 SELECT f.Origen, f.IdTipDoc as TIPO, f.Numero as DOCUMENTO, f.Fecha as FECHA, f.idConcepto as Concepto, c.Descripcion as DESCRIPCION, 0 INGRESOS, f.importe GASTOS
		   FROM igOperaciones f inner join igConceptos c on c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania 
		  where f.NoCuenta = @pCuenta
		    and f.Origen = 2
		    and (f.Fecha BETWEEN @pFecDesde and  @pFecHasta) 
			and f.IdCompania = @pCompania
          order by f.Fecha, f.IdTipDoc, f.Numero
	end 

GO

-- ============================================================
-- sp_igop_rpt_Semestral  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[sp_igop_rpt_Semestral]
(
	@pCompania int, 
	@pCuenta   nvarchar(16),
    @pf1       date,
    @pf2       date
)
AS

  	 SELECT 0 as GRUPO, 'BA' as TIPO, 'BALANCE ANTERIOR' as DESCRIPCION,
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, FORMAT(DATEADD(MONTH, 1, @pf1), 'yyyy-MM-01')),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M01,
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, FORMAT(DATEADD(MONTH, 2, @pf1), 'yyyy-MM-01')),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M02, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, FORMAT(DATEADD(MONTH, 3, @pf1), 'yyyy-MM-01')),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M03, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, FORMAT(DATEADD(MONTH, 4, @pf1), 'yyyy-MM-01')),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M04, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, FORMAT(DATEADD(MONTH, 5, @pf1), 'yyyy-MM-01')),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M05, 
	        sum(CASE WHEN f.Fecha <= EOMONTH(CONVERT(DATE, FORMAT(DATEADD(MONTH, 6, @pf1), 'yyyy-MM-01')),-1) THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M06
	   FROM igOperaciones f, igConceptos c 
	  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
	    and f.NoCuenta =  @pCuenta
	    and year(f.Fecha) <= year(@pf2)
	    and month(f.Fecha) between month(@pf1) and month(@pf2) 
		and f.IdCompania = @pCompania
      group by f.IdCompania
     UNION   
	 SELECT 1 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+0 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M01, 
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+1 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M02, 
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+2 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M03, 
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+3 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M04, 
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+4 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M05, 
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+5 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M06
	   FROM igOperaciones f, igConceptos c 
	  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
	    and f.Origen = 1
	    and f.NoCuenta =  @pCuenta
	    and year(f.Fecha) = year(@pf2)
	    and month(f.Fecha) between month(@pf1) and month(@pf2) 
		and f.IdCompania = @pCompania
      group by f.IdTipDoc, c.Descripcion
	  UNION
	 SELECT 2 as GRUPO, f.IdTipDoc as TIPO, c.Descripcion AS DESCRIPCION,
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+0 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M01, 
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+1 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M02, 
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+2 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M03, 
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+3 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M04, 
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+4 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M05, 
	        sum(CASE WHEN Month(f.Fecha) = month(@pf1)+5 THEN dbo.fn_origen(f.Origen, isnull(f.importe,0)) ELSE 0 END) AS M06
	   FROM igOperaciones f, igConceptos c 
	  where (c.idconcepto = f.IdConcepto and c.idcompania = f.idcompania)
	    and f.Origen = 2
	    and f.NoCuenta =  @pCuenta
	    and year(f.Fecha) = year(@pf2)
	    and month(f.Fecha) between month(@pf1) and month(@pf2) 
		and f.IdCompania = @pCompania
      group by f.IdTipDoc, c.Descripcion;


GO

-- ============================================================
-- sp_igop_Tipodocumentos_list_edit  (P)
-- ============================================================














CREATE PROCEDURE [dbo].[sp_igop_Tipodocumentos_list_edit]
(
        @IdCompania int,
        @IdTipDoc nchar(2)
)
AS
 
BEGIN
 
   SELECT [IdCompania], [IdTipDoc], [Descripcion], [Estado], DescEstado
     FROM [dbo].[IgTipodocumentos] inner join viE_estados on igTipodocumentos.Estado = vie_estados.IdEstado
    WHERE idCompania = @IdCompania 
	  and ([IdTipDoc] = @IdTipDoc or @IdTipDoc = 'T') 
 
END

GO

-- ============================================================
-- spIgOperaciones_Anulacion  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[spIgOperaciones_Anulacion]
( 
      @IdCompania      int,
      @Numero          int,
      @Fecha           date,
      @Comentario      nvarchar(250),
      @Estado          nchar(1) 
)
AS
BEGIN
  BEGIN TRY

         UPDATE [dbo].[igOperaciones]
            SET [Comentario] = @Comentario
			  , [Estado] = @Estado 
          where Numero = @Numero 
		    and Fecha = @Fecha 
			and idcompania = @IdCompania

   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), 'spIgOperaciones_Anulacion', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

	    RETURN @@ERROR 

   END CATCH
 
   RETURN 0 
 
END

GO

-- ============================================================
-- spIgOperaciones_Insert  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[spIgOperaciones_Insert]
( 
      @IdCompania      int,
      @Numero          int,
      @Fecha           date,
      @IdTipDoc        nchar(2),
      @Origen          int,
      @IdConcepto      int,
      @Comentario      nvarchar(250),
      @Importe         decimal(18,2),
      @NoCuenta        nvarchar(16),
      @Estado          nchar(1),
	  @Beneficiario    nvarchar(100)
)
AS
BEGIN
  BEGIN TRY
 
        INSERT INTO [dbo].[igOperaciones] 
		       ([IdCompania], [Numero], [Fecha], [IdTipDoc], [Origen], [IdConcepto], [Comentario], [Importe], [NoCuenta], [Estado], Beneficiario) 
        VALUES (@IdCompania, @Numero, @Fecha, @IdTipDoc, @Origen, @IdConcepto, @Comentario, @Importe, @NoCuenta, @Estado, @Beneficiario)

   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), 'spIgOperaciones_Insert', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

	    RETURN @@ERROR 

   END CATCH
 
   RETURN 0 
 
END

GO

-- ============================================================
-- spIgOperaciones_List_Periodo  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[spIgOperaciones_List_Periodo]
(
      @IdCompania  int, 
      @Ano         int, 
      @Mes         int, 
      @NoCuenta    nvarchar(16) 
)
AS
BEGIN

       SELECT o.IdOperacion, o.[IdCompania], o.[Numero], o.[Fecha], 
	          o.[Origen], DescOrigen, 
              o.[IdTipDoc], t.Descripcion as DescTipDoc, 
              o.[IdConcepto], c.Descripcion as Descripcion, o.[Comentario], 
		      IIF(o.origen = 1, o.importe, 0) as Ingresos, 
              IIF(o.origen = 2, o.importe, 0) as Gastos,
		      o.NoCuenta, o.[Estado], DescEstado,
			  Beneficiario
         FROM [dbo].[igOperaciones] o inner join viE_estados  e     on o.Estado = e.IdEstado
                                      inner join viC_Origenes s     on o.Origen = s.IdOrigen 
		                              inner join igConceptos c      on c.IdConcepto = o.idConcepto
		                              inner join igTipoDocumentos t on o.IdTipDoc = t.IdTipDoc 
        WHERE (o.NoCuenta = @NoCuenta or @NoCuenta = 'T')
		  and (Month(o.fecha) = @Mes or @mes = 0)
		  and (Year(o.fecha) = @Ano or @Ano = 0)
		  and o.idCompania = @IdCompania 
		ORDER BY o.fecha, Numero, Origen

END

GO

-- ============================================================
-- spIgOperaciones_Update  (P)
-- ============================================================


CREATE PROCEDURE [dbo].[spIgOperaciones_Update]
( 
      @IdOperacion     int,
      @IdCompania      int,
      @Numero          int,
      @Fecha           date,
      @IdTipDoc        nchar(2),
      @Origen          int,
      @IdConcepto      int,
      @Comentario      nvarchar(250),
      @Importe         decimal(18,2),
      @NoCuenta        nvarchar(16),
      @Estado          nchar(1), 
	  @Beneficiario    nvarchar(100)
)
AS
BEGIN
  BEGIN TRY

         UPDATE [dbo].[igOperaciones]
            SET Numero = @Numero 
		      , Fecha = @Fecha 
			  , idcompania = @IdCompania
              , [IdTipDoc] = @IdTipDoc
			  , [Origen] = @Origen
			  , [IdConcepto] = @IdConcepto
			  , [Comentario] = @Comentario
			  , [Importe] = @Importe
			  , [NoCuenta] = @NoCuenta
			  , [Estado] = @Estado 
			  , [Beneficiario] = @Beneficiario 
          where IdOperacion = @idOperacion

   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), 'spIgOperaciones_Update', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

	    RETURN @@ERROR 

   END CATCH
 
   RETURN 0 
 
END

GO

-- ============================================================
-- spIgTipoDocumentos_Edit  (P)
-- ============================================================




CREATE PROCEDURE [dbo].[spIgTipoDocumentos_Edit]
(
        @IdCompania int,
        @IdTipDoc nchar(2)
)
AS
 
BEGIN
 
   SELECT [IdCompania], [IdTipDoc], [Descripcion], [Estado], DescEstado
     FROM [dbo].[IgTipoDocumentos] inner join viE_estados on IgTipoDocumentos.Estado = vie_estados.IdEstado
    WHERE idCompania = @IdCompania 
	  and ([IdTipDoc] = @IdTipDoc) 
 
END

GO

-- ============================================================
-- spIgTipoDocumentos_Est  (P)
-- ============================================================




CREATE PROCEDURE [dbo].[spIgTipoDocumentos_Est]
(
        @IdCompania int,
        @IdTipDoc   nchar(2),
        @Estado     nchar(1)
)
AS
 
BEGIN
  BEGIN TRY
 
           UPDATE [dbo].[IgTipoDocumentos] 
              SET [Estado] = @Estado 
            WHERE [IdTipDoc] = @IdTipDoc
              AND idCompania = @IdCompania
 
   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[spIgTipoDocumentos_est]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

		RETURN @@ERROR 
 
   END CATCH
 
   RETURN 0 
 
END

GO

-- ============================================================
-- spIgTipoDocumentos_Insert  (P)
-- ============================================================




CREATE PROCEDURE [dbo].[spIgTipoDocumentos_Insert]
( 
    @IdCompania   int, 
    @IdTipDoc     nchar(2), 
    @Descripcion  nvarchar(40), 
    @Estado       nchar(1) 
)
AS
BEGIN
  BEGIN TRY

        INSERT INTO [dbo].[IgTipoDocumentos] 
		       ([IdTipDoc], [IdCompania], [Descripcion], [Estado]) 
        VALUES (@IdTipDoc, @IdCompania, @Descripcion, @Estado)

   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[spIgTipoDocumentos_Insert]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

		RETURN @@ERROR 
 
   END CATCH
 
   RETURN 0 
 
END

GO

-- ============================================================
-- spIgTipoDocumentos_List  (P)
-- ============================================================




CREATE PROCEDURE [dbo].[spIgTipoDocumentos_List]
(
        @IdCompania int
)
AS
 
BEGIN
 
   SELECT [IdCompania], [IdTipDoc], [Descripcion], [Estado], DescEstado
     FROM [dbo].[IgTipoDocumentos] inner join viE_estados on IgTipoDocumentos.Estado = vie_estados.IdEstado
    WHERE idCompania = @IdCompania 
 
END

GO

-- ============================================================
-- spIgTipoDocumentos_Mant  (P)
-- ============================================================




CREATE PROCEDURE [dbo].[spIgTipoDocumentos_Mant]
( 
    @IdCompania   int, 
    @IdTipDoc     nchar(2), 
    @Descripcion  nvarchar(40), 
    @Estado       nchar(1) 
)
AS
BEGIN
  BEGIN TRY
     if (select count(*) from [dbo].[IgTipoDocumentos]  where IdTipDoc = @IdTipDoc and idcompania = @IdCompania ) = 0 begin 
 
        INSERT INTO [dbo].[IgTipoDocumentos] 
		       ([IdTipDoc], [IdCompania], [Descripcion], [Estado]) 
        VALUES (@IdTipDoc, @IdCompania, @Descripcion, @Estado)
   
     end 
     else begin 
 
         UPDATE [dbo].[IgTipoDocumentos]
            SET [Descripcion] = @Descripcion
			  , [Estado] = @Estado 
          WHERE IdTipDoc = @IdTipDoc 
		    AND idcompania = @IdCompania
 
     end 
   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[spIgTipoDocumentos_Mant]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

		RETURN @@ERROR 
 
   END CATCH
 
   RETURN 0 
 
END

GO

-- ============================================================
-- spIgTipoDocumentos_Update  (P)
-- ============================================================




CREATE PROCEDURE [dbo].[spIgTipoDocumentos_Update]
( 
    @IdCompania   int, 
    @IdTipDoc     nchar(2), 
    @Descripcion  nvarchar(40), 
    @Estado       nchar(1) 
)
AS
BEGIN
  BEGIN TRY
 
         UPDATE [dbo].[IgTipoDocumentos]
            SET [Descripcion] = @Descripcion
			  , [Estado] = @Estado 
          WHERE IdTipDoc = @IdTipDoc 
		    AND idcompania = @IdCompania

   END TRY
   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]
           values (USER, GETDATE(), '[spIgTipoDocumentos_Update]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 
                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

		RETURN @@ERROR 
 
   END CATCH
 
   RETURN 0 
 
END
 

GO
