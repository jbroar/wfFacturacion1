-- Procedimientos de reportes/IG que el codigo de wfFacturacion llama y que existian solo en dbAsodumiha3.
-- Copia de dbAsodumiha3 a AsodumihaPro (CREATE OR ALTER: se puede re-ejecutar). Generado 2026-10-21.
USE AsodumihaPro;
GO
-- sp_igop_DeudaTotal
CREATE OR ALTER PROCEDURE [dbo].[sp_igop_DeudaTotal]
(
	@pCompania   int,
	@pId         Int
)
AS
 
BEGIN

	select Deuda.Id, Deuda.Cliente, sum(deuda.Deuda) as Importe
	  from (SELECT f.IdCompania as Compania
	             , s.IdSocio AS Id
				 , Nombre as Cliente
				 , ([Importe] - [Cobrado]) Deuda
 			  FROM [dbo].[Facturas] f 
			 INNER JOIN Fichas      i on i.idCompania = f.idcompania and f.IdFicha = i.IdFicha  
			 INNER JOIN Socios      s on i.IdCompania = s.IdCompania and s.IdSocio = i.IdSocio  
			 where ([Importe] - [Cobrado]) > 0 
			   AND f.IdFicha BETWEEN 'F-01' AND 'F-60'
			   AND f.estado = 'A'
			   and f.IdCompania = @pCompania
			 union
			SELECT p.IdCompania as Compania
	             , p.IdCliente AS Id
	             , c.Nombre as Cliente
				 , ([Importe]-[Cobrado]) deuda
			  FROM pre_Prestamos p 
			 INNER JOIN pre_Clientes c on p.IdCompania = c.IdCompania and p.IdCliente = c.IdCliente  
			 WHERE ([Importe]-[Cobrado]) > 0			 
			   AND p.estado = 'A'
			   and p.IdCompania = @pCompania) Deuda
 	 WHERE (Id = @pId or @pId = 0)
	   and compania = @pCompania
	 group by Id, cliente 
	union
	select 999 Id, 'TOTAL DEUDA' Cliente, sum(deuda.Deuda) as Importe
	  from (SELECT f.IdCompania as Compania
	             , s.IdSocio AS Id
				 , Nombre as Cliente
				 , ([Importe] - [Cobrado]) Deuda
 			  FROM [dbo].[Facturas] f 
			 INNER JOIN Fichas      i on i.idCompania = f.idcompania and f.IdFicha = i.IdFicha  
			 INNER JOIN Socios      s on i.IdCompania = s.IdCompania and s.IdSocio = i.IdSocio  
			 where ([Importe] - [Cobrado]) > 0 
			   AND f.IdFicha BETWEEN 'F-01' AND 'F-60'
			   AND f.estado = 'A'
			   and f.IdCompania = @pCompania
			 union
			SELECT p.IdCompania as Compania
	             , p.IdCliente AS Id
	             , c.Nombre as Cliente
				 , ([Importe]-[Cobrado]) deuda
			  FROM pre_Prestamos p 
			 INNER JOIN pre_Clientes c on p.IdCompania = c.IdCompania and p.IdCliente = c.IdCliente  
			 WHERE ([Importe]-[Cobrado]) > 0			 
			   AND p.estado = 'A'
			   and p.IdCompania = @pCompania) Deuda
 	 WHERE (Id = @pId or @pId = 0)
	   and compania = @pCompania
	 order by Id, cliente 

END
 


GO

-- sp_igop_rpt_Anos
-- Cuadro anual (ejercicio diciembre -> noviembre): balance anterior, ingresos y gastos por concepto y mes
CREATE OR ALTER PROCEDURE dbo.sp_igop_rpt_Anos
    @pCompania INT, @pCuenta INT = 0, @pDesde DATE, @pHasta DATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @AnoD INT = YEAR(@pDesde), @AnoH INT = YEAR(@pHasta);

    ;WITH op AS (
        SELECT o.Fecha, o.Origen, o.IdTipoDocumento, o.IdConcepto,
               Neto = CAST(CASE WHEN o.Origen = 1 THEN o.Importe ELSE -o.Importe END AS DECIMAL(18,2))
          FROM dbo.IgOperaciones o
         WHERE o.IdCompania = @pCompania AND o.Estado = 1 AND (@pCuenta = 0 OR o.CuentaId = @pCuenta)
    ),
    detalle AS (
        SELECT Grupo = CASE WHEN op.Origen = 1 THEN 1 ELSE 2 END, Tipo = t.IdTipDoc, Descripcion = k.Descripcion,
               Dic = SUM(CASE WHEN MONTH(op.Fecha) = 12 THEN op.Neto ELSE 0 END),
               Ene = SUM(CASE WHEN MONTH(op.Fecha) = 1  THEN op.Neto ELSE 0 END),
               Feb = SUM(CASE WHEN MONTH(op.Fecha) = 2  THEN op.Neto ELSE 0 END),
               Mar = SUM(CASE WHEN MONTH(op.Fecha) = 3  THEN op.Neto ELSE 0 END),
               Abr = SUM(CASE WHEN MONTH(op.Fecha) = 4  THEN op.Neto ELSE 0 END),
               May = SUM(CASE WHEN MONTH(op.Fecha) = 5  THEN op.Neto ELSE 0 END),
               Jun = SUM(CASE WHEN MONTH(op.Fecha) = 6  THEN op.Neto ELSE 0 END),
               Jul = SUM(CASE WHEN MONTH(op.Fecha) = 7  THEN op.Neto ELSE 0 END),
               Ago = SUM(CASE WHEN MONTH(op.Fecha) = 8  THEN op.Neto ELSE 0 END),
               Sep = SUM(CASE WHEN MONTH(op.Fecha) = 9  THEN op.Neto ELSE 0 END),
               Oct = SUM(CASE WHEN MONTH(op.Fecha) = 10 THEN op.Neto ELSE 0 END),
               Nov = SUM(CASE WHEN MONTH(op.Fecha) = 11 THEN op.Neto ELSE 0 END),
               Total = SUM(op.Neto)
          FROM op
               INNER JOIN dbo.IgConceptos k ON k.IdConcepto = op.IdConcepto
               INNER JOIN dbo.igTiposDocumentos t ON t.Id = op.IdTipoDocumento
         WHERE op.Fecha BETWEEN @pDesde AND @pHasta
         GROUP BY CASE WHEN op.Origen = 1 THEN 1 ELSE 2 END, t.IdTipDoc, k.Descripcion
    )
    SELECT GRUPO, TIPO, DESCRIPCION, DICIEMBRE, ENERO, FEBRERO, MARZO, ABRIL, MAYO, JUNIO, JULIO, AGOSTO, SEPTIEMBRE, OCTUBRE, NOVIEMBRE, BALANCE
      FROM (
        -- Balance anterior: lo acumulado antes del inicio de cada mes (todas las operaciones previas)
        SELECT GRUPO = 0, TIPO = CAST('BA' AS NVARCHAR(4)), DESCRIPCION = CAST(N'BALANCE ANTERIOR' AS NVARCHAR(80)),
               DICIEMBRE  = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoD, 12, 1) THEN Neto END), 0),
               ENERO      = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 1, 1)  THEN Neto END), 0),
               FEBRERO    = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 2, 1)  THEN Neto END), 0),
               MARZO      = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 3, 1)  THEN Neto END), 0),
               ABRIL      = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 4, 1)  THEN Neto END), 0),
               MAYO       = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 5, 1)  THEN Neto END), 0),
               JUNIO      = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 6, 1)  THEN Neto END), 0),
               JULIO      = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 7, 1)  THEN Neto END), 0),
               AGOSTO     = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 8, 1)  THEN Neto END), 0),
               SEPTIEMBRE = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 9, 1)  THEN Neto END), 0),
               OCTUBRE    = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 10, 1) THEN Neto END), 0),
               NOVIEMBRE  = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 11, 1) THEN Neto END), 0),
               BALANCE    = ISNULL(SUM(CASE WHEN Fecha < DATEFROMPARTS(@AnoH, 12, 1) THEN Neto END), 0)
          FROM op
        UNION ALL
        SELECT Grupo, Tipo, Descripcion, Dic, Ene, Feb, Mar, Abr, May, Jun, Jul, Ago, Sep, Oct, Nov, Total FROM detalle
      ) r
     ORDER BY GRUPO, TIPO, DESCRIPCION;
