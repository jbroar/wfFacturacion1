/*
  MODULO INGRESOS Y GASTOS (IG) - Asiento de apertura

  Los saldos iniciales de bancos (IgCuentas.SaldoInicial) y cajas (IgCajas.SaldoInicial) no generaban
  comprobante, por lo que la contabilidad arrancaba en cero. El asiento de apertura los lleva a libros:

      Debe : cuenta contable de cada banco / caja (una linea por origen, por su saldo inicial)
      Haber: cuenta de CAPITAL elegida (una linea por el total)

  - Un solo comprobante por moneda (el comprobante no maneja moneda: no se mezclan DOP y USD).
  - Solo entran bancos/cajas con IdCuentaContable, SaldoInicial > 0 y que no esten ya incluidos.
  - Cada origen guarda IdComprobanteApertura para no duplicarse; al anular el asiento se liberan y
    se puede generar de nuevo.
  - OrigenTabla = 'IgApertura' en el comprobante. Ejecutar con sqlcmd -I.
*/

IF COL_LENGTH('dbo.IgCuentas', 'IdComprobanteApertura') IS NULL
    ALTER TABLE dbo.IgCuentas ADD IdComprobanteApertura BIGINT NULL;
IF COL_LENGTH('dbo.IgCajas', 'IdComprobanteApertura') IS NULL
    ALTER TABLE dbo.IgCajas ADD IdComprobanteApertura BIGINT NULL;
GO

IF OBJECT_ID('dbo.FK_IgCuentas_Apertura', 'F') IS NULL
    ALTER TABLE dbo.IgCuentas ADD CONSTRAINT FK_IgCuentas_Apertura FOREIGN KEY (IdComprobanteApertura) REFERENCES dbo.IgComprobantes (IdComprobante);
IF OBJECT_ID('dbo.FK_IgCajas_Apertura', 'F') IS NULL
    ALTER TABLE dbo.IgCajas ADD CONSTRAINT FK_IgCajas_Apertura FOREIGN KEY (IdComprobanteApertura) REFERENCES dbo.IgComprobantes (IdComprobante);
GO

