/*
  MODULO INGRESOS Y GASTOS (IG) - Fase 4: Reportes

    spIgRpt_EstadoCuenta   Movimientos vigentes de una cuenta bancaria con saldo corrido
                           (primera fila = SALDO ANTERIOR: saldo inicial + movimientos previos al rango).
    spIgRpt_EstadoCaja     Igual, para una caja.
    spIgRpt_LibroDiario    Lineas de comprobantes contables por fecha y numero.
    spIgRpt_Balanza        Balanza de comprobacion por cuenta contable: saldo anterior, debitos,
                           creditos y saldo final. Naturaleza: ACTIVO/GASTO deudora (D - C);
                           PASIVO/CAPITAL/INGRESO acreedora (C - D). Solo comprobantes vigentes.

  Todos son de solo lectura. Ejecutar con sqlcmd -I.
*/

CREATE OR ALTER PROCEDURE dbo.spIgRpt_EstadoCuenta
    @IdCompania INT, @IdCuenta INT, @Desde DATE, @Hasta DATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SaldoInicial DECIMAL(18,2);
    SELECT @SaldoInicial = SaldoInicial FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;
    IF @SaldoInicial IS NULL THROW 50003, 'La cuenta bancaria no existe.', 1;

    DECLARE @Anterior DECIMAL(18,2) = @SaldoInicial + ISNULL((
        SELECT SUM(CAST(Signo AS DECIMAL(18,2)) * Monto) FROM dbo.IgMovimientosBancarios
         WHERE IdCuenta = @IdCuenta AND Estado = 'A' AND CAST(FechaMovimiento AS DATE) < @Desde), 0);

    ;WITH m AS (
        SELECT IdMovimiento, FechaOrden = FechaMovimiento, TipoMovimiento, NumeroReferencia, Concepto,
               Entrada = CASE WHEN Signo = 1 THEN Monto ELSE CAST(0 AS DECIMAL(18,2)) END,
               Salida  = CASE WHEN Signo = -1 THEN Monto ELSE CAST(0 AS DECIMAL(18,2)) END,
               Conciliado = CAST(CASE WHEN IdConciliacion IS NULL THEN 0 ELSE 1 END AS BIT)
          FROM dbo.IgMovimientosBancarios
         WHERE IdCuenta = @IdCuenta AND Estado = 'A' AND CAST(FechaMovimiento AS DATE) BETWEEN @Desde AND @Hasta
    )
    SELECT Orden = 0, IdMovimiento = CAST(NULL AS BIGINT), FechaOrden = CAST(NULL AS DATETIME2(0)),
           Fecha = CAST('' AS VARCHAR(10)), DescTipo = CAST('SALDO ANTERIOR' AS VARCHAR(30)),
           NumeroReferencia = CAST(NULL AS VARCHAR(50)), Concepto = CAST(NULL AS VARCHAR(250)),
           Entrada = CAST(0 AS DECIMAL(18,2)), Salida = CAST(0 AS DECIMAL(18,2)), Saldo = @Anterior, Conciliado = CAST(0 AS BIT)
    UNION ALL
    SELECT 1, IdMovimiento, FechaOrden, CONVERT(VARCHAR(10), FechaOrden, 103),
           CASE TipoMovimiento
                WHEN 'DEPOSITO' THEN 'Deposito' WHEN 'RETIRO' THEN 'Retiro'
                WHEN 'TRANSFERENCIA_ENVIADA' THEN 'Transf. enviada' WHEN 'TRANSFERENCIA_RECIBIDA' THEN 'Transf. recibida'
                WHEN 'NOTA_CREDITO' THEN 'Nota credito' WHEN 'NOTA_DEBITO' THEN 'Nota debito' ELSE 'Cheque' END,
           NumeroReferencia, Concepto, Entrada, Salida,
           @Anterior + SUM(Entrada - Salida) OVER (ORDER BY FechaOrden, IdMovimiento ROWS UNBOUNDED PRECEDING),
           Conciliado
      FROM m
     ORDER BY Orden, FechaOrden, IdMovimiento;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgRpt_EstadoCaja
    @IdCompania INT, @IdCaja INT, @Desde DATE, @Hasta DATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SaldoInicial DECIMAL(18,2);
    SELECT @SaldoInicial = SaldoInicial FROM dbo.IgCajas WHERE IdCaja = @IdCaja AND IdCompania = @IdCompania;
    IF @SaldoInicial IS NULL THROW 50003, 'La caja no existe.', 1;

    DECLARE @Anterior DECIMAL(18,2) = @SaldoInicial + ISNULL((
        SELECT SUM(CAST(Signo AS DECIMAL(18,2)) * Monto) FROM dbo.IgMovimientosCaja
         WHERE IdCaja = @IdCaja AND Estado = 'A' AND CAST(FechaMovimiento AS DATE) < @Desde), 0);

    ;WITH m AS (
        SELECT IdMovimiento = IdMovimientoCaja, FechaOrden = FechaMovimiento, TipoMovimiento, Concepto, OrigenTabla, IdOrigen,
               Entrada = CASE WHEN Signo = 1 THEN Monto ELSE CAST(0 AS DECIMAL(18,2)) END,
               Salida  = CASE WHEN Signo = -1 THEN Monto ELSE CAST(0 AS DECIMAL(18,2)) END
          FROM dbo.IgMovimientosCaja
         WHERE IdCaja = @IdCaja AND Estado = 'A' AND CAST(FechaMovimiento AS DATE) BETWEEN @Desde AND @Hasta
    )
    SELECT Orden = 0, IdMovimiento = CAST(NULL AS BIGINT), FechaOrden = CAST(NULL AS DATETIME2(0)),
           Fecha = CAST('' AS VARCHAR(10)), DescTipo = CAST('SALDO ANTERIOR' AS VARCHAR(30)),
           NumeroReferencia = CAST(NULL AS VARCHAR(50)), Concepto = CAST(NULL AS VARCHAR(250)),
           Entrada = CAST(0 AS DECIMAL(18,2)), Salida = CAST(0 AS DECIMAL(18,2)), Saldo = @Anterior, Conciliado = CAST(0 AS BIT)
    UNION ALL
    SELECT 1, IdMovimiento, FechaOrden, CONVERT(VARCHAR(10), FechaOrden, 103),
           CASE TipoMovimiento WHEN 'ENTRADA' THEN 'Entrada' ELSE 'Salida' END,
           CASE WHEN OrigenTabla IS NULL THEN NULL ELSE OrigenTabla + ' ' + CAST(IdOrigen AS VARCHAR(20)) END,
           Concepto, Entrada, Salida,
           @Anterior + SUM(Entrada - Salida) OVER (ORDER BY FechaOrden, IdMovimiento ROWS UNBOUNDED PRECEDING),
           CAST(0 AS BIT)
      FROM m
     ORDER BY Orden, FechaOrden, IdMovimiento;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgRpt_LibroDiario
    @IdCompania INT, @Desde DATE, @Hasta DATE, @IncluirAnulados BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Fecha = CONVERT(VARCHAR(10), c.Fecha, 103), c.Numero, c.Concepto, cc.Codigo, Nombre = cc.Nombre,
           d.Debito, d.Credito, c.Estado
      FROM dbo.IgComprobantes c
           INNER JOIN dbo.IgComprobantesDetalle d ON d.IdComprobante = c.IdComprobante
           INNER JOIN dbo.IgCuentasContables cc ON cc.IdCuentaContable = d.IdCuentaContable
     WHERE c.IdCompania = @IdCompania AND c.Fecha BETWEEN @Desde AND @Hasta
       AND (@IncluirAnulados = 1 OR c.Estado = 'A')
     ORDER BY c.Fecha, c.Numero, d.Linea;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgRpt_Balanza
    @IdCompania INT, @Desde DATE, @Hasta DATE
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH mov AS (
        SELECT d.IdCuentaContable,
               DAnt = SUM(CASE WHEN c.Fecha <  @Desde THEN d.Debito  ELSE 0 END),
               CAnt = SUM(CASE WHEN c.Fecha <  @Desde THEN d.Credito ELSE 0 END),
               DPer = SUM(CASE WHEN c.Fecha >= @Desde THEN d.Debito  ELSE 0 END),
               CPer = SUM(CASE WHEN c.Fecha >= @Desde THEN d.Credito ELSE 0 END)
          FROM dbo.IgComprobantesDetalle d
               INNER JOIN dbo.IgComprobantes c ON c.IdComprobante = d.IdComprobante
         WHERE c.IdCompania = @IdCompania AND c.Estado = 'A' AND c.Fecha <= @Hasta
         GROUP BY d.IdCuentaContable
    )
    SELECT cc.Codigo, cc.Nombre, cc.TipoCuenta,
           SaldoAnterior = CAST(CASE WHEN cc.TipoCuenta IN ('ACTIVO', 'GASTO') THEN m.DAnt - m.CAnt ELSE m.CAnt - m.DAnt END AS DECIMAL(18,2)),
           Debitos  = CAST(m.DPer AS DECIMAL(18,2)),
           Creditos = CAST(m.CPer AS DECIMAL(18,2)),
           SaldoFinal = CAST(CASE WHEN cc.TipoCuenta IN ('ACTIVO', 'GASTO') THEN (m.DAnt + m.DPer) - (m.CAnt + m.CPer)
                                  ELSE (m.CAnt + m.CPer) - (m.DAnt + m.DPer) END AS DECIMAL(18,2))
      FROM mov m INNER JOIN dbo.IgCuentasContables cc ON cc.IdCuentaContable = m.IdCuentaContable
     WHERE cc.IdCompania = @IdCompania
     ORDER BY cc.Codigo;
END
GO

PRINT 'Fase 4 IG (Reportes) completada.';
GO