END


GO

-- sp_igop_rpt_ChequesBeneficiarios
-- Historial de un beneficiario (incluye anuladas, con su estado a la vista)
CREATE OR ALTER PROCEDURE dbo.sp_igop_rpt_ChequesBeneficiarios
    @IdCompania INT, @Beneficiario NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.IdCompania, o.Numero, o.Fecha, IdTipDoc = t.IdTipDoc, DescTipDoc = t.Descripcion, o.Origen,
           IdConcepto = o.IdConcepto, DescConcepto = k.Descripcion, Comentario = o.Nota, o.Importe,
           NoCuenta = c.NumCuenta, Estado = CAST(o.Estado AS NVARCHAR(2)), DescEstado = e.Descripcion, o.Beneficiario
      FROM dbo.IgOperaciones o
           INNER JOIN dbo.IgTiposEstados e ON e.Id = o.Estado
           INNER JOIN dbo.IgConceptos k ON k.IdConcepto = o.IdConcepto
           INNER JOIN dbo.igTiposDocumentos t ON t.Id = o.IdTipoDocumento
           INNER JOIN dbo.IgCuentas c ON c.IdCuenta = o.CuentaId
     WHERE UPPER(o.Beneficiario) LIKE UPPER(N'%' + @Beneficiario + N'%') AND o.IdCompania = @IdCompania
     ORDER BY o.Fecha, o.Numero;
END


GO

-- sp_igop_rpt_Comb_Ano_Cobro
CREATE OR ALTER PROCEDURE [dbo].[sp_igop_rpt_Comb_Ano_Cobro]
(
	@pCompania   int, 
	@pFichaDesde nvarchar(6),
	@pFichaHasta nvarchar(6),
	@pFechaDesde date,
	@pFechaHasta date 
)
AS

    SELECT [IdFicha],
	        year(fecrecibo) as Ano, 
	        sum(CASE WHEN MONTH(fecRecibo) = 12 THEN Importe ELSE 0 END) AS DICIEMBRE,
	        sum(CASE WHEN MONTH(fecRecibo) =  1 THEN Importe ELSE 0 END) AS ENERO,  
	        sum(CASE WHEN MONTH(fecRecibo) =  2 THEN Importe ELSE 0 END) AS FEBRERO,
	        sum(CASE WHEN MONTH(fecRecibo) =  3 THEN Importe ELSE 0 END) AS MARZO,  
	        sum(CASE WHEN MONTH(fecRecibo) =  4 THEN Importe ELSE 0 END) AS ABRIL,  
	        sum(CASE WHEN MONTH(fecRecibo) =  5 THEN Importe ELSE 0 END) AS MAYO,   
	        sum(CASE WHEN MONTH(fecRecibo) =  6 THEN Importe ELSE 0 END) AS JUNIO,  
	        sum(CASE WHEN MONTH(fecRecibo) =  7 THEN Importe ELSE 0 END) AS JULIO,  
	        sum(CASE WHEN MONTH(fecRecibo) =  8 THEN Importe ELSE 0 END) AS AGOSTO, 
	        sum(CASE WHEN MONTH(fecRecibo) =  9 THEN Importe ELSE 0 END) AS SEPTIEMBRE,
	        sum(CASE WHEN MONTH(fecRecibo) = 10 THEN Importe ELSE 0 END) AS OCTUBRE,
	        sum(CASE WHEN MONTH(fecRecibo) = 11 THEN Importe ELSE 0 END) AS NOVIEMBRE,
	        sum(Importe) as Total 
       FROM [dbo].[Recibos]
      WHERE FecRecibo BETWEEN @pFechaDesde and @pFechaHasta
        AND IdFicha    BETWEEN @pFichaDesde and @pFichaHasta
		AND Estado <> 'I' 
	    AND TipPago = 1 
	    AND IdCompania = @pCompania
      GROUP BY [IdFicha], year(fecrecibo)
      ORDER BY [IdFicha], year(fecrecibo)


GO

