/*
  MODULO INGRESOS Y GASTOS (IG) - Fase 2: Movimientos bancarios y balance de cuentas

  IgCuentas -> IgMovimientosBancarios  (Deposito, Retiro, Transferencia, Nota de credito,
                                        Nota de debito, Cheque)

  Balance = SaldoInicial + SUM(Signo * Monto)  de los movimientos vigentes (Estado = 'A')
    Suman : DEPOSITO, TRANSFERENCIA_RECIBIDA, NOTA_CREDITO
    Restan: RETIRO, TRANSFERENCIA_ENVIADA, CHEQUE, NOTA_DEBITO

  - IgCuentas.Balance se mantiene SIEMPRE recalculado por spIgCuentas_RecalcBalance
    (nunca se edita a mano), asi no hay deriva.
  - Un movimiento no se edita; se anula (Estado 'X') y el balance se recalcula.
  - Los DEPOSITO nacen al confirmar un IgDepositos y se revierten al anularlo.
  - Una transferencia genera 2 movimientos enlazados (ENVIADA / RECIBIDA); se anulan juntos.
  - No se permite dejar una cuenta con balance negativo.
  - Quedan columnas IdCaja / IdComprobanteContable / IdConciliacion para la Fase 3.

  Ejecutar con sqlcmd -I.
*/