-- Saldos iniciales por incluir en el asiento de la moneda indicada
CREATE OR ALTER PROCEDURE dbo.spIgApertura_Pendientes
    @IdCompania INT, @Moneda CHAR(3)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Origen = CAST('Cuenta bancaria' AS VARCHAR(20)), Id = c.IdCuenta,
           Descripcion = b.Nombre + ' - ' + c.DescCuenta + ' (' + c.NumCuenta + ')',
           c.Moneda, c.SaldoInicial,
           CuentaContable = cc.Codigo + ' - ' + cc.Nombre,
           Incluible = CAST(CASE WHEN cc.IdCuentaContable IS NULL THEN 0 ELSE 1 END AS BIT)
      FROM dbo.IgCuentas c
           INNER JOIN dbo.IgBancos b ON b.IdBanco = c.IdBanco
           LEFT JOIN dbo.IgCuentasContables cc ON cc.IdCuentaContable = c.IdCuentaContable
     WHERE c.IdCompania = @IdCompania AND c.Moneda = @Moneda AND c.SaldoInicial > 0 AND c.IdComprobanteApertura IS NULL
    UNION ALL
    SELECT 'Caja', k.IdCaja, k.Nombre, k.Moneda, k.SaldoInicial,
           cc.Codigo + ' - ' + cc.Nombre,
           CAST(CASE WHEN cc.IdCuentaContable IS NULL THEN 0 ELSE 1 END AS BIT)
      FROM dbo.IgCajas k
           LEFT JOIN dbo.IgCuentasContables cc ON cc.IdCuentaContable = k.IdCuentaContable
     WHERE k.IdCompania = @IdCompania AND k.Moneda = @Moneda AND k.SaldoInicial > 0 AND k.IdComprobanteApertura IS NULL
     ORDER BY 1, 3;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgApertura_Generar
    @IdCompania      INT,
    @Fecha           DATE,
    @Moneda          CHAR(3),
    @IdCuentaCapital INT,
    @IdUsuario       INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Moneda = UPPER(LTRIM(RTRIM(ISNULL(@Moneda, ''))));
    IF @Moneda NOT IN ('DOP', 'USD', 'EUR') THROW 50001, 'Moneda invalida.', 1;
    IF @Fecha IS NULL THROW 50001, 'La fecha del asiento de apertura es obligatoria.', 1;
    IF @Fecha > CAST(GETDATE() AS DATE) THROW 50001, 'La fecha del asiento de apertura no puede ser futura.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgCuentasContables WHERE IdCuentaContable = @IdCuentaCapital AND IdCompania = @IdCompania
                      AND Estado = 'A' AND AceptaMovimiento = 1 AND TipoCuenta = 'CAPITAL')
        THROW 50004, 'La contrapartida debe ser una cuenta contable de tipo CAPITAL, activa y que acepte movimientos.', 1;

    BEGIN TRANSACTION;

    -- Lineas a debitar (bloquea los origenes para que dos usuarios no generen el mismo asiento)
    DECLARE @L TABLE (Linea INT IDENTITY(1,1), Origen CHAR(1), IdOrigen INT, IdCuentaContable INT, Monto DECIMAL(18,2), Descripcion VARCHAR(250));
    INSERT INTO @L (Origen, IdOrigen, IdCuentaContable, Monto, Descripcion)
    SELECT 'C', c.IdCuenta, c.IdCuentaContable, c.SaldoInicial, LEFT('Saldo inicial cuenta ' + c.NumCuenta, 250)
      FROM dbo.IgCuentas c WITH (UPDLOCK, HOLDLOCK)
     WHERE c.IdCompania = @IdCompania AND c.Moneda = @Moneda AND c.SaldoInicial > 0
       AND c.IdComprobanteApertura IS NULL AND c.IdCuentaContable IS NOT NULL
    UNION ALL
    SELECT 'K', k.IdCaja, k.IdCuentaContable, k.SaldoInicial, LEFT('Saldo inicial caja ' + k.Nombre, 250)
      FROM dbo.IgCajas k WITH (UPDLOCK, HOLDLOCK)
     WHERE k.IdCompania = @IdCompania AND k.Moneda = @Moneda AND k.SaldoInicial > 0
       AND k.IdComprobanteApertura IS NULL AND k.IdCuentaContable IS NOT NULL;

    IF NOT EXISTS (SELECT 1 FROM @L) THROW 50004, 'No hay saldos iniciales pendientes con cuenta contable para esa moneda.', 1;
    IF EXISTS (SELECT 1 FROM @L WHERE IdCuentaContable = @IdCuentaCapital)
        THROW 50001, 'La cuenta de capital no puede ser la misma que la de un banco o caja.', 1;
    IF EXISTS (SELECT 1 FROM @L l WHERE NOT EXISTS (SELECT 1 FROM dbo.IgCuentasContables cc
                  WHERE cc.IdCuentaContable = l.IdCuentaContable AND cc.Estado = 'A' AND cc.AceptaMovimiento = 1))
        THROW 50004, 'Alguna cuenta contable de banco o caja esta inactiva o no acepta movimientos.', 1;

    DECLARE @Total DECIMAL(18,2) = (SELECT SUM(Monto) FROM @L);
    DECLARE @Numero INT;
    SELECT @Numero = ISNULL(MAX(Numero), 0) + 1 FROM dbo.IgComprobantes WITH (UPDLOCK, HOLDLOCK) WHERE IdCompania = @IdCompania;

    DECLARE @IdComp BIGINT;
    INSERT INTO dbo.IgComprobantes (IdCompania, Numero, Fecha, Concepto, OrigenTabla, IdOrigen, TotalDebito, TotalCredito, IdUsuario)
    VALUES (@IdCompania, @Numero, @Fecha, 'Asiento de apertura ' + @Moneda, 'IgApertura', NULL, @Total, @Total, @IdUsuario);
    SET @IdComp = SCOPE_IDENTITY();

    INSERT INTO dbo.IgComprobantesDetalle (IdComprobante, Linea, IdCuentaContable, Debito, Credito, Descripcion)
    SELECT @IdComp, Linea, IdCuentaContable, Monto, 0, Descripcion FROM @L;
    INSERT INTO dbo.IgComprobantesDetalle (IdComprobante, Linea, IdCuentaContable, Debito, Credito, Descripcion)
    VALUES (@IdComp, (SELECT MAX(Linea) FROM @L) + 1, @IdCuentaCapital, 0, @Total, 'Capital inicial ' + @Moneda);

    UPDATE c SET IdComprobanteApertura = @IdComp
      FROM dbo.IgCuentas c INNER JOIN @L l ON l.Origen = 'C' AND l.IdOrigen = c.IdCuenta;
    UPDATE k SET IdComprobanteApertura = @IdComp
      FROM dbo.IgCajas k INNER JOIN @L l ON l.Origen = 'K' AND l.IdOrigen = k.IdCaja;

    COMMIT TRANSACTION;
    SELECT @IdComp AS IdComprobante;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgApertura_Anular
    @IdCompania INT, @IdComprobante BIGINT, @Observacion VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Observacion = NULLIF(LTRIM(RTRIM(@Observacion)), '');
    IF @Observacion IS NULL THROW 50001, 'Indique el motivo de la anulacion.', 1;

    BEGIN TRANSACTION;
    DECLARE @Estado CHAR(1), @Origen VARCHAR(30);
    SELECT @Estado = Estado, @Origen = OrigenTabla FROM dbo.IgComprobantes WITH (UPDLOCK)
     WHERE IdComprobante = @IdComprobante AND IdCompania = @IdCompania;
    IF @Estado IS NULL THROW 50003, 'El comprobante no existe.', 1;
    IF @Origen <> 'IgApertura' THROW 50004, 'El comprobante no es un asiento de apertura.', 1;
    IF @Estado = 'X' THROW 50004, 'El asiento de apertura ya esta anulado.', 1;

    EXEC dbo.spIgComprobantes_Anular @IdComprobante, @Observacion;
    -- Se liberan los origenes para poder generar el asiento de nuevo
    UPDATE dbo.IgCuentas SET IdComprobanteApertura = NULL WHERE IdComprobanteApertura = @IdComprobante;
    UPDATE dbo.IgCajas SET IdComprobanteApertura = NULL WHERE IdComprobanteApertura = @IdComprobante;
    COMMIT TRANSACTION;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgApertura_List
    @IdCompania INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdComprobante, Numero, Fecha = CONVERT(VARCHAR(10), Fecha, 103), Concepto, OrigenTabla, IdOrigen,
           TotalDebito, TotalCredito, Estado, DescEstado = CASE Estado WHEN 'A' THEN 'Vigente' ELSE 'Anulado' END, Observacion
      FROM dbo.IgComprobantes
     WHERE IdCompania = @IdCompania AND OrigenTabla = 'IgApertura'
     ORDER BY Fecha DESC, Numero DESC;
END
GO

PRINT 'Asiento de apertura IG completado.';
GO