-- sp_igop_rpt_Comb_Ano_Facturado
CREATE OR ALTER PROCEDURE [dbo].[sp_igop_rpt_Comb_Ano_Facturado]
(
	@pCompania   int, 
	@pFichaDesde nvarchar(6),
	@pFichaHasta nvarchar(6),
	@pFechaDesde date,
	@pFechaHasta date 
)
AS

    SELECT [IdFicha],
	       year(fecFactura) as Ano, 
	       sum(CASE WHEN MONTH(FecFactura) = 12 THEN Importe ELSE 0 END) AS DICIEMBRE, 
	       sum(CASE WHEN MONTH(FecFactura) =  1 THEN Importe ELSE 0 END) AS ENERO, 
	       sum(CASE WHEN MONTH(FecFactura) =  2 THEN Importe ELSE 0 END) AS FEBRERO,
	       sum(CASE WHEN MONTH(FecFactura) =  3 THEN Importe ELSE 0 END) AS MARZO,  
	       sum(CASE WHEN MONTH(FecFactura) =  4 THEN Importe ELSE 0 END) AS ABRIL,  
	       sum(CASE WHEN MONTH(FecFactura) =  5 THEN Importe ELSE 0 END) AS MAYO,   
	       sum(CASE WHEN MONTH(FecFactura) =  6 THEN Importe ELSE 0 END) AS JUNIO,  
	       sum(CASE WHEN MONTH(FecFactura) =  7 THEN Importe ELSE 0 END) AS JULIO,  
	       sum(CASE WHEN MONTH(FecFactura) =  8 THEN Importe ELSE 0 END) AS AGOSTO, 
	       sum(CASE WHEN MONTH(FecFactura) =  9 THEN Importe ELSE 0 END) AS SEPTIEMBRE,
	       sum(CASE WHEN MONTH(FecFactura) = 10 THEN Importe ELSE 0 END) AS OCTUBRE,
	       sum(CASE WHEN MONTH(FecFactura) = 11 THEN Importe ELSE 0 END) AS NOVIEMBRE,
	       sum(Importe) as Total 
      FROM [dbo].[FacturasDetalle]
     WHERE FecFactura BETWEEN @pFechaDesde and @pFechaHasta
       AND IdFicha    BETWEEN @pFichaDesde and @pFichaHasta
	   AND IdParte = '1001' 
	   AND IdCompania = 1
     GROUP BY [IdFicha], YEAR([FecFactura])
     ORDER BY [IdFicha], YEAR([FecFactura])



GO

-- sp_igop_rpt_Comb_Ano_Galones
CREATE OR ALTER PROCEDURE [dbo].[sp_igop_rpt_Comb_Ano_Galones]
(
	@pCompania   int, 
	@pFichaDesde nvarchar(6),
	@pFichaHasta nvarchar(6),
	@pFechaDesde date,
	@pFechaHasta date 
)
AS

    SELECT [IdFicha],
	       year(fecFactura) as Ano, 
	       sum(CASE WHEN MONTH(FecFactura) = 12 THEN Cantidad ELSE 0 END) AS DICIEMBRE, 
	       sum(CASE WHEN MONTH(FecFactura) =  1 THEN Cantidad ELSE 0 END) AS ENERO, 
	       sum(CASE WHEN MONTH(FecFactura) =  2 THEN Cantidad ELSE 0 END) AS FEBRERO, 
	       sum(CASE WHEN MONTH(FecFactura) =  3 THEN Cantidad ELSE 0 END) AS MARZO, 
	       sum(CASE WHEN MONTH(FecFactura) =  4 THEN Cantidad ELSE 0 END) AS ABRIL, 
	       sum(CASE WHEN MONTH(FecFactura) =  5 THEN Cantidad ELSE 0 END) AS MAYO, 
	       sum(CASE WHEN MONTH(FecFactura) =  6 THEN Cantidad ELSE 0 END) AS JUNIO, 
	       sum(CASE WHEN MONTH(FecFactura) =  7 THEN Cantidad ELSE 0 END) AS JULIO, 
	       sum(CASE WHEN MONTH(FecFactura) =  8 THEN Cantidad ELSE 0 END) AS AGOSTO, 
	       sum(CASE WHEN MONTH(FecFactura) =  9 THEN Cantidad ELSE 0 END) AS SEPTIEMBRE, 
	       sum(CASE WHEN MONTH(FecFactura) = 10 THEN Cantidad ELSE 0 END) AS OCTUBRE, 
	       sum(CASE WHEN MONTH(FecFactura) = 11 THEN Cantidad ELSE 0 END) AS NOVIEMBRE, 
	       sum(Cantidad) as Total 
      FROM [dbo].[FacturasDetalle]
     WHERE FecFactura BETWEEN @pFechaDesde and @pFechaHasta
       AND IdFicha    BETWEEN @pFichaDesde and @pFichaHasta
	   AND Estado <> 'I' 
	   AND idparte = '1001' 
	   AND IdCompania = @pCompania
     GROUP BY [IdFicha], YEAR([FecFactura])
     ORDER BY [IdFicha], YEAR([FecFactura])


GO