-- ============================================================
-- 1. Tabla IgMovimientosBancarios
-- ============================================================
IF OBJECT_ID('dbo.IgMovimientosBancarios', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.IgMovimientosBancarios
    (
        IdMovimiento           BIGINT IDENTITY(1,1) NOT NULL,
        IdCompania             INT           NOT NULL,
        IdCuenta               INT           NOT NULL,
        FechaMovimiento        DATETIME2(0)  NOT NULL,
        TipoMovimiento         VARCHAR(25)   NOT NULL,
        Monto                  DECIMAL(18,2) NOT NULL,
        -- +1 acredita la cuenta, -1 la debita
        Signo AS (CASE WHEN TipoMovimiento IN ('DEPOSITO', 'TRANSFERENCIA_RECIBIDA', 'NOTA_CREDITO')
                       THEN CAST(1 AS SMALLINT) ELSE CAST(-1 AS SMALLINT) END) PERSISTED,
        NumeroReferencia       VARCHAR(50)   NULL,
        Concepto               VARCHAR(250)  NULL,
        Beneficiario           VARCHAR(150)  NULL,

        IdCuentaContraparte    INT    NULL,   -- transferencias: la otra cuenta
        IdMovimientoRelacionado BIGINT NULL,  -- transferencias: la otra pata
        OrigenTabla            VARCHAR(30) NULL,   -- ej. 'IgDepositos'
        IdOrigen               BIGINT NULL,

        Estado                 CHAR(1)       NOT NULL CONSTRAINT DF_IgMov_Estado DEFAULT 'A',   -- A vigente, X anulado
        Observacion            VARCHAR(500)  NULL,

        -- Enlaces para la Fase 3 (sin FK hasta que existan las tablas)
        IdCaja                 INT    NULL,
        IdComprobanteContable  BIGINT NULL,
        IdConciliacion         BIGINT NULL,

        IdUsuario              INT          NULL,
        FechaRegistro          DATETIME2(0) NOT NULL CONSTRAINT DF_IgMov_FechaRegistro DEFAULT SYSDATETIME(),

        CONSTRAINT PK_IgMovimientosBancarios PRIMARY KEY (IdMovimiento),
        CONSTRAINT FK_IgMov_IgCuentas      FOREIGN KEY (IdCuenta) REFERENCES dbo.IgCuentas (IdCuenta),
        CONSTRAINT FK_IgMov_Contraparte    FOREIGN KEY (IdCuentaContraparte) REFERENCES dbo.IgCuentas (IdCuenta),
        CONSTRAINT FK_IgMov_Relacionado    FOREIGN KEY (IdMovimientoRelacionado) REFERENCES dbo.IgMovimientosBancarios (IdMovimiento),
        CONSTRAINT CK_IgMov_Monto  CHECK (Monto > 0),
        CONSTRAINT CK_IgMov_Tipo   CHECK (TipoMovimiento IN ('DEPOSITO', 'RETIRO', 'TRANSFERENCIA_ENVIADA',
                                          'TRANSFERENCIA_RECIBIDA', 'NOTA_CREDITO', 'NOTA_DEBITO', 'CHEQUE')),
        CONSTRAINT CK_IgMov_Estado CHECK (Estado IN ('A', 'X'))
    );

    -- Un numero de cheque no se usa dos veces en la misma cuenta
    CREATE UNIQUE INDEX UX_IgMov_Cheque
        ON dbo.IgMovimientosBancarios (IdCuenta, NumeroReferencia)
        WHERE TipoMovimiento = 'CHEQUE' AND Estado = 'A' AND NumeroReferencia IS NOT NULL;

    CREATE INDEX IX_IgMov_Cuenta_Fecha ON dbo.IgMovimientosBancarios (IdCuenta, FechaMovimiento) INCLUDE (Monto, Estado);
    CREATE INDEX IX_IgMov_Origen ON dbo.IgMovimientosBancarios (OrigenTabla, IdOrigen) WHERE OrigenTabla IS NOT NULL;
    PRINT 'OK: IgMovimientosBancarios creada.';
END
GO

-- ============================================================
-- 2. Balance de la cuenta (recalculo)
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgCuentas_RecalcBalance
    @IdCuenta INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE c
       SET Balance = c.SaldoInicial + ISNULL(m.Neto, 0)
      FROM dbo.IgCuentas c
           OUTER APPLY (SELECT SUM(CAST(Signo AS DECIMAL(18,2)) * Monto) AS Neto
                          FROM dbo.IgMovimientosBancarios
                         WHERE IdCuenta = c.IdCuenta AND Estado = 'A') m
     WHERE c.IdCuenta = @IdCuenta;
END
GO

-- ============================================================
-- 3. Registrar un movimiento (uso interno; exige transaccion abierta)
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgMovimientos_Registrar
    @IdCompania        INT,
    @IdCuenta          INT,
    @Fecha             DATE,
    @Tipo              VARCHAR(25),
    @Monto             DECIMAL(18,2),
    @NumeroReferencia  VARCHAR(50)  = NULL,
    @Concepto          VARCHAR(250) = NULL,
    @Beneficiario      VARCHAR(150) = NULL,
    @OrigenTabla       VARCHAR(30)  = NULL,
    @IdOrigen          BIGINT       = NULL,
    @IdUsuario         INT          = NULL,
    @IdMovimiento      BIGINT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @@TRANCOUNT = 0 THROW 50000, 'spIgMovimientos_Registrar debe ejecutarse dentro de una transaccion.', 1;
    IF @Fecha IS NULL THROW 50001, 'La fecha del movimiento es obligatoria.', 1;
    IF @Fecha > CAST(GETDATE() AS DATE) THROW 50001, 'La fecha del movimiento no puede ser futura.', 1;
    IF @Monto IS NULL OR @Monto <= 0 THROW 50001, 'El monto debe ser mayor que cero.', 1;

    DECLARE @Signo SMALLINT = CASE WHEN @Tipo IN ('DEPOSITO', 'TRANSFERENCIA_RECIBIDA', 'NOTA_CREDITO') THEN 1 ELSE -1 END;
    DECLARE @SaldoInicial DECIMAL(18,2), @Estado NVARCHAR(2);

    -- Se bloquea la fila de la cuenta para que dos operaciones simultaneas no sobregiren
    SELECT @SaldoInicial = SaldoInicial, @Estado = RTRIM(Estado)
      FROM dbo.IgCuentas WITH (UPDLOCK, HOLDLOCK)
     WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;

    IF @SaldoInicial IS NULL THROW 50003, 'La cuenta bancaria no existe.', 1;
    IF @Estado <> 'A' THROW 50004, 'La cuenta bancaria esta inactiva.', 1;

    IF @Signo = -1
    BEGIN
        DECLARE @Balance DECIMAL(18,2) = @SaldoInicial + ISNULL((SELECT SUM(CAST(Signo AS DECIMAL(18,2)) * Monto)
                              FROM dbo.IgMovimientosBancarios WHERE IdCuenta = @IdCuenta AND Estado = 'A'), 0);
        IF @Balance - @Monto < 0
        BEGIN
            DECLARE @Msg NVARCHAR(200) = N'Fondos insuficientes. Balance disponible: ' + CONVERT(NVARCHAR(30), @Balance, 1);
            THROW 50005, @Msg, 1;
        END
    END

    INSERT INTO dbo.IgMovimientosBancarios (IdCompania, IdCuenta, FechaMovimiento, TipoMovimiento, Monto,
                                            NumeroReferencia, Concepto, Beneficiario, OrigenTabla, IdOrigen, IdUsuario)
    VALUES (@IdCompania, @IdCuenta, @Fecha, @Tipo, @Monto,
            @NumeroReferencia, @Concepto, @Beneficiario, @OrigenTabla, @IdOrigen, @IdUsuario);
    SET @IdMovimiento = SCOPE_IDENTITY();

    EXEC dbo.spIgCuentas_RecalcBalance @IdCuenta;
END
GO

-- ============================================================
-- 4. Revertir (anular) un movimiento (uso interno; exige transaccion abierta)
--    Si es una transferencia anula tambien la otra pata.
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgMovimientos_Revertir
    @IdCompania   INT,
    @IdMovimiento BIGINT,
    @Observacion  VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @@TRANCOUNT = 0 THROW 50000, 'spIgMovimientos_Revertir debe ejecutarse dentro de una transaccion.', 1;

    DECLARE @Patas TABLE (IdMovimiento BIGINT PRIMARY KEY);
    INSERT INTO @Patas
    SELECT @IdMovimiento
    UNION
    SELECT IdMovimientoRelacionado FROM dbo.IgMovimientosBancarios
     WHERE IdMovimiento = @IdMovimiento AND IdMovimientoRelacionado IS NOT NULL;

    IF EXISTS (SELECT 1 FROM dbo.IgMovimientosBancarios m INNER JOIN @Patas p ON p.IdMovimiento = m.IdMovimiento
                WHERE m.IdCompania <> @IdCompania)
        THROW 50003, 'El movimiento no existe.', 1;
    IF EXISTS (SELECT 1 FROM dbo.IgMovimientosBancarios m INNER JOIN @Patas p ON p.IdMovimiento = m.IdMovimiento
                WHERE m.IdConciliacion IS NOT NULL)
        THROW 50004, 'El movimiento esta conciliado y no se puede anular.', 1;

    -- Bloqueo de las cuentas afectadas
    DECLARE @Cuentas TABLE (IdCuenta INT PRIMARY KEY);
    INSERT INTO @Cuentas
    SELECT DISTINCT m.IdCuenta FROM dbo.IgMovimientosBancarios m INNER JOIN @Patas p ON p.IdMovimiento = m.IdMovimiento
     WHERE m.Estado = 'A';
    IF EXISTS (SELECT 1 FROM dbo.IgCuentas c WITH (UPDLOCK, HOLDLOCK) INNER JOIN @Cuentas x ON x.IdCuenta = c.IdCuenta)
        PRINT '';   -- el IF EXISTS solo sirve para tomar el bloqueo, sin devolver filas

    UPDATE m SET Estado = 'X', Observacion = ISNULL(@Observacion, m.Observacion)
      FROM dbo.IgMovimientosBancarios m INNER JOIN @Patas p ON p.IdMovimiento = m.IdMovimiento
     WHERE m.Estado = 'A';

    -- Revertir un credito puede dejar la cuenta en negativo: se valida y se recalcula
    DECLARE @IdCuenta INT;
    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR SELECT IdCuenta FROM @Cuentas;
    OPEN cur; FETCH NEXT FROM cur INTO @IdCuenta;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC dbo.spIgCuentas_RecalcBalance @IdCuenta;
        IF EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND Balance < 0)
            THROW 50005, 'No se puede anular: la cuenta quedaria con balance negativo.', 1;
        FETCH NEXT FROM cur INTO @IdCuenta;
    END
    CLOSE cur; DEALLOCATE cur;
