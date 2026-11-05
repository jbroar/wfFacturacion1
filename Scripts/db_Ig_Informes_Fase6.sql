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

PRINT 'Fase 6 IG (informes) completada.';
GO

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

-- Lista de ingresos y gastos de UNA cuenta (0 = todas)
CREATE OR ALTER PROCEDURE dbo.sp_igop_rpt_Ingresos_Gastos_Cta
    @pCompania INT, @pCuenta INT = 0, @pFecDesde DATE, @pFecHasta DATE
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
       AND (@pCuenta = 0 OR o.CuentaId = @pCuenta)
     ORDER BY o.Fecha, t.IdTipDoc, o.Numero;
END
GO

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