-- sp_igop_rpt_Comb_Mes_Cobro
CREATE OR ALTER PROCEDURE [dbo].[sp_igop_rpt_Comb_Mes_Cobro]
(
	@pCompania   int, 
	@pFichaDesde nvarchar(6),
	@pFichaHasta nvarchar(6),
	@pFechaDesde date,
	@pFechaHasta date 
)
AS

    SELECT [IdFicha],
	       year(FecRecibo) as Ano, 
		   Month(FecRecibo) as Mes, 
	       sum(CASE WHEN day(fecRecibo) =  1 THEN Importe ELSE 0 END) AS Dia_01, 
	       sum(CASE WHEN day(fecRecibo) =  2 THEN Importe ELSE 0 END) AS Dia_02, 
	       sum(CASE WHEN day(fecRecibo) =  3 THEN Importe ELSE 0 END) AS Dia_03, 
	       sum(CASE WHEN day(fecRecibo) =  4 THEN Importe ELSE 0 END) AS Dia_04, 
	       sum(CASE WHEN day(fecRecibo) =  5 THEN Importe ELSE 0 END) AS Dia_05, 
	       sum(CASE WHEN day(fecRecibo) =  6 THEN Importe ELSE 0 END) AS Dia_06, 
	       sum(CASE WHEN day(fecRecibo) =  7 THEN Importe ELSE 0 END) AS Dia_07, 
	       sum(CASE WHEN day(fecRecibo) =  8 THEN Importe ELSE 0 END) AS Dia_08, 
	       sum(CASE WHEN day(fecRecibo) =  9 THEN Importe ELSE 0 END) AS Dia_09, 
	       sum(CASE WHEN day(fecRecibo) = 10 THEN Importe ELSE 0 END) AS Dia_10, 
	       sum(CASE WHEN day(fecRecibo) = 11 THEN Importe ELSE 0 END) AS Dia_11, 
	       sum(CASE WHEN day(fecRecibo) = 12 THEN Importe ELSE 0 END) AS Dia_12, 
	       sum(CASE WHEN day(fecRecibo) = 13 THEN Importe ELSE 0 END) AS Dia_13, 
	       sum(CASE WHEN day(fecRecibo) = 14 THEN Importe ELSE 0 END) AS Dia_14, 
	       sum(CASE WHEN day(fecRecibo) = 15 THEN Importe ELSE 0 END) AS Dia_15, 
	       sum(CASE WHEN day(fecRecibo) = 16 THEN Importe ELSE 0 END) AS Dia_16, 
	       sum(CASE WHEN day(fecRecibo) = 17 THEN Importe ELSE 0 END) AS Dia_17, 
	       sum(CASE WHEN day(fecRecibo) = 18 THEN Importe ELSE 0 END) AS Dia_18, 
	       sum(CASE WHEN day(fecRecibo) = 19 THEN Importe ELSE 0 END) AS Dia_19, 
	       sum(CASE WHEN day(fecRecibo) = 20 THEN Importe ELSE 0 END) AS Dia_20, 
	       sum(CASE WHEN day(fecRecibo) = 21 THEN Importe ELSE 0 END) AS Dia_21, 
	       sum(CASE WHEN day(fecRecibo) = 22 THEN Importe ELSE 0 END) AS Dia_22, 
	       sum(CASE WHEN day(fecRecibo) = 23 THEN Importe ELSE 0 END) AS Dia_23, 
	       sum(CASE WHEN day(fecRecibo) = 24 THEN Importe ELSE 0 END) AS Dia_24, 
	       sum(CASE WHEN day(fecRecibo) = 25 THEN Importe ELSE 0 END) AS Dia_25, 
	       sum(CASE WHEN day(fecRecibo) = 26 THEN Importe ELSE 0 END) AS Dia_26, 
	       sum(CASE WHEN day(fecRecibo) = 27 THEN Importe ELSE 0 END) AS Dia_27, 
	       sum(CASE WHEN day(fecRecibo) = 28 THEN Importe ELSE 0 END) AS Dia_28, 
	       sum(CASE WHEN day(fecRecibo) = 29 THEN Importe ELSE 0 END) AS Dia_29, 
	       sum(CASE WHEN day(fecRecibo) = 30 THEN Importe ELSE 0 END) AS Dia_30, 
	       sum(CASE WHEN day(fecRecibo) = 31 THEN Importe ELSE 0 END) AS Dia_31, 
	       sum(Importe) as Total 
      FROM [dbo].[Recibos] 
     WHERE FecRecibo BETWEEN @pFechaDesde and @pFechaHasta
       AND IdFicha   BETWEEN @pFichaDesde and @pFichaHasta
	   AND Estado <> 'I' 
	   AND TipPago = 1 
	   AND IdCompania = @pCompania
     GROUP BY YEAR([FecRecibo]), MONTH([FecRecibo]), [IdFicha]
     ORDER BY YEAR([FecRecibo]), MONTH([FecRecibo]), [IdFicha]



GO

-- sp_igop_rpt_Comb_Mes_Facturado
CREATE OR ALTER PROCEDURE [dbo].[sp_igop_rpt_Comb_Mes_Facturado]
(
	@pCompania   int, 
	@pFichaDesde nvarchar(6),
	@pFichaHasta nvarchar(6),
	@pFechaDesde date,
	@pFechaHasta date
)
AS

    SELECT [IdFicha],
	       year(fecFactura) as Ano, 
		   Month(FecFactura) as Mes, 
	       sum(CASE WHEN day(fecFactura) =  1 THEN Importe ELSE 0 END) AS Dia_01, 
	       sum(CASE WHEN day(fecFactura) =  2 THEN Importe ELSE 0 END) AS Dia_02, 
	       sum(CASE WHEN day(fecFactura) =  3 THEN Importe ELSE 0 END) AS Dia_03, 
	       sum(CASE WHEN day(fecFactura) =  4 THEN Importe ELSE 0 END) AS Dia_04, 
	       sum(CASE WHEN day(fecFactura) =  5 THEN Importe ELSE 0 END) AS Dia_05, 
	       sum(CASE WHEN day(fecFactura) =  6 THEN Importe ELSE 0 END) AS Dia_06, 
	       sum(CASE WHEN day(fecFactura) =  7 THEN Importe ELSE 0 END) AS Dia_07, 
	       sum(CASE WHEN day(fecFactura) =  8 THEN Importe ELSE 0 END) AS Dia_08, 
	       sum(CASE WHEN day(fecFactura) =  9 THEN Importe ELSE 0 END) AS Dia_09, 
	       sum(CASE WHEN day(fecFactura) = 10 THEN Importe ELSE 0 END) AS Dia_10, 
	       sum(CASE WHEN day(fecFactura) = 11 THEN Importe ELSE 0 END) AS Dia_11, 
	       sum(CASE WHEN day(fecFactura) = 12 THEN Importe ELSE 0 END) AS Dia_12, 
	       sum(CASE WHEN day(fecFactura) = 13 THEN Importe ELSE 0 END) AS Dia_13, 
	       sum(CASE WHEN day(fecFactura) = 14 THEN Importe ELSE 0 END) AS Dia_14, 
	       sum(CASE WHEN day(fecFactura) = 15 THEN Importe ELSE 0 END) AS Dia_15, 
	       sum(CASE WHEN day(fecFactura) = 16 THEN Importe ELSE 0 END) AS Dia_16, 
	       sum(CASE WHEN day(fecFactura) = 17 THEN Importe ELSE 0 END) AS Dia_17, 
	       sum(CASE WHEN day(fecFactura) = 18 THEN Importe ELSE 0 END) AS Dia_18, 
	       sum(CASE WHEN day(fecFactura) = 19 THEN Importe ELSE 0 END) AS Dia_19, 
	       sum(CASE WHEN day(fecFactura) = 20 THEN Importe ELSE 0 END) AS Dia_20, 
	       sum(CASE WHEN day(fecFactura) = 21 THEN Importe ELSE 0 END) AS Dia_21, 
	       sum(CASE WHEN day(fecFactura) = 22 THEN Importe ELSE 0 END) AS Dia_22, 
	       sum(CASE WHEN day(fecFactura) = 23 THEN Importe ELSE 0 END) AS Dia_23, 
	       sum(CASE WHEN day(fecFactura) = 24 THEN Importe ELSE 0 END) AS Dia_24, 
	       sum(CASE WHEN day(fecFactura) = 25 THEN Importe ELSE 0 END) AS Dia_25, 
	       sum(CASE WHEN day(fecFactura) = 26 THEN Importe ELSE 0 END) AS Dia_26, 
	       sum(CASE WHEN day(fecFactura) = 27 THEN Importe ELSE 0 END) AS Dia_27, 
	       sum(CASE WHEN day(fecFactura) = 28 THEN Importe ELSE 0 END) AS Dia_28, 
	       sum(CASE WHEN day(fecFactura) = 29 THEN Importe ELSE 0 END) AS Dia_29, 
	       sum(CASE WHEN day(fecFactura) = 30 THEN Importe ELSE 0 END) AS Dia_30, 
	       sum(CASE WHEN day(fecFactura) = 31 THEN Importe ELSE 0 END) AS Dia_31, 
	       sum(Importe) as Total 
      FROM [dbo].[FacturasDetalle]
     WHERE FecFactura BETWEEN @pFechaDesde and @pFechaHasta
       AND IdFicha    BETWEEN @pFichaDesde and @pFichaHasta
	   AND IdParte = '1001' 
	   AND IdCompania = 1
     GROUP BY YEAR([FecFactura]), MONTH([FecFactura]), [IdFicha]
     ORDER BY YEAR([FecFactura]), MONTH([FecFactura]), [IdFicha]