END
GO

-- ============================================================
-- 5. Movimientos manuales (Retiro, Cheque, Nota credito/debito, Transferencia)
--    El DEPOSITO solo nace al confirmar un IgDepositos.
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgMovimientos_Mant
    @IdCompania        INT,
    @IdCuenta          INT,
    @FechaMovimiento   DATE,
    @TipoMovimiento    VARCHAR(25),   -- RETIRO | CHEQUE | NOTA_CREDITO | NOTA_DEBITO | TRANSFERENCIA
    @Monto             DECIMAL(18,2),
    @NumeroReferencia  VARCHAR(50)  = NULL,
    @Concepto          VARCHAR(250) = NULL,
    @Beneficiario      VARCHAR(150) = NULL,
    @IdCuentaDestino   INT          = NULL,
    @IdUsuario         INT          = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @TipoMovimiento   = UPPER(LTRIM(RTRIM(ISNULL(@TipoMovimiento, ''))));
    SET @NumeroReferencia = NULLIF(LTRIM(RTRIM(@NumeroReferencia)), '');
    SET @Concepto         = NULLIF(LTRIM(RTRIM(@Concepto)), '');
    SET @Beneficiario     = NULLIF(LTRIM(RTRIM(@Beneficiario)), '');

    IF @TipoMovimiento NOT IN ('RETIRO', 'CHEQUE', 'NOTA_CREDITO', 'NOTA_DEBITO', 'TRANSFERENCIA')
        THROW 50001, 'Tipo de movimiento invalido. Los depositos se registran en el programa de Depositos.', 1;
    IF @TipoMovimiento = 'CHEQUE' AND @NumeroReferencia IS NULL
        THROW 50001, 'El numero de cheque es obligatorio.', 1;
    IF @TipoMovimiento = 'CHEQUE' AND @Beneficiario IS NULL
        THROW 50001, 'El beneficiario del cheque es obligatorio.', 1;
    IF @TipoMovimiento IN ('RETIRO', 'NOTA_CREDITO', 'NOTA_DEBITO', 'TRANSFERENCIA') AND @Concepto IS NULL
        THROW 50001, 'El concepto es obligatorio.', 1;

    IF @TipoMovimiento = 'CHEQUE'
       AND EXISTS (SELECT 1 FROM dbo.IgMovimientosBancarios
                    WHERE IdCuenta = @IdCuenta AND TipoMovimiento = 'CHEQUE' AND Estado = 'A' AND NumeroReferencia = @NumeroReferencia)
        THROW 50002, 'Ese numero de cheque ya fue registrado en esta cuenta.', 1;

    DECLARE @Id BIGINT, @IdRecibida BIGINT;

    BEGIN TRANSACTION;

    IF @TipoMovimiento = 'TRANSFERENCIA'
    BEGIN
        IF @IdCuentaDestino IS NULL OR @IdCuentaDestino = 0 THROW 50001, 'Seleccione la cuenta destino.', 1;
        IF @IdCuentaDestino = @IdCuenta THROW 50001, 'La cuenta destino debe ser distinta de la cuenta origen.', 1;

        DECLARE @MonedaOrigen CHAR(3), @MonedaDestino CHAR(3);
        SELECT @MonedaOrigen = Moneda FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;
        SELECT @MonedaDestino = Moneda FROM dbo.IgCuentas WHERE IdCuenta = @IdCuentaDestino AND IdCompania = @IdCompania;
        IF @MonedaDestino IS NULL THROW 50003, 'La cuenta destino no existe.', 1;
        IF @MonedaOrigen <> @MonedaDestino THROW 50001, 'Las cuentas deben tener la misma moneda.', 1;

        EXEC dbo.spIgMovimientos_Registrar @IdCompania, @IdCuenta, @FechaMovimiento, 'TRANSFERENCIA_ENVIADA', @Monto,
             @NumeroReferencia, @Concepto, @Beneficiario, NULL, NULL, @IdUsuario, @Id OUTPUT;
        EXEC dbo.spIgMovimientos_Registrar @IdCompania, @IdCuentaDestino, @FechaMovimiento, 'TRANSFERENCIA_RECIBIDA', @Monto,
             @NumeroReferencia, @Concepto, @Beneficiario, NULL, NULL, @IdUsuario, @IdRecibida OUTPUT;

        UPDATE dbo.IgMovimientosBancarios SET IdMovimientoRelacionado = @IdRecibida, IdCuentaContraparte = @IdCuentaDestino
         WHERE IdMovimiento = @Id;
        UPDATE dbo.IgMovimientosBancarios SET IdMovimientoRelacionado = @Id, IdCuentaContraparte = @IdCuenta
         WHERE IdMovimiento = @IdRecibida;
    END
    ELSE
        EXEC dbo.spIgMovimientos_Registrar @IdCompania, @IdCuenta, @FechaMovimiento, @TipoMovimiento, @Monto,
             @NumeroReferencia, @Concepto, @Beneficiario, NULL, NULL, @IdUsuario, @Id OUTPUT;

    COMMIT TRANSACTION;
    SELECT @Id AS IdMovimiento;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgMovimientos_Anular
    @IdCompania   INT,
    @IdMovimiento BIGINT,
    @Observacion  VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Observacion = NULLIF(LTRIM(RTRIM(@Observacion)), '');
    IF @Observacion IS NULL THROW 50001, 'Indique el motivo de la anulacion.', 1;

    DECLARE @Estado CHAR(1), @Origen VARCHAR(30);
    SELECT @Estado = Estado, @Origen = OrigenTabla
      FROM dbo.IgMovimientosBancarios WHERE IdMovimiento = @IdMovimiento AND IdCompania = @IdCompania;
    IF @Estado IS NULL THROW 50003, 'El movimiento no existe.', 1;
    IF @Estado = 'X'   THROW 50004, 'El movimiento ya esta anulado.', 1;
    IF @Origen IS NOT NULL
        THROW 50004, 'Este movimiento nace de un deposito: anule el deposito para revertirlo.', 1;

    BEGIN TRANSACTION;
    EXEC dbo.spIgMovimientos_Revertir @IdCompania, @IdMovimiento, @Observacion;
    COMMIT TRANSACTION;
END
GO

-- ============================================================
-- 6. Consultas
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgMovimientos_List
    @IdCompania INT,
    @Desde      DATE,
    @Hasta      DATE,
    @IdCuenta   INT = 0,        -- 0 = todas
    @Tipo       VARCHAR(25) = '' -- '' = todos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT m.IdMovimiento, m.IdCuenta, c.DescCuenta, c.NumCuenta, NombreBanco = b.Nombre, c.Moneda,
           FechaMovimiento = CONVERT(VARCHAR(10), m.FechaMovimiento, 103),
           m.TipoMovimiento,
           DescTipo = CASE m.TipoMovimiento
                        WHEN 'DEPOSITO' THEN 'Deposito' WHEN 'RETIRO' THEN 'Retiro'
                        WHEN 'TRANSFERENCIA_ENVIADA' THEN 'Transf. enviada' WHEN 'TRANSFERENCIA_RECIBIDA' THEN 'Transf. recibida'
                        WHEN 'NOTA_CREDITO' THEN 'Nota credito' WHEN 'NOTA_DEBITO' THEN 'Nota debito' ELSE 'Cheque' END,
           MontoFirmado = CAST(m.Signo AS DECIMAL(18,2)) * m.Monto,
           m.NumeroReferencia, m.Concepto, m.Beneficiario, m.Estado,
           DescEstado = CASE m.Estado WHEN 'A' THEN 'Vigente' ELSE 'Anulado' END
      FROM dbo.IgMovimientosBancarios m
           INNER JOIN dbo.IgCuentas c ON c.IdCuenta = m.IdCuenta
           INNER JOIN dbo.IgBancos  b ON b.IdBanco = c.IdBanco
     WHERE m.IdCompania = @IdCompania
       AND CAST(m.FechaMovimiento AS DATE) BETWEEN @Desde AND @Hasta
       AND (@IdCuenta = 0 OR m.IdCuenta = @IdCuenta)
       AND (@Tipo = '' OR m.TipoMovimiento = @Tipo)
     ORDER BY m.FechaMovimiento DESC, m.IdMovimiento DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgMovimientos_Edit
    @IdCompania   INT,
    @IdMovimiento BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT m.IdMovimiento, m.IdCuenta,
           FechaMovimiento = CONVERT(VARCHAR(10), m.FechaMovimiento, 120),
           m.TipoMovimiento,
           DescTipo = CASE m.TipoMovimiento
                        WHEN 'DEPOSITO' THEN 'Deposito' WHEN 'RETIRO' THEN 'Retiro'
                        WHEN 'TRANSFERENCIA_ENVIADA' THEN 'Transf. enviada' WHEN 'TRANSFERENCIA_RECIBIDA' THEN 'Transf. recibida'
                        WHEN 'NOTA_CREDITO' THEN 'Nota credito' WHEN 'NOTA_DEBITO' THEN 'Nota debito' ELSE 'Cheque' END,
           m.Monto, m.NumeroReferencia, m.Concepto, m.Beneficiario, m.IdCuentaContraparte,
           m.Estado, DescEstado = CASE m.Estado WHEN 'A' THEN 'Vigente' ELSE 'Anulado' END,
           m.Observacion, m.OrigenTabla, m.IdOrigen
      FROM dbo.IgMovimientosBancarios m
     WHERE m.IdCompania = @IdCompania AND m.IdMovimiento = @IdMovimiento;