GO

-- sp_igop_rpt_Comb_Mes_Galones
CREATE OR ALTER PROCEDURE [dbo].[sp_igop_rpt_Comb_Mes_Galones]
(
	@pCompania   int, 
	@pFichaDesde nvarchar(6),
	@pFichaHasta nvarchar(6),
	@pFechaDesde date,
	@pFechaHasta date 
)
AS

    SELECT [IdFicha],
	       year(FecFactura) as Ano, 
		   Month(FecFactura) as Mes, 
		   sum(CASE WHEN day(FecFactura) =  1 THEN Cantidad ELSE 0 END) AS Dia_01, 
	       sum(CASE WHEN day(FecFactura) =  2 THEN Cantidad ELSE 0 END) AS Dia_02, 
	       sum(CASE WHEN day(FecFactura) =  3 THEN Cantidad ELSE 0 END) AS Dia_03, 
	       sum(CASE WHEN day(FecFactura) =  4 THEN Cantidad ELSE 0 END) AS Dia_04, 
	       sum(CASE WHEN day(FecFactura) =  5 THEN Cantidad ELSE 0 END) AS Dia_05, 
	       sum(CASE WHEN day(FecFactura) =  6 THEN Cantidad ELSE 0 END) AS Dia_06, 
	       sum(CASE WHEN day(FecFactura) =  7 THEN Cantidad ELSE 0 END) AS Dia_07, 
	       sum(CASE WHEN day(FecFactura) =  8 THEN Cantidad ELSE 0 END) AS Dia_08, 
	       sum(CASE WHEN day(FecFactura) =  9 THEN Cantidad ELSE 0 END) AS Dia_09, 
	       sum(CASE WHEN day(FecFactura) = 10 THEN Cantidad ELSE 0 END) AS Dia_10, 
	       sum(CASE WHEN day(FecFactura) = 11 THEN Cantidad ELSE 0 END) AS Dia_11, 
	       sum(CASE WHEN day(FecFactura) = 12 THEN Cantidad ELSE 0 END) AS Dia_12, 
	       sum(CASE WHEN day(FecFactura) = 13 THEN Cantidad ELSE 0 END) AS Dia_13, 
	       sum(CASE WHEN day(FecFactura) = 14 THEN Cantidad ELSE 0 END) AS Dia_14, 
	       sum(CASE WHEN day(FecFactura) = 15 THEN Cantidad ELSE 0 END) AS Dia_15, 
	       sum(CASE WHEN day(FecFactura) = 16 THEN Cantidad ELSE 0 END) AS Dia_16, 
	       sum(CASE WHEN day(FecFactura) = 17 THEN Cantidad ELSE 0 END) AS Dia_17, 
	       sum(CASE WHEN day(FecFactura) = 18 THEN Cantidad ELSE 0 END) AS Dia_18, 
	       sum(CASE WHEN day(FecFactura) = 19 THEN Cantidad ELSE 0 END) AS Dia_19, 
	       sum(CASE WHEN day(FecFactura) = 20 THEN Cantidad ELSE 0 END) AS Dia_20, 
	       sum(CASE WHEN day(FecFactura) = 21 THEN Cantidad ELSE 0 END) AS Dia_21, 
	       sum(CASE WHEN day(FecFactura) = 22 THEN Cantidad ELSE 0 END) AS Dia_22, 
	       sum(CASE WHEN day(FecFactura) = 23 THEN Cantidad ELSE 0 END) AS Dia_23, 
	       sum(CASE WHEN day(FecFactura) = 24 THEN Cantidad ELSE 0 END) AS Dia_24, 
	       sum(CASE WHEN day(FecFactura) = 25 THEN Cantidad ELSE 0 END) AS Dia_25, 
	       sum(CASE WHEN day(FecFactura) = 26 THEN Cantidad ELSE 0 END) AS Dia_26, 
	       sum(CASE WHEN day(FecFactura) = 27 THEN Cantidad ELSE 0 END) AS Dia_27, 
	       sum(CASE WHEN day(FecFactura) = 28 THEN Cantidad ELSE 0 END) AS Dia_28, 
	       sum(CASE WHEN day(FecFactura) = 29 THEN Cantidad ELSE 0 END) AS Dia_29, 
	       sum(CASE WHEN day(FecFactura) = 30 THEN Cantidad ELSE 0 END) AS Dia_30, 
	       sum(CASE WHEN day(FecFactura) = 31 THEN Cantidad ELSE 0 END) AS Dia_31, 
	       sum(Cantidad) as Total 
      FROM [dbo].[FacturasDetalle]
     WHERE FecFactura BETWEEN @pFechaDesde and @pFechaHasta
       AND IdFicha    BETWEEN @pFichaDesde and @pFichaHasta
	   AND Estado <> 'I' 
	   AND idparte = '1001' 
	   AND IdCompania = @pCompania
     GROUP BY YEAR([FecFactura]), MONTH([FecFactura]), [IdFicha]
     ORDER BY YEAR([FecFactura]), MONTH([FecFactura]), [IdFicha]



GO