END
GO

-- ============================================================
-- 7. Depositos: confirmar genera el movimiento; anular un confirmado lo revierte
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgDepositos_Confirmar
    @IdCompania INT,
    @IdDeposito BIGINT,
    @IdUsuario  INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

    DECLARE @Estado CHAR(1), @IdCuenta INT, @Fecha DATE, @Monto DECIMAL(18,2), @Tipo VARCHAR(20),
            @Ref VARCHAR(50), @Concepto VARCHAR(250), @Benef VARCHAR(150);
    SELECT @Estado = Estado, @IdCuenta = IdCuenta, @Fecha = CAST(FechaDeposito AS DATE), @Monto = Monto,
           @Tipo = TipoDeposito, @Ref = NumeroReferencia, @Concepto = Concepto, @Benef = Beneficiario
      FROM dbo.IgDepositos WITH (UPDLOCK)
     WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;
    IF @Estado IS NULL THROW 50003, 'El deposito no existe.', 1;
    IF @Estado <> 'P'  THROW 50004, 'Solo se pueden confirmar depositos pendientes.', 1;

    DECLARE @IdMov BIGINT;
    DECLARE @Conc VARCHAR(250) = ISNULL(@Concepto, 'Deposito ' + LOWER(@Tipo));
    EXEC dbo.spIgMovimientos_Registrar @IdCompania, @IdCuenta, @Fecha, 'DEPOSITO', @Monto,
         @Ref, @Conc, @Benef, 'IgDepositos', @IdDeposito, @IdUsuario, @IdMov OUTPUT;

    UPDATE dbo.IgDepositos
       SET Estado = 'C', FechaConfirmacion = SYSDATETIME(), IdUsuario = ISNULL(@IdUsuario, IdUsuario), IdMovimiento = @IdMov
     WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;

    COMMIT TRANSACTION;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgDepositos_Anular
    @IdCompania  INT,
    @IdDeposito  BIGINT,
    @Observacion VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Observacion = NULLIF(LTRIM(RTRIM(@Observacion)), '');
    IF @Observacion IS NULL THROW 50001, 'Indique el motivo de la anulacion en Observacion.', 1;

    BEGIN TRANSACTION;

    DECLARE @Estado CHAR(1), @IdConciliacion BIGINT, @IdMov BIGINT;
    SELECT @Estado = Estado, @IdConciliacion = IdConciliacion, @IdMov = IdMovimiento
      FROM dbo.IgDepositos WITH (UPDLOCK) WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;
    IF @Estado IS NULL THROW 50003, 'El deposito no existe.', 1;
    IF @Estado = 'X'   THROW 50004, 'El deposito ya esta anulado.', 1;
    IF @IdConciliacion IS NOT NULL THROW 50004, 'El deposito esta conciliado y no se puede anular.', 1;

    -- Un deposito confirmado ya afecto el balance: se revierte su movimiento
    IF @IdMov IS NOT NULL
        EXEC dbo.spIgMovimientos_Revertir @IdCompania, @IdMov, @Observacion;

    UPDATE dbo.IgDepositos SET Estado = 'X', Observacion = @Observacion
     WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;

    COMMIT TRANSACTION;