-- sp_igop_rpt_Combustible
-- Lista de importes de combustible: conceptos cuya descripcion o grupo contengan 'COMBUSTIBLE'
CREATE OR ALTER PROCEDURE dbo.sp_igop_rpt_Combustible
    @pCompania INT, @pCuenta INT = 0, @pFecDesde DATE, @pFecHasta DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.Origen, TIPO = t.IdTipDoc, DOCUMENTO = CAST(o.Numero AS NVARCHAR(20)), CUENTA = c.NumCuenta, FECHA = o.Fecha,
           CONCEPTO = o.IdConcepto, DESCRIPCION = k.Descripcion,
           INGRESOS = CASE WHEN o.Origen = 1 THEN o.Importe ELSE CAST(0 AS DECIMAL(18,2)) END,
           GASTOS   = CASE WHEN o.Origen = 2 THEN o.Importe ELSE CAST(0 AS DECIMAL(18,2)) END
      FROM dbo.IgOperaciones o
           INNER JOIN dbo.IgConceptos k ON k.IdConcepto = o.IdConcepto
           INNER JOIN dbo.IgGrupos g ON g.Id = k.IdGrupo
           INNER JOIN dbo.igTiposDocumentos t ON t.Id = o.IdTipoDocumento
           INNER JOIN dbo.IgCuentas c ON c.IdCuenta = o.CuentaId
     WHERE o.IdCompania = @pCompania AND o.Estado = 1 AND o.Fecha BETWEEN @pFecDesde AND @pFecHasta
       AND (@pCuenta = 0 OR o.CuentaId = @pCuenta)
       AND (UPPER(k.Descripcion) LIKE N'%COMBUSTIBLE%' OR UPPER(g.Descripcion) LIKE N'%COMBUSTIBLE%')
     ORDER BY o.Fecha, o.Numero;
END


GO

-- sp_igop_rpt_Conceptos
-- Lista de conceptos de la compania
CREATE OR ALTER PROCEDURE dbo.sp_igop_rpt_Conceptos
    @pCompania INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Origen = k.Origen, DescOrigen = o.Descripcion, IdConcepto = k.IdConcepto, Descripcion = k.Descripcion,
           Estado = CAST(k.Estado AS NVARCHAR(2)), DescEstado = e.Descripcion
      FROM dbo.IgConceptos k
           INNER JOIN dbo.IgGrupos g ON g.Id = k.IdGrupo
           INNER JOIN dbo.IgTiposOperaciones o ON o.Id = k.Origen
           INNER JOIN dbo.IgTiposEstados e ON e.Id = k.Estado
     WHERE g.IdCompania = @pCompania
     ORDER BY k.Origen, k.IdConcepto;
END


GO

-- sp_igop_rpt_Dias
-- Matriz diaria del mes: concepto x dia (grupo 1 = ingresos, 2 = gastos). Solo operaciones activas.
CREATE OR ALTER PROCEDURE dbo.sp_igop_rpt_Dias
    @pCompania INT, @pCuenta INT = 0, @pAno INT, @pMes INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Grupo = CASE WHEN o.Origen = 1 THEN 1 ELSE 2 END, o.IdConcepto, Descripcion = k.Descripcion,
           Dia01 = SUM(CASE WHEN DAY(o.Fecha) = 1  THEN o.Importe ELSE 0 END), Dia02 = SUM(CASE WHEN DAY(o.Fecha) = 2  THEN o.Importe ELSE 0 END),
           Dia03 = SUM(CASE WHEN DAY(o.Fecha) = 3  THEN o.Importe ELSE 0 END), Dia04 = SUM(CASE WHEN DAY(o.Fecha) = 4  THEN o.Importe ELSE 0 END),
           Dia05 = SUM(CASE WHEN DAY(o.Fecha) = 5  THEN o.Importe ELSE 0 END), Dia06 = SUM(CASE WHEN DAY(o.Fecha) = 6  THEN o.Importe ELSE 0 END),
           Dia07 = SUM(CASE WHEN DAY(o.Fecha) = 7  THEN o.Importe ELSE 0 END), Dia08 = SUM(CASE WHEN DAY(o.Fecha) = 8  THEN o.Importe ELSE 0 END),
           Dia09 = SUM(CASE WHEN DAY(o.Fecha) = 9  THEN o.Importe ELSE 0 END), Dia10 = SUM(CASE WHEN DAY(o.Fecha) = 10 THEN o.Importe ELSE 0 END),
           Dia11 = SUM(CASE WHEN DAY(o.Fecha) = 11 THEN o.Importe ELSE 0 END), Dia12 = SUM(CASE WHEN DAY(o.Fecha) = 12 THEN o.Importe ELSE 0 END),
           Dia13 = SUM(CASE WHEN DAY(o.Fecha) = 13 THEN o.Importe ELSE 0 END), Dia14 = SUM(CASE WHEN DAY(o.Fecha) = 14 THEN o.Importe ELSE 0 END),
           Dia15 = SUM(CASE WHEN DAY(o.Fecha) = 15 THEN o.Importe ELSE 0 END), Dia16 = SUM(CASE WHEN DAY(o.Fecha) = 16 THEN o.Importe ELSE 0 END),
           Dia17 = SUM(CASE WHEN DAY(o.Fecha) = 17 THEN o.Importe ELSE 0 END), Dia18 = SUM(CASE WHEN DAY(o.Fecha) = 18 THEN o.Importe ELSE 0 END),
           Dia19 = SUM(CASE WHEN DAY(o.Fecha) = 19 THEN o.Importe ELSE 0 END), Dia20 = SUM(CASE WHEN DAY(o.Fecha) = 20 THEN o.Importe ELSE 0 END),
           Dia21 = SUM(CASE WHEN DAY(o.Fecha) = 21 THEN o.Importe ELSE 0 END), Dia22 = SUM(CASE WHEN DAY(o.Fecha) = 22 THEN o.Importe ELSE 0 END),
           Dia23 = SUM(CASE WHEN DAY(o.Fecha) = 23 THEN o.Importe ELSE 0 END), Dia24 = SUM(CASE WHEN DAY(o.Fecha) = 24 THEN o.Importe ELSE 0 END),
           Dia25 = SUM(CASE WHEN DAY(o.Fecha) = 25 THEN o.Importe ELSE 0 END), Dia26 = SUM(CASE WHEN DAY(o.Fecha) = 26 THEN o.Importe ELSE 0 END),
           Dia27 = SUM(CASE WHEN DAY(o.Fecha) = 27 THEN o.Importe ELSE 0 END), Dia28 = SUM(CASE WHEN DAY(o.Fecha) = 28 THEN o.Importe ELSE 0 END),
           Dia29 = SUM(CASE WHEN DAY(o.Fecha) = 29 THEN o.Importe ELSE 0 END), Dia30 = SUM(CASE WHEN DAY(o.Fecha) = 30 THEN o.Importe ELSE 0 END),
           Dia31 = SUM(CASE WHEN DAY(o.Fecha) = 31 THEN o.Importe ELSE 0 END),
           Total = SUM(o.Importe)
      FROM dbo.IgOperaciones o INNER JOIN dbo.IgConceptos k ON k.IdConcepto = o.IdConcepto
     WHERE o.IdCompania = @pCompania AND o.Estado = 1 AND YEAR(o.Fecha) = @pAno AND MONTH(o.Fecha) = @pMes
       AND (@pCuenta = 0 OR o.CuentaId = @pCuenta)
     GROUP BY CASE WHEN o.Origen = 1 THEN 1 ELSE 2 END, o.IdConcepto, k.Descripcion
     ORDER BY CASE WHEN o.Origen = 1 THEN 1 ELSE 2 END, k.Descripcion;