END
GO

-- Las cuentas se inactivan solo sin depositos pendientes (Fase 1); ahora tambien con balance 0
CREATE OR ALTER PROCEDURE dbo.spIgCuentas_Est
    @IdCuenta INT,
    @Estado   NVARCHAR(1)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Estado NOT IN ('A', 'I') THROW 50001, 'Estado invalido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta)
        THROW 50003, 'La cuenta no existe.', 1;
    IF @Estado = 'I' AND EXISTS (SELECT 1 FROM dbo.IgDepositos WHERE IdCuenta = @IdCuenta AND Estado = 'P')
        THROW 50004, 'No se puede inactivar: la cuenta tiene depositos pendientes.', 1;
    IF @Estado = 'I' AND EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND Balance <> 0)
        THROW 50004, 'No se puede inactivar: la cuenta tiene balance distinto de cero.', 1;
    IF @Estado = 'A' AND NOT EXISTS (SELECT 1 FROM dbo.IgCuentas c INNER JOIN dbo.IgBancos b ON b.IdBanco = c.IdBanco
                                      WHERE c.IdCuenta = @IdCuenta AND b.Estado = 'A')
        THROW 50004, 'No se puede activar: el banco de la cuenta esta inactivo.', 1;

    UPDATE dbo.IgCuentas SET Estado = @Estado WHERE IdCuenta = @IdCuenta;