END


GO

-- sp_igop_rpt_Ingresos_Gastos
/*
  MODULO INGRESOS Y GASTOS (IG) - Fase 6: Informes sobre IgOperaciones normalizada

  Se reescriben los SP de los informes enlazados en el menu de IG. Mantienen el nombre sp_igop_rpt_* y las
  columnas que esperan los .rdlc (Reports_rdlc\IG\igop_*.rdlc).

  Correcciones respecto a los SP anteriores:
   - Solo cuentan operaciones ACTIVAS (Estado = 1). Antes se sumaban tambien las anuladas.
   - La cuenta se filtra por IdCuenta (0 = todas) en vez del numero de cuenta en texto ('T' = todas).
   - Combustible ya no depende de los IDs de concepto 1 y 13: se toman los conceptos cuya descripcion o
     cuyo grupo contenga 'COMBUSTIBLE'.
   - Cuadro anual: el balance anterior incluye TODAS las operaciones previas (antes solo las del rango,
     por lo que el balance de apertura salia siempre en cero) y el BALANCE final incluye noviembre.
   - Se elimina el uso de fn_origen (que devolvia 0 para importes <= 0).

  Ejecutar con sqlcmd -I.
*/

CREATE OR ALTER PROCEDURE dbo.sp_igop_rpt_Ingresos_Gastos
    @pCompania INT, @pFecDesde DATE, @pFecHasta DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.Origen, TIPO = t.IdTipDoc, NoCuenta = c.NumCuenta, DOCUMENTO = CAST(o.Numero AS NVARCHAR(20)), FECHA = o.Fecha,
           Concepto = o.IdConcepto, DESCRIPCION = k.Descripcion,
           INGRESOS = CASE WHEN o.Origen = 1 THEN o.Importe ELSE CAST(0 AS DECIMAL(18,2)) END,
           GASTOS   = CASE WHEN o.Origen = 2 THEN o.Importe ELSE CAST(0 AS DECIMAL(18,2)) END
      FROM dbo.IgOperaciones o
           INNER JOIN dbo.IgConceptos k ON k.IdConcepto = o.IdConcepto
           INNER JOIN dbo.igTiposDocumentos t ON t.Id = o.IdTipoDocumento
           INNER JOIN dbo.IgCuentas c ON c.IdCuenta = o.CuentaId
     WHERE o.IdCompania = @pCompania AND o.Estado = 1 AND o.Fecha BETWEEN @pFecDesde AND @pFecHasta
     ORDER BY o.Fecha, t.IdTipDoc, o.Numero;
END


GO

-- sp_igop_rpt_Mes
-- Resumen del periodo: ingresos y gastos documento por documento (grupo 1 = ingresos, 2 = gastos)
-- Sustituye a sp_igop_rpt_Mes_Comb / Mes_Rodaje, que elegian el informe segun el numero de cuenta (481) y
-- sumaban ademas los recibos (ya entran como depositos DP con la carga automatica de ingresos).
CREATE OR ALTER PROCEDURE dbo.sp_igop_rpt_Mes
    @pCompania INT, @pCuenta INT = 0, @pDesde DATE, @pHasta DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT grupo = CASE WHEN o.Origen = 1 THEN 1 ELSE 2 END, TIPO = t.IdTipDoc, DOCUMENTO = CAST(o.Numero AS NVARCHAR(20)),
           FECHA = o.Fecha, Concepto = o.IdConcepto, DESCRIPCION = k.Descripcion,
           INGRESOS = CASE WHEN o.Origen = 1 THEN o.Importe ELSE CAST(0 AS DECIMAL(18,2)) END,
           GASTOS   = CASE WHEN o.Origen = 2 THEN o.Importe ELSE CAST(0 AS DECIMAL(18,2)) END
      FROM dbo.IgOperaciones o
           INNER JOIN dbo.IgConceptos k ON k.IdConcepto = o.IdConcepto
           INNER JOIN dbo.igTiposDocumentos t ON t.Id = o.IdTipoDocumento
     WHERE o.IdCompania = @pCompania AND o.Estado = 1 AND o.Fecha BETWEEN @pDesde AND @pHasta
       AND (@pCuenta = 0 OR o.CuentaId = @pCuenta)
     ORDER BY CASE WHEN o.Origen = 1 THEN 1 ELSE 2 END, o.Fecha, t.IdTipDoc, o.Numero;
END


GO

-- sp_igop_rpt_Resumen_Ingresos_Gastos
CREATE OR ALTER PROCEDURE dbo.sp_igop_rpt_Resumen_Ingresos_Gastos
    @pCompania INT, @pFecDesde DATE, @pFecHasta DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.Origen, TIPO = t.IdTipDoc, NoCuenta = c.NumCuenta, Concepto = o.IdConcepto, DESCRIPCION = k.Descripcion,
           INGRESOS = SUM(CASE WHEN o.Origen = 1 THEN o.Importe ELSE CAST(0 AS DECIMAL(18,2)) END),
           GASTOS   = SUM(CASE WHEN o.Origen = 2 THEN o.Importe ELSE CAST(0 AS DECIMAL(18,2)) END)
      FROM dbo.IgOperaciones o
           INNER JOIN dbo.IgConceptos k ON k.IdConcepto = o.IdConcepto
           INNER JOIN dbo.igTiposDocumentos t ON t.Id = o.IdTipoDocumento
           INNER JOIN dbo.IgCuentas c ON c.IdCuenta = o.CuentaId
     WHERE o.IdCompania = @pCompania AND o.Estado = 1 AND o.Fecha BETWEEN @pFecDesde AND @pFecHasta
     GROUP BY o.Origen, t.IdTipDoc, c.NumCuenta, o.IdConcepto, k.Descripcion
     ORDER BY o.Origen, t.IdTipDoc, c.NumCuenta, o.IdConcepto;
END


GO

-- spIgConceptos_Mant
CREATE OR ALTER PROCEDURE dbo.spIgConceptos_Mant
    @IdConcepto  INT,   -- 0 = nuevo
    @IdCompania  INT,
    @IdGrupo     INT,
    @Descripcion NVARCHAR(40),
    @Origen      INT,
    @IdCuentaIng INT = NULL,
    @IdTipFactura INT = NULL   -- tipo de factura que alimenta el concepto en la carga automatica (solo Ingresos)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Descripcion = LTRIM(RTRIM(ISNULL(@Descripcion, N'')));
    SET @IdCuentaIng = NULLIF(@IdCuentaIng, 0);
    SET @IdTipFactura = NULLIF(@IdTipFactura, 0);
    IF @IdTipFactura IS NOT NULL AND @Origen <> 1 THROW 50001, 'El tipo de factura solo aplica a conceptos de Ingresos.', 1;
    IF @IdTipFactura IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Codigos WHERE IdMCodigo = 2 AND IdCodigo = @IdTipFactura)
        THROW 50003, 'El tipo de factura no existe.', 1;
    -- Un tipo de factura alimenta un solo concepto por compania
    IF @IdTipFactura IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.IgConceptos k INNER JOIN dbo.IgGrupos g ON g.Id = k.IdGrupo
                                              WHERE g.IdCompania = @IdCompania AND k.IdTipFactura = @IdTipFactura AND k.IdConcepto <> @IdConcepto)
        THROW 50002, 'Ese tipo de factura ya alimenta a otro concepto.', 1;
    IF @Descripcion = N'' THROW 50001, 'La descripcion del concepto es obligatoria.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposOperaciones WHERE Id = @Origen) THROW 50001, 'El origen (tipo de operacion) no existe.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgGrupos WHERE Id = @IdGrupo AND IdCompania = @IdCompania) THROW 50003, 'El grupo no existe en esta compania.', 1;
    IF @IdConcepto = 0 AND NOT EXISTS (SELECT 1 FROM dbo.IgGrupos WHERE Id = @IdGrupo AND Estado = 1)
        THROW 50004, 'El grupo seleccionado esta inactivo.', 1;
    IF @IdCuentaIng IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuentaIng AND IdCompania = @IdCompania AND IdEstado = 1)
        THROW 50004, 'La cuenta de ingreso debe existir, estar activa y ser de esta compania.', 1;
    IF EXISTS (SELECT 1 FROM dbo.IgConceptos WHERE IdGrupo = @IdGrupo AND Descripcion = @Descripcion AND IdConcepto <> @IdConcepto)
        THROW 50002, 'Ya existe un concepto con esa descripcion en el grupo.', 1;

    IF @IdConcepto = 0
    BEGIN
        INSERT INTO dbo.IgConceptos (Descripcion, IdGrupo, Origen, IdCuentaIng, IdTipFactura) VALUES (@Descripcion, @IdGrupo, @Origen, @IdCuentaIng, @IdTipFactura);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdConcepto;
    END
    ELSE
    BEGIN
        DECLARE @GrupoActual INT, @OrigenActual INT;
        SELECT @GrupoActual = c.IdGrupo, @OrigenActual = c.Origen
          FROM dbo.IgConceptos c INNER JOIN dbo.IgGrupos g ON g.Id = c.IdGrupo
         WHERE c.IdConcepto = @IdConcepto AND g.IdCompania = @IdCompania;
        IF @GrupoActual IS NULL THROW 50003, 'El concepto no existe.', 1;
        -- Con operaciones registradas no se cambia el grupo ni el origen (las operaciones guardan ambos)
        IF (@IdGrupo <> @GrupoActual OR @Origen <> @OrigenActual) AND EXISTS (SELECT 1 FROM dbo.IgOperaciones WHERE IdConcepto = @IdConcepto)
            THROW 50004, 'No se puede cambiar el grupo ni el origen: el concepto tiene operaciones.', 1;
        UPDATE dbo.IgConceptos
           SET Descripcion = @Descripcion, IdGrupo = @IdGrupo, Origen = @Origen, IdCuentaIng = @IdCuentaIng, IdTipFactura = @IdTipFactura
         WHERE IdConcepto = @IdConcepto;
        SELECT @IdConcepto AS IdConcepto;
    END
END


GO

-- spIgCuentas_Est
CREATE OR ALTER PROCEDURE dbo.spIgCuentas_Est
    @IdCuenta INT, @Estado INT   -- 1 activa, 2 inactiva
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Estado NOT IN (1, 2) THROW 50001, 'Estado invalido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta) THROW 50003, 'La cuenta no existe.', 1;
    IF @Estado = 2 AND EXISTS (SELECT 1 FROM dbo.IgDepositos WHERE IdCuenta = @IdCuenta AND Estado = 'P')
        THROW 50004, 'No se puede inactivar: la cuenta tiene depositos pendientes.', 1;
    IF @Estado = 2 AND EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND Balance <> 0)
        THROW 50004, 'No se puede inactivar: la cuenta tiene balance distinto de cero.', 1;
    IF @Estado = 2 AND EXISTS (SELECT 1 FROM dbo.IgConceptos WHERE IdCuentaIng = @IdCuenta AND Estado = 1)
        THROW 50004, 'No se puede inactivar: es la cuenta de ingreso de conceptos activos.', 1;
    IF @Estado = 1 AND NOT EXISTS (SELECT 1 FROM dbo.IgCuentas c INNER JOIN dbo.IgBancos b ON b.IdBanco = c.IdBanco
                                    WHERE c.IdCuenta = @IdCuenta AND b.Estado = 'A')
        THROW 50004, 'No se puede activar: el banco de la cuenta esta inactivo.', 1;

    UPDATE dbo.IgCuentas SET IdEstado = @Estado WHERE IdCuenta = @IdCuenta;
END


GO