END
GO

-- La cuenta con movimientos tampoco cambia de moneda ni de banco (antes solo se miraban depositos)
CREATE OR ALTER PROCEDURE dbo.spIgCuentas_Mant
    @IdCuenta     INT,
    @IdCompania   INT,
    @NumCuenta    NVARCHAR(40),
    @DescCuenta   NVARCHAR(128),
    @IdBanco      INT,
    @Balance      DECIMAL(18,2),
    @Estado       NCHAR(1),
    @TipoCuenta   VARCHAR(20)   = 'CORRIENTE',
    @Moneda       CHAR(3)       = 'DOP',
    @SaldoInicial DECIMAL(18,2) = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @NumCuenta  = LTRIM(RTRIM(ISNULL(@NumCuenta, '')));
    SET @DescCuenta = LTRIM(RTRIM(ISNULL(@DescCuenta, '')));
    SET @TipoCuenta = UPPER(LTRIM(RTRIM(ISNULL(@TipoCuenta, ''))));
    SET @Moneda     = UPPER(LTRIM(RTRIM(ISNULL(@Moneda, ''))));

    IF @NumCuenta = ''  THROW 50001, 'El numero de cuenta es obligatorio.', 1;
    IF @DescCuenta = '' THROW 50001, 'La descripcion de la cuenta es obligatoria.', 1;
    IF @TipoCuenta NOT IN ('CORRIENTE', 'AHORROS') THROW 50001, 'Tipo de cuenta invalido.', 1;
    IF @Moneda NOT IN ('DOP', 'USD', 'EUR') THROW 50001, 'Moneda invalida.', 1;
    IF @IdCuenta = 0 AND @SaldoInicial < 0 THROW 50001, 'El saldo inicial no puede ser negativo.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.IgBancos WHERE IdBanco = @IdBanco)
        THROW 50003, 'El banco seleccionado no existe.', 1;
    IF @IdCuenta = 0 AND NOT EXISTS (SELECT 1 FROM dbo.IgBancos WHERE IdBanco = @IdBanco AND Estado = 'A')
        THROW 50004, 'El banco seleccionado esta inactivo.', 1;

    IF EXISTS (SELECT 1 FROM dbo.IgCuentas
                WHERE IdCompania = @IdCompania AND IdBanco = @IdBanco
                  AND NumCuenta = @NumCuenta AND IdCuenta <> @IdCuenta)
        THROW 50002, 'Ya existe esa cuenta en el banco seleccionado.', 1;

    IF @IdCuenta = 0
    BEGIN
        INSERT INTO dbo.IgCuentas (IdCompania, NumCuenta, DescCuenta, Balance, Estado, IdBanco,
                                   TipoCuenta, Moneda, SaldoInicial)
        VALUES (@IdCompania, @NumCuenta, @DescCuenta, @SaldoInicial, 'A', @IdBanco,
                @TipoCuenta, @Moneda, @SaldoInicial);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdCuenta;
    END
    ELSE
    BEGIN
        DECLARE @MonedaActual CHAR(3), @BancoActual INT;
        SELECT @MonedaActual = Moneda, @BancoActual = IdBanco
          FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;
        IF @MonedaActual IS NULL THROW 50003, 'La cuenta no existe.', 1;

        IF (@Moneda <> @MonedaActual OR @IdBanco <> @BancoActual)
           AND (EXISTS (SELECT 1 FROM dbo.IgDepositos WHERE IdCuenta = @IdCuenta AND Estado <> 'X')
                OR EXISTS (SELECT 1 FROM dbo.IgMovimientosBancarios WHERE IdCuenta = @IdCuenta AND Estado = 'A'))
            THROW 50004, 'No se puede cambiar la moneda ni el banco: la cuenta tiene depositos o movimientos.', 1;

        UPDATE dbo.IgCuentas
           SET NumCuenta = @NumCuenta, DescCuenta = @DescCuenta, IdBanco = @IdBanco,
               TipoCuenta = @TipoCuenta, Moneda = @Moneda
         WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;
        SELECT @IdCuenta AS IdCuenta;
    END
END
GO

-- Cuentas existentes: el balance parte del saldo inicial + movimientos (hoy 0 movimientos)
DECLARE @id INT;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT IdCuenta FROM dbo.IgCuentas;
OPEN c; FETCH NEXT FROM c INTO @id;
WHILE @@FETCH_STATUS = 0 BEGIN EXEC dbo.spIgCuentas_RecalcBalance @id; FETCH NEXT FROM c INTO @id; END
CLOSE c; DEALLOCATE c;
GO

PRINT 'Fase 2 IG (Movimientos bancarios y balance) completada.';
GO
