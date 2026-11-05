/*
  MODULO INGRESOS Y GASTOS (IG) - Fase 3: Caja, Contabilidad y Conciliacion bancaria

  CAJA
    IgCajas -> IgMovimientosCaja (ENTRADA / SALIDA). Balance = SaldoInicial + movimientos vigentes
    (se recalcula siempre, igual que las cuentas bancarias; no se permite balance negativo).
    Un deposito en EFECTIVO exige la caja de origen: al confirmarlo sale el efectivo de la caja.

  CONTABILIDAD
    IgCuentasContables (catalogo) ; IgComprobantes + IgComprobantesDetalle (partida doble).
    Si la cuenta bancaria (o la caja) tiene IdCuentaContable, cada deposito / movimiento / movimiento
    de caja genera su comprobante automatico (debito = credito). La contrapartida se elige al
    registrar (IdCuentaContableContra); en depositos en efectivo es la cuenta contable de la caja.
    Anular el movimiento anula su comprobante. Un comprobante no se edita.
    Sin IdCuentaContable en la cuenta/caja no se genera comprobante (contabilidad opcional).

  CONCILIACION BANCARIA
    IgConciliaciones: una por cuenta y corte; se marcan los movimientos que aparecen en el estado
    del banco. Cierra solo con diferencia 0:
      Diferencia = SaldoEstadoBancario - (SaldoInicial + movimientos conciliados)
    Movimientos y depositos marcados (borrador o cerrada) no se pueden anular.

  Ejecutar con sqlcmd -I. Reglas de negocio con THROW 50001+.
*/

-- ============================================================
-- 1. Catalogo contable
-- ============================================================
IF OBJECT_ID('dbo.IgCuentasContables', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.IgCuentasContables
    (
        IdCuentaContable INT IDENTITY(1,1) NOT NULL,
        IdCompania       INT          NOT NULL,
        Codigo           VARCHAR(30)  NOT NULL,
        Nombre           VARCHAR(150) NOT NULL,
        TipoCuenta       VARCHAR(10)  NOT NULL,
        AceptaMovimiento BIT          NOT NULL CONSTRAINT DF_IgCC_Acepta DEFAULT 1,
        Estado           CHAR(1)      NOT NULL CONSTRAINT DF_IgCC_Estado DEFAULT 'A',
        CONSTRAINT PK_IgCuentasContables PRIMARY KEY (IdCuentaContable),
        CONSTRAINT UQ_IgCC_Codigo UNIQUE (IdCompania, Codigo),
        CONSTRAINT CK_IgCC_Tipo   CHECK (TipoCuenta IN ('ACTIVO', 'PASIVO', 'CAPITAL', 'INGRESO', 'GASTO')),
        CONSTRAINT CK_IgCC_Estado CHECK (Estado IN ('A', 'I'))
    );
    PRINT 'OK: IgCuentasContables creada.';
END
GO

-- ============================================================
-- 2. Cajas y movimientos de caja
-- ============================================================
IF OBJECT_ID('dbo.IgCajas', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.IgCajas
    (
        IdCaja           INT IDENTITY(1,1) NOT NULL,
        IdCompania       INT           NOT NULL,
        Codigo           VARCHAR(20)   NOT NULL,
        Nombre           VARCHAR(150)  NOT NULL,
        Responsable      VARCHAR(150)  NULL,
        Moneda           CHAR(3)       NOT NULL CONSTRAINT DF_IgCajas_Moneda DEFAULT 'DOP',
        SaldoInicial     DECIMAL(18,2) NOT NULL CONSTRAINT DF_IgCajas_SaldoInicial DEFAULT 0,
        Balance          DECIMAL(18,2) NOT NULL CONSTRAINT DF_IgCajas_Balance DEFAULT 0,
        IdCuentaContable INT           NULL,
        Estado           CHAR(1)       NOT NULL CONSTRAINT DF_IgCajas_Estado DEFAULT 'A',
        CONSTRAINT PK_IgCajas PRIMARY KEY (IdCaja),
        CONSTRAINT UQ_IgCajas_Codigo UNIQUE (IdCompania, Codigo),
        CONSTRAINT FK_IgCajas_CuentaContable FOREIGN KEY (IdCuentaContable) REFERENCES dbo.IgCuentasContables (IdCuentaContable),
        CONSTRAINT CK_IgCajas_Moneda CHECK (Moneda IN ('DOP', 'USD', 'EUR')),
        CONSTRAINT CK_IgCajas_SaldoInicial CHECK (SaldoInicial >= 0),
        CONSTRAINT CK_IgCajas_Estado CHECK (Estado IN ('A', 'I'))
    );
    PRINT 'OK: IgCajas creada.';
END
GO

-- ============================================================
-- 3. Comprobantes contables
-- ============================================================
IF OBJECT_ID('dbo.IgComprobantes', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.IgComprobantes
    (
        IdComprobante BIGINT IDENTITY(1,1) NOT NULL,
        IdCompania    INT           NOT NULL,
        Numero        INT           NOT NULL,
        Fecha         DATE          NOT NULL,
        Concepto      VARCHAR(250)  NOT NULL,
        OrigenTabla   VARCHAR(30)   NULL,
        IdOrigen      BIGINT        NULL,
        TotalDebito   DECIMAL(18,2) NOT NULL,
        TotalCredito  DECIMAL(18,2) NOT NULL,
        Estado        CHAR(1)       NOT NULL CONSTRAINT DF_IgComp_Estado DEFAULT 'A',   -- A vigente, X anulado
        Observacion   VARCHAR(500)  NULL,
        IdUsuario     INT           NULL,
        FechaRegistro DATETIME2(0)  NOT NULL CONSTRAINT DF_IgComp_FechaRegistro DEFAULT SYSDATETIME(),
        CONSTRAINT PK_IgComprobantes PRIMARY KEY (IdComprobante),
        CONSTRAINT UQ_IgComp_Numero UNIQUE (IdCompania, Numero),
        CONSTRAINT CK_IgComp_Cuadre CHECK (TotalDebito = TotalCredito AND TotalDebito > 0),
        CONSTRAINT CK_IgComp_Estado CHECK (Estado IN ('A', 'X'))
    );

    CREATE TABLE dbo.IgComprobantesDetalle
    (
        IdDetalle        BIGINT IDENTITY(1,1) NOT NULL,
        IdComprobante    BIGINT        NOT NULL,
        Linea            INT           NOT NULL,
        IdCuentaContable INT           NOT NULL,
        Debito           DECIMAL(18,2) NOT NULL CONSTRAINT DF_IgCompDet_Debito DEFAULT 0,
        Credito          DECIMAL(18,2) NOT NULL CONSTRAINT DF_IgCompDet_Credito DEFAULT 0,
        Descripcion      VARCHAR(250)  NULL,
        CONSTRAINT PK_IgComprobantesDetalle PRIMARY KEY (IdDetalle),
        CONSTRAINT UQ_IgCompDet_Linea UNIQUE (IdComprobante, Linea),
        CONSTRAINT FK_IgCompDet_Comp FOREIGN KEY (IdComprobante) REFERENCES dbo.IgComprobantes (IdComprobante),
        CONSTRAINT FK_IgCompDet_CC   FOREIGN KEY (IdCuentaContable) REFERENCES dbo.IgCuentasContables (IdCuentaContable),
        -- cada linea es debito o credito, nunca ambos ni cero
        CONSTRAINT CK_IgCompDet_Importe CHECK (Debito >= 0 AND Credito >= 0 AND (Debito = 0 OR Credito = 0) AND (Debito + Credito) > 0)
    );
    PRINT 'OK: IgComprobantes / IgComprobantesDetalle creadas.';
END
GO

-- ============================================================
-- 4. Movimientos de caja
-- ============================================================
IF OBJECT_ID('dbo.IgMovimientosCaja', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.IgMovimientosCaja
    (
        IdMovimientoCaja      BIGINT IDENTITY(1,1) NOT NULL,
        IdCompania            INT           NOT NULL,
        IdCaja                INT           NOT NULL,
        FechaMovimiento       DATETIME2(0)  NOT NULL,
        TipoMovimiento        VARCHAR(10)   NOT NULL,   -- ENTRADA | SALIDA
        Signo AS (CASE WHEN TipoMovimiento = 'ENTRADA' THEN CAST(1 AS SMALLINT) ELSE CAST(-1 AS SMALLINT) END) PERSISTED,
        Monto                 DECIMAL(18,2) NOT NULL,
        Concepto              VARCHAR(250)  NULL,
        OrigenTabla           VARCHAR(30)   NULL,
        IdOrigen              BIGINT        NULL,
        IdCuentaContableContra INT          NULL,
        IdComprobanteContable BIGINT        NULL,
        Estado                CHAR(1)       NOT NULL CONSTRAINT DF_IgMovCaja_Estado DEFAULT 'A',
        Observacion           VARCHAR(500)  NULL,
        IdUsuario             INT           NULL,
        FechaRegistro         DATETIME2(0)  NOT NULL CONSTRAINT DF_IgMovCaja_FechaRegistro DEFAULT SYSDATETIME(),
        CONSTRAINT PK_IgMovimientosCaja PRIMARY KEY (IdMovimientoCaja),
        CONSTRAINT FK_IgMovCaja_Caja FOREIGN KEY (IdCaja) REFERENCES dbo.IgCajas (IdCaja),
        CONSTRAINT FK_IgMovCaja_Contra FOREIGN KEY (IdCuentaContableContra) REFERENCES dbo.IgCuentasContables (IdCuentaContable),
        CONSTRAINT FK_IgMovCaja_Comp FOREIGN KEY (IdComprobanteContable) REFERENCES dbo.IgComprobantes (IdComprobante),
        CONSTRAINT CK_IgMovCaja_Monto CHECK (Monto > 0),
        CONSTRAINT CK_IgMovCaja_Tipo  CHECK (TipoMovimiento IN ('ENTRADA', 'SALIDA')),
        CONSTRAINT CK_IgMovCaja_Estado CHECK (Estado IN ('A', 'X'))
    );
    CREATE INDEX IX_IgMovCaja_Caja_Fecha ON dbo.IgMovimientosCaja (IdCaja, FechaMovimiento) INCLUDE (Monto, Estado);
    CREATE INDEX IX_IgMovCaja_Origen ON dbo.IgMovimientosCaja (OrigenTabla, IdOrigen) WHERE OrigenTabla IS NOT NULL;
    PRINT 'OK: IgMovimientosCaja creada.';
END
GO

-- ============================================================
-- 5. Conciliaciones
-- ============================================================
IF OBJECT_ID('dbo.IgConciliaciones', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.IgConciliaciones
    (
        IdConciliacion      BIGINT IDENTITY(1,1) NOT NULL,
        IdCompania          INT           NOT NULL,
        IdCuenta            INT           NOT NULL,
        FechaCorte          DATE          NOT NULL,
        SaldoEstadoBancario DECIMAL(18,2) NOT NULL,
        SaldoLibros         DECIMAL(18,2) NULL,    -- se fija al cerrar
        Diferencia          DECIMAL(18,2) NULL,    -- se fija al cerrar
        Estado              CHAR(1)       NOT NULL CONSTRAINT DF_IgConc_Estado DEFAULT 'B',   -- B borrador, C cerrada, X anulada
        Observacion         VARCHAR(500)  NULL,
        IdUsuario           INT           NULL,
        FechaRegistro       DATETIME2(0)  NOT NULL CONSTRAINT DF_IgConc_FechaRegistro DEFAULT SYSDATETIME(),
        FechaCierre         DATETIME2(0)  NULL,
        CONSTRAINT PK_IgConciliaciones PRIMARY KEY (IdConciliacion),
        CONSTRAINT FK_IgConc_Cuenta FOREIGN KEY (IdCuenta) REFERENCES dbo.IgCuentas (IdCuenta),
        CONSTRAINT CK_IgConc_Estado CHECK (Estado IN ('B', 'C', 'X'))
    );
    -- Una sola conciliacion abierta por cuenta
    CREATE UNIQUE INDEX UX_IgConc_Abierta ON dbo.IgConciliaciones (IdCuenta) WHERE Estado = 'B';
    PRINT 'OK: IgConciliaciones creada.';
END
GO

-- ============================================================
-- 6. Columnas y FKs nuevos en tablas de fases anteriores
-- ============================================================
IF COL_LENGTH('dbo.IgCuentas', 'IdCuentaContable') IS NULL
    ALTER TABLE dbo.IgCuentas ADD IdCuentaContable INT NULL;
IF COL_LENGTH('dbo.IgDepositos', 'IdCuentaContableContra') IS NULL
    ALTER TABLE dbo.IgDepositos ADD IdCuentaContableContra INT NULL;
IF COL_LENGTH('dbo.IgMovimientosBancarios', 'IdCuentaContableContra') IS NULL
    ALTER TABLE dbo.IgMovimientosBancarios ADD IdCuentaContableContra INT NULL;
GO

IF OBJECT_ID('dbo.FK_IgCuentas_CuentaContable', 'F') IS NULL
    ALTER TABLE dbo.IgCuentas ADD CONSTRAINT FK_IgCuentas_CuentaContable FOREIGN KEY (IdCuentaContable) REFERENCES dbo.IgCuentasContables (IdCuentaContable);
IF OBJECT_ID('dbo.FK_IgDepositos_Caja', 'F') IS NULL
    ALTER TABLE dbo.IgDepositos ADD CONSTRAINT FK_IgDepositos_Caja FOREIGN KEY (IdCaja) REFERENCES dbo.IgCajas (IdCaja);
IF OBJECT_ID('dbo.FK_IgDepositos_Movimiento', 'F') IS NULL
    ALTER TABLE dbo.IgDepositos ADD CONSTRAINT FK_IgDepositos_Movimiento FOREIGN KEY (IdMovimiento) REFERENCES dbo.IgMovimientosBancarios (IdMovimiento);
IF OBJECT_ID('dbo.FK_IgDepositos_Comprobante', 'F') IS NULL
    ALTER TABLE dbo.IgDepositos ADD CONSTRAINT FK_IgDepositos_Comprobante FOREIGN KEY (IdComprobanteContable) REFERENCES dbo.IgComprobantes (IdComprobante);
IF OBJECT_ID('dbo.FK_IgDepositos_Conciliacion', 'F') IS NULL
    ALTER TABLE dbo.IgDepositos ADD CONSTRAINT FK_IgDepositos_Conciliacion FOREIGN KEY (IdConciliacion) REFERENCES dbo.IgConciliaciones (IdConciliacion);
IF OBJECT_ID('dbo.FK_IgDepositos_Contra', 'F') IS NULL
    ALTER TABLE dbo.IgDepositos ADD CONSTRAINT FK_IgDepositos_Contra FOREIGN KEY (IdCuentaContableContra) REFERENCES dbo.IgCuentasContables (IdCuentaContable);
IF OBJECT_ID('dbo.FK_IgMov_Caja', 'F') IS NULL
    ALTER TABLE dbo.IgMovimientosBancarios ADD CONSTRAINT FK_IgMov_Caja FOREIGN KEY (IdCaja) REFERENCES dbo.IgCajas (IdCaja);
IF OBJECT_ID('dbo.FK_IgMov_Comprobante', 'F') IS NULL
    ALTER TABLE dbo.IgMovimientosBancarios ADD CONSTRAINT FK_IgMov_Comprobante FOREIGN KEY (IdComprobanteContable) REFERENCES dbo.IgComprobantes (IdComprobante);
IF OBJECT_ID('dbo.FK_IgMov_Conciliacion', 'F') IS NULL
    ALTER TABLE dbo.IgMovimientosBancarios ADD CONSTRAINT FK_IgMov_Conciliacion FOREIGN KEY (IdConciliacion) REFERENCES dbo.IgConciliaciones (IdConciliacion);
IF OBJECT_ID('dbo.FK_IgMov_Contra', 'F') IS NULL
    ALTER TABLE dbo.IgMovimientosBancarios ADD CONSTRAINT FK_IgMov_Contra FOREIGN KEY (IdCuentaContableContra) REFERENCES dbo.IgCuentasContables (IdCuentaContable);
GO
PRINT 'OK: columnas y FKs de enlace.';
GO

-- ============================================================
-- 7. SP Catalogo contable
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgCuentasContables_List
    @IdCompania INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdCuentaContable, Codigo, Nombre, TipoCuenta, AceptaMovimiento, Estado,
           DescEstado = CASE Estado WHEN 'A' THEN 'Activo' ELSE 'Inactivo' END
      FROM dbo.IgCuentasContables WHERE IdCompania = @IdCompania ORDER BY Codigo;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCuentasContables_Edit
    @IdCompania INT, @IdCuentaContable INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdCuentaContable, Codigo, Nombre, TipoCuenta, AceptaMovimiento, Estado,
           DescEstado = CASE Estado WHEN 'A' THEN 'Activo' ELSE 'Inactivo' END
      FROM dbo.IgCuentasContables WHERE IdCompania = @IdCompania AND IdCuentaContable = @IdCuentaContable;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCuentasContables_Mant
    @IdCuentaContable INT,   -- 0 = nueva
    @IdCompania       INT,
    @Codigo           VARCHAR(30),
    @Nombre           VARCHAR(150),
    @TipoCuenta       VARCHAR(10),
    @AceptaMovimiento BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Codigo = UPPER(LTRIM(RTRIM(ISNULL(@Codigo, ''))));
    SET @Nombre = LTRIM(RTRIM(ISNULL(@Nombre, '')));
    SET @TipoCuenta = UPPER(LTRIM(RTRIM(ISNULL(@TipoCuenta, ''))));

    IF @Codigo = '' THROW 50001, 'El codigo de la cuenta contable es obligatorio.', 1;
    IF @Nombre = '' THROW 50001, 'El nombre de la cuenta contable es obligatorio.', 1;
    IF @TipoCuenta NOT IN ('ACTIVO', 'PASIVO', 'CAPITAL', 'INGRESO', 'GASTO') THROW 50001, 'Tipo de cuenta contable invalido.', 1;
    IF EXISTS (SELECT 1 FROM dbo.IgCuentasContables WHERE IdCompania = @IdCompania AND Codigo = @Codigo AND IdCuentaContable <> @IdCuentaContable)
        THROW 50002, 'Ya existe una cuenta contable con ese codigo.', 1;

    IF @IdCuentaContable = 0
    BEGIN
        INSERT INTO dbo.IgCuentasContables (IdCompania, Codigo, Nombre, TipoCuenta, AceptaMovimiento)
        VALUES (@IdCompania, @Codigo, @Nombre, @TipoCuenta, @AceptaMovimiento);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdCuentaContable;
    END
    ELSE
    BEGIN
        DECLARE @TipoActual VARCHAR(10);
        SELECT @TipoActual = TipoCuenta FROM dbo.IgCuentasContables WHERE IdCuentaContable = @IdCuentaContable AND IdCompania = @IdCompania;
        IF @TipoActual IS NULL THROW 50003, 'La cuenta contable no existe.', 1;
        -- Con comprobantes registrados no se cambia el tipo (cambiaria la naturaleza de saldos historicos)
        IF @TipoActual <> @TipoCuenta AND EXISTS (SELECT 1 FROM dbo.IgComprobantesDetalle WHERE IdCuentaContable = @IdCuentaContable)
            THROW 50004, 'No se puede cambiar el tipo: la cuenta tiene comprobantes.', 1;
        UPDATE dbo.IgCuentasContables
           SET Codigo = @Codigo, Nombre = @Nombre, TipoCuenta = @TipoCuenta, AceptaMovimiento = @AceptaMovimiento
         WHERE IdCuentaContable = @IdCuentaContable AND IdCompania = @IdCompania;
        SELECT @IdCuentaContable AS IdCuentaContable;
    END
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCuentasContables_Est
    @IdCompania INT, @IdCuentaContable INT, @Estado CHAR(1)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @Estado NOT IN ('A', 'I') THROW 50001, 'Estado invalido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgCuentasContables WHERE IdCuentaContable = @IdCuentaContable AND IdCompania = @IdCompania)
        THROW 50003, 'La cuenta contable no existe.', 1;
    IF @Estado = 'I' AND (EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuentaContable = @IdCuentaContable AND RTRIM(Estado) = 'A')
                          OR EXISTS (SELECT 1 FROM dbo.IgCajas WHERE IdCuentaContable = @IdCuentaContable AND Estado = 'A'))
        THROW 50004, 'No se puede inactivar: esta enlazada a una cuenta bancaria o caja activa.', 1;
    UPDATE dbo.IgCuentasContables SET Estado = @Estado WHERE IdCuentaContable = @IdCuentaContable AND IdCompania = @IdCompania;
END
GO

-- ============================================================
-- 8. Comprobantes: crear (interno), anular (interno), consultas
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgComprobantes_CrearSimple
    @IdCompania     INT,
    @Fecha          DATE,
    @Concepto       VARCHAR(250),
    @IdCuentaDebe   INT,
    @IdCuentaHaber  INT,
    @Monto          DECIMAL(18,2),
    @OrigenTabla    VARCHAR(30) = NULL,
    @IdOrigen       BIGINT      = NULL,
    @IdUsuario      INT         = NULL,
    @IdComprobante  BIGINT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @@TRANCOUNT = 0 THROW 50000, 'spIgComprobantes_CrearSimple debe ejecutarse dentro de una transaccion.', 1;
    IF @Monto IS NULL OR @Monto <= 0 THROW 50001, 'El monto del comprobante debe ser mayor que cero.', 1;
    IF @IdCuentaDebe = @IdCuentaHaber THROW 50001, 'El comprobante no puede debitar y acreditar la misma cuenta contable.', 1;

    -- Las dos cuentas deben existir, ser de la compania, estar activas y aceptar movimiento
    IF (SELECT COUNT(*) FROM dbo.IgCuentasContables
         WHERE IdCuentaContable IN (@IdCuentaDebe, @IdCuentaHaber) AND IdCompania = @IdCompania
           AND Estado = 'A' AND AceptaMovimiento = 1) <> 2
        THROW 50004, 'Las cuentas contables del comprobante deben existir, estar activas y aceptar movimientos.', 1;

    DECLARE @Numero INT;
    SELECT @Numero = ISNULL(MAX(Numero), 0) + 1 FROM dbo.IgComprobantes WITH (UPDLOCK, HOLDLOCK) WHERE IdCompania = @IdCompania;

    INSERT INTO dbo.IgComprobantes (IdCompania, Numero, Fecha, Concepto, OrigenTabla, IdOrigen, TotalDebito, TotalCredito, IdUsuario)
    VALUES (@IdCompania, @Numero, @Fecha, ISNULL(@Concepto, 'Comprobante automatico'), @OrigenTabla, @IdOrigen, @Monto, @Monto, @IdUsuario);
    SET @IdComprobante = SCOPE_IDENTITY();

    INSERT INTO dbo.IgComprobantesDetalle (IdComprobante, Linea, IdCuentaContable, Debito, Credito, Descripcion)
    VALUES (@IdComprobante, 1, @IdCuentaDebe, @Monto, 0, @Concepto),
           (@IdComprobante, 2, @IdCuentaHaber, 0, @Monto, @Concepto);
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgComprobantes_Anular
    @IdComprobante BIGINT,
    @Observacion   VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.IgComprobantes SET Estado = 'X', Observacion = ISNULL(@Observacion, Observacion)
     WHERE IdComprobante = @IdComprobante AND Estado = 'A';
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgComprobantes_List
    @IdCompania INT, @Desde DATE, @Hasta DATE, @Estado CHAR(1) = ''
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdComprobante, Numero, Fecha = CONVERT(VARCHAR(10), Fecha, 103), Concepto, OrigenTabla, IdOrigen,
           TotalDebito, TotalCredito, Estado, DescEstado = CASE Estado WHEN 'A' THEN 'Vigente' ELSE 'Anulado' END
      FROM dbo.IgComprobantes
     WHERE IdCompania = @IdCompania AND Fecha BETWEEN @Desde AND @Hasta AND (@Estado = '' OR Estado = @Estado)
     ORDER BY Fecha DESC, Numero DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgComprobantes_Edit
    @IdCompania INT, @IdComprobante BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdComprobante, Numero, Fecha = CONVERT(VARCHAR(10), Fecha, 103), Concepto, OrigenTabla, IdOrigen,
           TotalDebito, TotalCredito, Estado, DescEstado = CASE Estado WHEN 'A' THEN 'Vigente' ELSE 'Anulado' END, Observacion
      FROM dbo.IgComprobantes WHERE IdCompania = @IdCompania AND IdComprobante = @IdComprobante;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgComprobantes_Detalle
    @IdCompania INT, @IdComprobante BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.Linea, cc.Codigo, cc.Nombre, d.Debito, d.Credito, d.Descripcion
      FROM dbo.IgComprobantesDetalle d
           INNER JOIN dbo.IgComprobantes c ON c.IdComprobante = d.IdComprobante
           INNER JOIN dbo.IgCuentasContables cc ON cc.IdCuentaContable = d.IdCuentaContable
     WHERE c.IdCompania = @IdCompania AND d.IdComprobante = @IdComprobante
     ORDER BY d.Linea;
END
GO

-- ============================================================
-- 9. Cajas: balance, SP de catalogo
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgCajas_RecalcBalance
    @IdCaja INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE c
       SET Balance = c.SaldoInicial + ISNULL(m.Neto, 0)
      FROM dbo.IgCajas c
           OUTER APPLY (SELECT SUM(CAST(Signo AS DECIMAL(18,2)) * Monto) AS Neto
                          FROM dbo.IgMovimientosCaja WHERE IdCaja = c.IdCaja AND Estado = 'A') m
     WHERE c.IdCaja = @IdCaja;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCajas_List
    @IdCompania INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.IdCaja, c.Codigo, c.Nombre, c.Responsable, c.Moneda, c.SaldoInicial, c.Balance, c.Estado,
           DescEstado = CASE c.Estado WHEN 'A' THEN 'Activo' ELSE 'Inactivo' END,
           CuentaContable = cc.Codigo + ' - ' + cc.Nombre
      FROM dbo.IgCajas c LEFT JOIN dbo.IgCuentasContables cc ON cc.IdCuentaContable = c.IdCuentaContable
     WHERE c.IdCompania = @IdCompania ORDER BY c.Nombre;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCajas_Edit
    @IdCompania INT, @IdCaja INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdCaja, Codigo, Nombre, Responsable, Moneda, SaldoInicial, Balance, IdCuentaContable, Estado,
           DescEstado = CASE Estado WHEN 'A' THEN 'Activo' ELSE 'Inactivo' END
      FROM dbo.IgCajas WHERE IdCompania = @IdCompania AND IdCaja = @IdCaja;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCajas_Mant
    @IdCaja           INT,   -- 0 = nueva
    @IdCompania       INT,
    @Codigo           VARCHAR(20),
    @Nombre           VARCHAR(150),
    @Responsable      VARCHAR(150) = NULL,
    @Moneda           CHAR(3)       = 'DOP',
    @SaldoInicial     DECIMAL(18,2) = 0,
    @IdCuentaContable INT           = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Codigo = UPPER(LTRIM(RTRIM(ISNULL(@Codigo, ''))));
    SET @Nombre = LTRIM(RTRIM(ISNULL(@Nombre, '')));
    SET @Responsable = NULLIF(LTRIM(RTRIM(@Responsable)), '');
    SET @Moneda = UPPER(LTRIM(RTRIM(ISNULL(@Moneda, ''))));
    SET @IdCuentaContable = NULLIF(@IdCuentaContable, 0);

    IF @Codigo = '' THROW 50001, 'El codigo de la caja es obligatorio.', 1;
    IF @Nombre = '' THROW 50001, 'El nombre de la caja es obligatorio.', 1;
    IF @Moneda NOT IN ('DOP', 'USD', 'EUR') THROW 50001, 'Moneda invalida.', 1;
    IF @IdCaja = 0 AND @SaldoInicial < 0 THROW 50001, 'El saldo inicial no puede ser negativo.', 1;
    IF EXISTS (SELECT 1 FROM dbo.IgCajas WHERE IdCompania = @IdCompania AND Codigo = @Codigo AND IdCaja <> @IdCaja)
        THROW 50002, 'Ya existe una caja con ese codigo.', 1;
    IF @IdCuentaContable IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM dbo.IgCuentasContables WHERE IdCuentaContable = @IdCuentaContable AND IdCompania = @IdCompania
               AND Estado = 'A' AND AceptaMovimiento = 1 AND TipoCuenta = 'ACTIVO')
        THROW 50004, 'La cuenta contable de la caja debe ser de tipo ACTIVO, estar activa y aceptar movimientos.', 1;

    IF @IdCaja = 0
    BEGIN
        INSERT INTO dbo.IgCajas (IdCompania, Codigo, Nombre, Responsable, Moneda, SaldoInicial, Balance, IdCuentaContable)
        VALUES (@IdCompania, @Codigo, @Nombre, @Responsable, @Moneda, @SaldoInicial, @SaldoInicial, @IdCuentaContable);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdCaja;
    END
    ELSE
    BEGIN
        DECLARE @MonedaActual CHAR(3);
        SELECT @MonedaActual = Moneda FROM dbo.IgCajas WHERE IdCaja = @IdCaja AND IdCompania = @IdCompania;
        IF @MonedaActual IS NULL THROW 50003, 'La caja no existe.', 1;
        IF @Moneda <> @MonedaActual AND EXISTS (SELECT 1 FROM dbo.IgMovimientosCaja WHERE IdCaja = @IdCaja AND Estado = 'A')
            THROW 50004, 'No se puede cambiar la moneda: la caja tiene movimientos.', 1;
        UPDATE dbo.IgCajas
           SET Codigo = @Codigo, Nombre = @Nombre, Responsable = @Responsable, Moneda = @Moneda, IdCuentaContable = @IdCuentaContable
         WHERE IdCaja = @IdCaja AND IdCompania = @IdCompania;
        SELECT @IdCaja AS IdCaja;
    END
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCajas_Est
    @IdCompania INT, @IdCaja INT, @Estado CHAR(1)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @Estado NOT IN ('A', 'I') THROW 50001, 'Estado invalido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgCajas WHERE IdCaja = @IdCaja AND IdCompania = @IdCompania) THROW 50003, 'La caja no existe.', 1;
    IF @Estado = 'I' AND EXISTS (SELECT 1 FROM dbo.IgCajas WHERE IdCaja = @IdCaja AND Balance <> 0)
        THROW 50004, 'No se puede inactivar: la caja tiene balance distinto de cero.', 1;
    IF @Estado = 'I' AND EXISTS (SELECT 1 FROM dbo.IgDepositos WHERE IdCaja = @IdCaja AND Estado = 'P')
        THROW 50004, 'No se puede inactivar: la caja tiene depositos pendientes.', 1;
    UPDATE dbo.IgCajas SET Estado = @Estado WHERE IdCaja = @IdCaja AND IdCompania = @IdCompania;
END
GO

-- ============================================================
-- 10. Movimientos de caja
-- ============================================================
-- Registrar (interno; exige transaccion). Genera comprobante si la caja tiene cuenta contable
-- y @GenerarComprobante = 1 (los depositos en efectivo usan el comprobante del deposito).
CREATE OR ALTER PROCEDURE dbo.spIgMovimientosCaja_Registrar
    @IdCompania             INT,
    @IdCaja                 INT,
    @Fecha                  DATE,
    @Tipo                   VARCHAR(10),
    @Monto                  DECIMAL(18,2),
    @Concepto               VARCHAR(250) = NULL,
    @OrigenTabla            VARCHAR(30)  = NULL,
    @IdOrigen               BIGINT       = NULL,
    @IdCuentaContableContra INT          = NULL,
    @GenerarComprobante     BIT          = 1,
    @IdComprobante          BIGINT       = NULL,   -- comprobante ya creado por el llamador
    @IdUsuario              INT          = NULL,
    @IdMovimientoCaja       BIGINT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @@TRANCOUNT = 0 THROW 50000, 'spIgMovimientosCaja_Registrar debe ejecutarse dentro de una transaccion.', 1;
    IF @Fecha IS NULL THROW 50001, 'La fecha del movimiento es obligatoria.', 1;
    IF @Fecha > CAST(GETDATE() AS DATE) THROW 50001, 'La fecha del movimiento no puede ser futura.', 1;
    IF @Monto IS NULL OR @Monto <= 0 THROW 50001, 'El monto debe ser mayor que cero.', 1;
    IF @Tipo NOT IN ('ENTRADA', 'SALIDA') THROW 50001, 'Tipo de movimiento de caja invalido.', 1;

    DECLARE @SaldoInicial DECIMAL(18,2), @Estado CHAR(1), @CCaja INT;
    SELECT @SaldoInicial = SaldoInicial, @Estado = Estado, @CCaja = IdCuentaContable
      FROM dbo.IgCajas WITH (UPDLOCK, HOLDLOCK) WHERE IdCaja = @IdCaja AND IdCompania = @IdCompania;
    IF @SaldoInicial IS NULL THROW 50003, 'La caja no existe.', 1;
    IF @Estado <> 'A' THROW 50004, 'La caja esta inactiva.', 1;

    IF @Tipo = 'SALIDA'
    BEGIN
        DECLARE @Balance DECIMAL(18,2) = @SaldoInicial + ISNULL((SELECT SUM(CAST(Signo AS DECIMAL(18,2)) * Monto)
                              FROM dbo.IgMovimientosCaja WHERE IdCaja = @IdCaja AND Estado = 'A'), 0);
        IF @Balance - @Monto < 0
        BEGIN
            DECLARE @Msg NVARCHAR(200) = N'Efectivo insuficiente en la caja. Balance disponible: ' + CONVERT(NVARCHAR(30), @Balance, 1);
            THROW 50005, @Msg, 1;
        END
    END

    IF @IdComprobante IS NULL AND @GenerarComprobante = 1 AND @CCaja IS NOT NULL
    BEGIN
        IF @IdCuentaContableContra IS NULL THROW 50006, 'Indique la cuenta contable de contrapartida.', 1;
        -- ENTRADA: debe caja / haber contrapartida ; SALIDA: debe contrapartida / haber caja
        DECLARE @Debe INT = CASE WHEN @Tipo = 'ENTRADA' THEN @CCaja ELSE @IdCuentaContableContra END;
        DECLARE @Haber INT = CASE WHEN @Tipo = 'ENTRADA' THEN @IdCuentaContableContra ELSE @CCaja END;
        EXEC dbo.spIgComprobantes_CrearSimple @IdCompania, @Fecha, @Concepto, @Debe, @Haber, @Monto,
             'IgMovimientosCaja', NULL, @IdUsuario, @IdComprobante OUTPUT;
    END

    INSERT INTO dbo.IgMovimientosCaja (IdCompania, IdCaja, FechaMovimiento, TipoMovimiento, Monto, Concepto,
                                       OrigenTabla, IdOrigen, IdCuentaContableContra, IdComprobanteContable, IdUsuario)
    VALUES (@IdCompania, @IdCaja, @Fecha, @Tipo, @Monto, @Concepto,
            @OrigenTabla, @IdOrigen, @IdCuentaContableContra, @IdComprobante, @IdUsuario);
    SET @IdMovimientoCaja = SCOPE_IDENTITY();

    -- El comprobante propio de un movimiento manual apunta a su movimiento de caja
    IF @GenerarComprobante = 1 AND @IdComprobante IS NOT NULL AND @OrigenTabla IS NULL
        UPDATE dbo.IgComprobantes SET IdOrigen = @IdMovimientoCaja WHERE IdComprobante = @IdComprobante AND IdOrigen IS NULL;

    EXEC dbo.spIgCajas_RecalcBalance @IdCaja;
END
GO

-- Revertir (interno): anula el/los movimiento(s) de caja de un origen o uno puntual, y su comprobante
CREATE OR ALTER PROCEDURE dbo.spIgMovimientosCaja_Revertir
    @IdCompania       INT,
    @IdMovimientoCaja BIGINT,
    @Observacion      VARCHAR(500),
    @AnularComprobante BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @@TRANCOUNT = 0 THROW 50000, 'spIgMovimientosCaja_Revertir debe ejecutarse dentro de una transaccion.', 1;

    DECLARE @IdCaja INT, @Estado CHAR(1), @IdComp BIGINT;
    SELECT @IdCaja = IdCaja, @Estado = Estado, @IdComp = IdComprobanteContable
      FROM dbo.IgMovimientosCaja WHERE IdMovimientoCaja = @IdMovimientoCaja AND IdCompania = @IdCompania;
    IF @IdCaja IS NULL THROW 50003, 'El movimiento de caja no existe.', 1;
    IF @Estado = 'X' RETURN;

    IF EXISTS (SELECT 1 FROM dbo.IgCajas WITH (UPDLOCK, HOLDLOCK) WHERE IdCaja = @IdCaja) PRINT '';

    UPDATE dbo.IgMovimientosCaja SET Estado = 'X', Observacion = ISNULL(@Observacion, Observacion)
     WHERE IdMovimientoCaja = @IdMovimientoCaja;
    EXEC dbo.spIgCajas_RecalcBalance @IdCaja;
    IF EXISTS (SELECT 1 FROM dbo.IgCajas WHERE IdCaja = @IdCaja AND Balance < 0)
        THROW 50005, 'No se puede anular: la caja quedaria con balance negativo.', 1;

    IF @AnularComprobante = 1 AND @IdComp IS NOT NULL
        EXEC dbo.spIgComprobantes_Anular @IdComp, @Observacion;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgMovimientosCaja_Mant
    @IdCompania             INT,
    @IdCaja                 INT,
    @FechaMovimiento        DATE,
    @TipoMovimiento         VARCHAR(10),    -- ENTRADA | SALIDA
    @Monto                  DECIMAL(18,2),
    @Concepto               VARCHAR(250),
    @IdCuentaContableContra INT = NULL,
    @IdUsuario              INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @TipoMovimiento = UPPER(LTRIM(RTRIM(ISNULL(@TipoMovimiento, ''))));
    SET @Concepto = NULLIF(LTRIM(RTRIM(@Concepto)), '');
    SET @IdCuentaContableContra = NULLIF(@IdCuentaContableContra, 0);
    IF @Concepto IS NULL THROW 50001, 'El concepto es obligatorio.', 1;

    DECLARE @Id BIGINT;
    BEGIN TRANSACTION;
    EXEC dbo.spIgMovimientosCaja_Registrar @IdCompania, @IdCaja, @FechaMovimiento, @TipoMovimiento, @Monto, @Concepto,
         NULL, NULL, @IdCuentaContableContra, 1, NULL, @IdUsuario, @Id OUTPUT;
    COMMIT TRANSACTION;
    SELECT @Id AS IdMovimientoCaja;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgMovimientosCaja_Anular
    @IdCompania INT, @IdMovimientoCaja BIGINT, @Observacion VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @Observacion = NULLIF(LTRIM(RTRIM(@Observacion)), '');
    IF @Observacion IS NULL THROW 50001, 'Indique el motivo de la anulacion.', 1;

    DECLARE @Estado CHAR(1), @Origen VARCHAR(30);
    SELECT @Estado = Estado, @Origen = OrigenTabla FROM dbo.IgMovimientosCaja
     WHERE IdMovimientoCaja = @IdMovimientoCaja AND IdCompania = @IdCompania;
    IF @Estado IS NULL THROW 50003, 'El movimiento de caja no existe.', 1;
    IF @Estado = 'X' THROW 50004, 'El movimiento ya esta anulado.', 1;
    IF @Origen IS NOT NULL THROW 50004, 'Este movimiento nace de un deposito: anule el deposito para revertirlo.', 1;

    BEGIN TRANSACTION;
    EXEC dbo.spIgMovimientosCaja_Revertir @IdCompania, @IdMovimientoCaja, @Observacion, 1;
    COMMIT TRANSACTION;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgMovimientosCaja_List
    @IdCompania INT, @Desde DATE, @Hasta DATE, @IdCaja INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT m.IdMovimientoCaja, m.IdCaja, c.Nombre AS NombreCaja, c.Moneda,
           FechaMovimiento = CONVERT(VARCHAR(10), m.FechaMovimiento, 103),
           m.TipoMovimiento, MontoFirmado = CAST(m.Signo AS DECIMAL(18,2)) * m.Monto, m.Concepto,
           m.OrigenTabla, m.IdOrigen, m.IdComprobanteContable, m.Estado,
           DescEstado = CASE m.Estado WHEN 'A' THEN 'Vigente' ELSE 'Anulado' END
      FROM dbo.IgMovimientosCaja m INNER JOIN dbo.IgCajas c ON c.IdCaja = m.IdCaja
     WHERE m.IdCompania = @IdCompania AND CAST(m.FechaMovimiento AS DATE) BETWEEN @Desde AND @Hasta
       AND (@IdCaja = 0 OR m.IdCaja = @IdCaja)
     ORDER BY m.FechaMovimiento DESC, m.IdMovimientoCaja DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgMovimientosCaja_Edit
    @IdCompania INT, @IdMovimientoCaja BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT m.IdMovimientoCaja, m.IdCaja, FechaMovimiento = CONVERT(VARCHAR(10), m.FechaMovimiento, 120),
           m.TipoMovimiento, m.Monto, m.Concepto, m.IdCuentaContableContra, m.OrigenTabla, m.IdOrigen,
           m.IdComprobanteContable, m.Estado, DescEstado = CASE m.Estado WHEN 'A' THEN 'Vigente' ELSE 'Anulado' END,
           m.Observacion
      FROM dbo.IgMovimientosCaja m WHERE m.IdCompania = @IdCompania AND m.IdMovimientoCaja = @IdMovimientoCaja;
END
GO

-- ============================================================
-- 11. Movimientos bancarios: ahora generan comprobante y se revierten con el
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
    @IdMovimiento      BIGINT OUTPUT,
    @IdCuentaContableContra INT     = NULL,
    @GenerarComprobante BIT         = 1,
    @IdComprobante     BIGINT       = NULL OUTPUT   -- entra: comprobante ya creado; sale: el generado
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @@TRANCOUNT = 0 THROW 50000, 'spIgMovimientos_Registrar debe ejecutarse dentro de una transaccion.', 1;
    IF @Fecha IS NULL THROW 50001, 'La fecha del movimiento es obligatoria.', 1;
    IF @Fecha > CAST(GETDATE() AS DATE) THROW 50001, 'La fecha del movimiento no puede ser futura.', 1;
    IF @Monto IS NULL OR @Monto <= 0 THROW 50001, 'El monto debe ser mayor que cero.', 1;

    DECLARE @Signo SMALLINT = CASE WHEN @Tipo IN ('DEPOSITO', 'TRANSFERENCIA_RECIBIDA', 'NOTA_CREDITO') THEN 1 ELSE -1 END;
    DECLARE @SaldoInicial DECIMAL(18,2), @Estado NVARCHAR(2), @CBanco INT;

    SELECT @SaldoInicial = SaldoInicial, @Estado = RTRIM(Estado), @CBanco = IdCuentaContable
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

    -- Comprobante automatico (solo si la cuenta bancaria esta enlazada a una cuenta contable)
    IF @IdComprobante IS NULL AND @GenerarComprobante = 1 AND @CBanco IS NOT NULL
    BEGIN
        IF @IdCuentaContableContra IS NULL THROW 50006, 'Indique la cuenta contable de contrapartida.', 1;
        -- Credito al banco: debe banco / haber contrapartida ; debito al banco: debe contrapartida / haber banco
        DECLARE @Debe INT = CASE WHEN @Signo = 1 THEN @CBanco ELSE @IdCuentaContableContra END;
        DECLARE @Haber INT = CASE WHEN @Signo = 1 THEN @IdCuentaContableContra ELSE @CBanco END;
        EXEC dbo.spIgComprobantes_CrearSimple @IdCompania, @Fecha, @Concepto, @Debe, @Haber, @Monto,
             'IgMovimientosBancarios', NULL, @IdUsuario, @IdComprobante OUTPUT;
    END

    INSERT INTO dbo.IgMovimientosBancarios (IdCompania, IdCuenta, FechaMovimiento, TipoMovimiento, Monto,
                                            NumeroReferencia, Concepto, Beneficiario, OrigenTabla, IdOrigen, IdUsuario,
                                            IdCuentaContableContra, IdComprobanteContable)
    VALUES (@IdCompania, @IdCuenta, @Fecha, @Tipo, @Monto,
            @NumeroReferencia, @Concepto, @Beneficiario, @OrigenTabla, @IdOrigen, @IdUsuario,
            @IdCuentaContableContra, @IdComprobante);
    SET @IdMovimiento = SCOPE_IDENTITY();

    IF @IdComprobante IS NOT NULL AND @OrigenTabla IS NULL
        UPDATE dbo.IgComprobantes SET IdOrigen = @IdMovimiento WHERE IdComprobante = @IdComprobante AND IdOrigen IS NULL;

    EXEC dbo.spIgCuentas_RecalcBalance @IdCuenta;
END
GO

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

    DECLARE @Cuentas TABLE (IdCuenta INT PRIMARY KEY);
    INSERT INTO @Cuentas
    SELECT DISTINCT m.IdCuenta FROM dbo.IgMovimientosBancarios m INNER JOIN @Patas p ON p.IdMovimiento = m.IdMovimiento
     WHERE m.Estado = 'A';
    IF EXISTS (SELECT 1 FROM dbo.IgCuentas c WITH (UPDLOCK, HOLDLOCK) INNER JOIN @Cuentas x ON x.IdCuenta = c.IdCuenta)
        PRINT '';

    -- Comprobantes de las patas (una transferencia comparte uno solo)
    DECLARE @Comps TABLE (IdComprobante BIGINT PRIMARY KEY);
    INSERT INTO @Comps
    SELECT DISTINCT m.IdComprobanteContable FROM dbo.IgMovimientosBancarios m INNER JOIN @Patas p ON p.IdMovimiento = m.IdMovimiento
     WHERE m.Estado = 'A' AND m.IdComprobanteContable IS NOT NULL;

    UPDATE m SET Estado = 'X', Observacion = ISNULL(@Observacion, m.Observacion)
      FROM dbo.IgMovimientosBancarios m INNER JOIN @Patas p ON p.IdMovimiento = m.IdMovimiento
     WHERE m.Estado = 'A';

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

    -- Se anulan los comprobantes de las patas (en un deposito, el mismo comprobante cubre banco y caja)
    DECLARE @IdComp BIGINT;
    DECLARE cur2 CURSOR LOCAL FAST_FORWARD FOR SELECT IdComprobante FROM @Comps;
    OPEN cur2; FETCH NEXT FROM cur2 INTO @IdComp;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC dbo.spIgComprobantes_Anular @IdComp, @Observacion;
        FETCH NEXT FROM cur2 INTO @IdComp;
    END
    CLOSE cur2; DEALLOCATE cur2;
END
GO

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
    @IdUsuario         INT          = NULL,
    @IdCuentaContableContra INT     = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @TipoMovimiento   = UPPER(LTRIM(RTRIM(ISNULL(@TipoMovimiento, ''))));
    SET @NumeroReferencia = NULLIF(LTRIM(RTRIM(@NumeroReferencia)), '');
    SET @Concepto         = NULLIF(LTRIM(RTRIM(@Concepto)), '');
    SET @Beneficiario     = NULLIF(LTRIM(RTRIM(@Beneficiario)), '');
    SET @IdCuentaContableContra = NULLIF(@IdCuentaContableContra, 0);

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

    DECLARE @Id BIGINT, @IdRecibida BIGINT, @IdComp BIGINT = NULL;

    BEGIN TRANSACTION;

    IF @TipoMovimiento = 'TRANSFERENCIA'
    BEGIN
        IF @IdCuentaDestino IS NULL OR @IdCuentaDestino = 0 THROW 50001, 'Seleccione la cuenta destino.', 1;
        IF @IdCuentaDestino = @IdCuenta THROW 50001, 'La cuenta destino debe ser distinta de la cuenta origen.', 1;

        DECLARE @MonedaOrigen CHAR(3), @MonedaDestino CHAR(3), @COrigen INT, @CDestino INT;
        SELECT @MonedaOrigen = Moneda, @COrigen = IdCuentaContable FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;
        SELECT @MonedaDestino = Moneda, @CDestino = IdCuentaContable FROM dbo.IgCuentas WHERE IdCuenta = @IdCuentaDestino AND IdCompania = @IdCompania;
        IF @MonedaDestino IS NULL THROW 50003, 'La cuenta destino no existe.', 1;
        IF @MonedaOrigen <> @MonedaDestino THROW 50001, 'Las cuentas deben tener la misma moneda.', 1;

        -- Un solo comprobante para la transferencia si ambas cuentas estan enlazadas a contabilidad
        IF @COrigen IS NOT NULL AND @CDestino IS NOT NULL AND @COrigen <> @CDestino
            EXEC dbo.spIgComprobantes_CrearSimple @IdCompania, @FechaMovimiento, @Concepto, @CDestino, @COrigen, @Monto,
                 'IgMovimientosBancarios', NULL, @IdUsuario, @IdComp OUTPUT;

        EXEC dbo.spIgMovimientos_Registrar @IdCompania, @IdCuenta, @FechaMovimiento, 'TRANSFERENCIA_ENVIADA', @Monto,
             @NumeroReferencia, @Concepto, @Beneficiario, NULL, NULL, @IdUsuario, @Id OUTPUT, NULL, 0, @IdComp;
        EXEC dbo.spIgMovimientos_Registrar @IdCompania, @IdCuentaDestino, @FechaMovimiento, 'TRANSFERENCIA_RECIBIDA', @Monto,
             @NumeroReferencia, @Concepto, @Beneficiario, NULL, NULL, @IdUsuario, @IdRecibida OUTPUT, NULL, 0, @IdComp;

        UPDATE dbo.IgMovimientosBancarios SET IdMovimientoRelacionado = @IdRecibida, IdCuentaContraparte = @IdCuentaDestino
         WHERE IdMovimiento = @Id;
        UPDATE dbo.IgMovimientosBancarios SET IdMovimientoRelacionado = @Id, IdCuentaContraparte = @IdCuenta
         WHERE IdMovimiento = @IdRecibida;
        IF @IdComp IS NOT NULL UPDATE dbo.IgComprobantes SET IdOrigen = @Id WHERE IdComprobante = @IdComp;
    END
    ELSE
        EXEC dbo.spIgMovimientos_Registrar @IdCompania, @IdCuenta, @FechaMovimiento, @TipoMovimiento, @Monto,
             @NumeroReferencia, @Concepto, @Beneficiario, NULL, NULL, @IdUsuario, @Id OUTPUT, @IdCuentaContableContra, 1, @IdComp;

    COMMIT TRANSACTION;
    SELECT @Id AS IdMovimiento;
END
GO

-- ============================================================
-- 12. Depositos: caja (efectivo), contrapartida contable y comprobante
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgDepositos_Mant
    @IdDeposito        BIGINT,        -- 0 = nuevo
    @IdCompania        INT,
    @IdCuenta          INT,
    @FechaDeposito     DATE,
    @Monto             DECIMAL(18,2),
    @TipoDeposito      VARCHAR(20),
    @NumeroReferencia  VARCHAR(50)  = NULL,
    @NumeroComprobante VARCHAR(50)  = NULL,
    @Concepto          VARCHAR(250) = NULL,
    @OrigenFondos      VARCHAR(100) = NULL,
    @Beneficiario      VARCHAR(150) = NULL,
    @Observacion       VARCHAR(500) = NULL,
    @IdUsuario         INT          = NULL,
    @IdCaja            INT          = NULL,
    @IdCuentaContableContra INT     = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @TipoDeposito      = UPPER(LTRIM(RTRIM(ISNULL(@TipoDeposito, ''))));
    SET @NumeroReferencia  = NULLIF(LTRIM(RTRIM(@NumeroReferencia)), '');
    SET @NumeroComprobante = NULLIF(LTRIM(RTRIM(@NumeroComprobante)), '');
    SET @Concepto          = NULLIF(LTRIM(RTRIM(@Concepto)), '');
    SET @OrigenFondos      = NULLIF(LTRIM(RTRIM(@OrigenFondos)), '');
    SET @Beneficiario      = NULLIF(LTRIM(RTRIM(@Beneficiario)), '');
    SET @Observacion       = NULLIF(LTRIM(RTRIM(@Observacion)), '');
    SET @IdCaja            = NULLIF(@IdCaja, 0);
    SET @IdCuentaContableContra = NULLIF(@IdCuentaContableContra, 0);

    IF @FechaDeposito IS NULL THROW 50001, 'La fecha del deposito es obligatoria.', 1;
    IF @FechaDeposito > CAST(GETDATE() AS DATE) THROW 50001, 'La fecha del deposito no puede ser futura.', 1;
    IF @Monto IS NULL OR @Monto <= 0 THROW 50001, 'El monto debe ser mayor que cero.', 1;
    IF @TipoDeposito NOT IN ('EFECTIVO', 'CHEQUE', 'TRANSFERENCIA')
        THROW 50001, 'Tipo de deposito invalido.', 1;
    IF @TipoDeposito IN ('CHEQUE', 'TRANSFERENCIA') AND @NumeroReferencia IS NULL
        THROW 50001, 'Para cheque o transferencia el numero de referencia es obligatorio.', 1;

    DECLARE @MonedaCuenta CHAR(3), @CBanco INT;
    SELECT @MonedaCuenta = Moneda, @CBanco = IdCuentaContable FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;
    IF @MonedaCuenta IS NULL THROW 50003, 'La cuenta bancaria no existe.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania AND RTRIM(Estado) = 'A')
        THROW 50004, 'La cuenta bancaria esta inactiva.', 1;

    -- Efectivo: sale de una caja. Cheque / transferencia: no usan caja.
    IF @TipoDeposito = 'EFECTIVO'
    BEGIN
        IF @IdCaja IS NULL THROW 50001, 'Un deposito en efectivo exige la caja de origen.', 1;
        DECLARE @MonedaCaja CHAR(3), @EstadoCaja CHAR(1), @CCaja INT;
        SELECT @MonedaCaja = Moneda, @EstadoCaja = Estado, @CCaja = IdCuentaContable FROM dbo.IgCajas WHERE IdCaja = @IdCaja AND IdCompania = @IdCompania;
        IF @MonedaCaja IS NULL THROW 50003, 'La caja no existe.', 1;
        IF @EstadoCaja <> 'A' THROW 50004, 'La caja esta inactiva.', 1;
        IF @MonedaCaja <> @MonedaCuenta THROW 50001, 'La caja y la cuenta bancaria deben tener la misma moneda.', 1;
        -- La contrapartida del comprobante es la cuenta contable de la caja
        IF @CBanco IS NOT NULL AND @CCaja IS NULL
            THROW 50006, 'La caja no tiene cuenta contable y la cuenta bancaria si: enlace la caja a una cuenta contable.', 1;
        SET @IdCuentaContableContra = @CCaja;
    END
    ELSE
    BEGIN
        SET @IdCaja = NULL;
        IF @CBanco IS NOT NULL AND @IdCuentaContableContra IS NULL
            THROW 50006, 'Indique la cuenta contable de contrapartida del deposito.', 1;
    END

    IF @NumeroReferencia IS NOT NULL
       AND EXISTS (SELECT 1 FROM dbo.IgDepositos
                    WHERE IdCuenta = @IdCuenta AND NumeroReferencia = @NumeroReferencia
                      AND Estado <> 'X' AND IdDeposito <> @IdDeposito)
        THROW 50002, 'Esa referencia ya fue registrada en un deposito de esta cuenta.', 1;

    IF @IdDeposito = 0
    BEGIN
        INSERT INTO dbo.IgDepositos (IdCompania, IdCuenta, FechaDeposito, Monto, TipoDeposito, NumeroReferencia,
                                     NumeroComprobante, Concepto, OrigenFondos, Beneficiario, Estado, Observacion, IdUsuario,
                                     IdCaja, IdCuentaContableContra)
        VALUES (@IdCompania, @IdCuenta, @FechaDeposito, @Monto, @TipoDeposito, @NumeroReferencia,
                @NumeroComprobante, @Concepto, @OrigenFondos, @Beneficiario, 'P', @Observacion, @IdUsuario,
                @IdCaja, @IdCuentaContableContra);
        SELECT SCOPE_IDENTITY() AS IdDeposito;
    END
    ELSE
    BEGIN
        DECLARE @EstadoActual CHAR(1);
        SELECT @EstadoActual = Estado FROM dbo.IgDepositos WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;
        IF @EstadoActual IS NULL THROW 50003, 'El deposito no existe.', 1;
        IF @EstadoActual <> 'P' THROW 50004, 'Solo se pueden modificar depositos pendientes.', 1;

        UPDATE dbo.IgDepositos
           SET IdCuenta = @IdCuenta, FechaDeposito = @FechaDeposito, Monto = @Monto, TipoDeposito = @TipoDeposito,
               NumeroReferencia = @NumeroReferencia, NumeroComprobante = @NumeroComprobante, Concepto = @Concepto,
               OrigenFondos = @OrigenFondos, Beneficiario = @Beneficiario, Observacion = @Observacion,
               IdCaja = @IdCaja, IdCuentaContableContra = @IdCuentaContableContra
         WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;
        SELECT @IdDeposito AS IdDeposito;
    END
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgDepositos_Edit
    @IdCompania INT,
    @IdDeposito BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.IdDeposito, d.IdCompania, d.IdCuenta,
           FechaDeposito = CONVERT(VARCHAR(10), d.FechaDeposito, 120),
           d.Monto, d.TipoDeposito, d.NumeroReferencia, d.NumeroComprobante, d.Concepto,
           d.OrigenFondos, d.Beneficiario, d.Estado, d.Observacion,
           DescEstado = CASE d.Estado WHEN 'P' THEN 'Pendiente' WHEN 'C' THEN 'Confirmado' ELSE 'Anulado' END,
           d.IdConciliacion, d.IdCaja, d.IdCuentaContableContra, d.IdComprobanteContable
      FROM dbo.IgDepositos d
     WHERE d.IdCompania = @IdCompania AND d.IdDeposito = @IdDeposito;
END
GO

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
            @Ref VARCHAR(50), @Concepto VARCHAR(250), @Benef VARCHAR(150), @IdCaja INT, @Contra INT;
    SELECT @Estado = Estado, @IdCuenta = IdCuenta, @Fecha = CAST(FechaDeposito AS DATE), @Monto = Monto,
           @Tipo = TipoDeposito, @Ref = NumeroReferencia, @Concepto = Concepto, @Benef = Beneficiario,
           @IdCaja = IdCaja, @Contra = IdCuentaContableContra
      FROM dbo.IgDepositos WITH (UPDLOCK)
     WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;
    IF @Estado IS NULL THROW 50003, 'El deposito no existe.', 1;
    IF @Estado <> 'P'  THROW 50004, 'Solo se pueden confirmar depositos pendientes.', 1;

    DECLARE @IdMov BIGINT, @IdComp BIGINT = NULL, @IdMovCaja BIGINT;
    DECLARE @Conc VARCHAR(250) = ISNULL(@Concepto, 'Deposito ' + LOWER(@Tipo));

    -- Un solo comprobante por deposito (banco vs. caja / contrapartida elegida); lo crea el movimiento bancario
    EXEC dbo.spIgMovimientos_Registrar @IdCompania, @IdCuenta, @Fecha, 'DEPOSITO', @Monto,
         @Ref, @Conc, @Benef, 'IgDepositos', @IdDeposito, @IdUsuario, @IdMov OUTPUT, @Contra, 1, @IdComp OUTPUT;

    -- Efectivo: sale de la caja (comparte el comprobante ya creado)
    IF @Tipo = 'EFECTIVO' AND @IdCaja IS NOT NULL
        EXEC dbo.spIgMovimientosCaja_Registrar @IdCompania, @IdCaja, @Fecha, 'SALIDA', @Monto, @Conc,
             'IgDepositos', @IdDeposito, @Contra, 0, @IdComp, @IdUsuario, @IdMovCaja OUTPUT;

    IF @IdComp IS NOT NULL
        UPDATE dbo.IgComprobantes SET IdOrigen = @IdDeposito, OrigenTabla = 'IgDepositos' WHERE IdComprobante = @IdComp;

    UPDATE dbo.IgDepositos
       SET Estado = 'C', FechaConfirmacion = SYSDATETIME(), IdUsuario = ISNULL(@IdUsuario, IdUsuario),
           IdMovimiento = @IdMov, IdComprobanteContable = @IdComp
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

    -- Un deposito confirmado afecto banco, caja (si fue efectivo) y contabilidad: se revierte todo
    IF @IdMov IS NOT NULL
    BEGIN
        EXEC dbo.spIgMovimientos_Revertir @IdCompania, @IdMov, @Observacion;   -- tambien anula el comprobante

        DECLARE @IdMovCaja BIGINT;
        DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
            SELECT IdMovimientoCaja FROM dbo.IgMovimientosCaja WHERE OrigenTabla = 'IgDepositos' AND IdOrigen = @IdDeposito AND Estado = 'A';
        OPEN cur; FETCH NEXT FROM cur INTO @IdMovCaja;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC dbo.spIgMovimientosCaja_Revertir @IdCompania, @IdMovCaja, @Observacion, 0;
            FETCH NEXT FROM cur INTO @IdMovCaja;
        END
        CLOSE cur; DEALLOCATE cur;
    END

    UPDATE dbo.IgDepositos SET Estado = 'X', Observacion = @Observacion
     WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;

    COMMIT TRANSACTION;
END
GO

-- ============================================================
-- 13. Cuentas bancarias: enlace con cuenta contable
-- ============================================================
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
    @SaldoInicial DECIMAL(18,2) = 0,
    @IdCuentaContable INT       = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @NumCuenta  = LTRIM(RTRIM(ISNULL(@NumCuenta, '')));
    SET @DescCuenta = LTRIM(RTRIM(ISNULL(@DescCuenta, '')));
    SET @TipoCuenta = UPPER(LTRIM(RTRIM(ISNULL(@TipoCuenta, ''))));
    SET @Moneda     = UPPER(LTRIM(RTRIM(ISNULL(@Moneda, ''))));
    SET @IdCuentaContable = NULLIF(@IdCuentaContable, 0);

    IF @NumCuenta = ''  THROW 50001, 'El numero de cuenta es obligatorio.', 1;
    IF @DescCuenta = '' THROW 50001, 'La descripcion de la cuenta es obligatoria.', 1;
    IF @TipoCuenta NOT IN ('CORRIENTE', 'AHORROS') THROW 50001, 'Tipo de cuenta invalido.', 1;
    IF @Moneda NOT IN ('DOP', 'USD', 'EUR') THROW 50001, 'Moneda invalida.', 1;
    IF @IdCuenta = 0 AND @SaldoInicial < 0 THROW 50001, 'El saldo inicial no puede ser negativo.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.IgBancos WHERE IdBanco = @IdBanco)
        THROW 50003, 'El banco seleccionado no existe.', 1;
    IF @IdCuenta = 0 AND NOT EXISTS (SELECT 1 FROM dbo.IgBancos WHERE IdBanco = @IdBanco AND Estado = 'A')
        THROW 50004, 'El banco seleccionado esta inactivo.', 1;
    IF @IdCuentaContable IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM dbo.IgCuentasContables WHERE IdCuentaContable = @IdCuentaContable AND IdCompania = @IdCompania
               AND Estado = 'A' AND AceptaMovimiento = 1 AND TipoCuenta = 'ACTIVO')
        THROW 50004, 'La cuenta contable del banco debe ser de tipo ACTIVO, estar activa y aceptar movimientos.', 1;

    IF EXISTS (SELECT 1 FROM dbo.IgCuentas
                WHERE IdCompania = @IdCompania AND IdBanco = @IdBanco
                  AND NumCuenta = @NumCuenta AND IdCuenta <> @IdCuenta)
        THROW 50002, 'Ya existe esa cuenta en el banco seleccionado.', 1;

    IF @IdCuenta = 0
    BEGIN
        INSERT INTO dbo.IgCuentas (IdCompania, NumCuenta, DescCuenta, Balance, Estado, IdBanco,
                                   TipoCuenta, Moneda, SaldoInicial, IdCuentaContable)
        VALUES (@IdCompania, @NumCuenta, @DescCuenta, @SaldoInicial, 'A', @IdBanco,
                @TipoCuenta, @Moneda, @SaldoInicial, @IdCuentaContable);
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
               TipoCuenta = @TipoCuenta, Moneda = @Moneda, IdCuentaContable = @IdCuentaContable
         WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;
        SELECT @IdCuenta AS IdCuenta;
    END
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCuentas_Edit
    @IdCompania INT,
    @IdCuenta   INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.IdCompania, c.IdCuenta, c.NumCuenta, c.DescCuenta, c.IdBanco, c.Balance, c.Estado,
           c.TipoCuenta, c.Moneda, c.SaldoInicial, c.IdCuentaContable,
           DescEstado = e.DescEstado
      FROM dbo.IgCuentas c
           INNER JOIN dbo.viE_Estados e ON e.IdEstado = c.Estado
     WHERE c.IdCompania = @IdCompania AND c.IdCuenta = @IdCuenta;
END
GO

-- ============================================================
-- 14. Conciliacion bancaria
-- ============================================================
-- Saldo segun libros de una conciliacion: saldo inicial + movimientos de las conciliaciones cerradas de la
-- cuenta + los marcados en esta
CREATE OR ALTER PROCEDURE dbo.spIgConciliaciones_Totales
    @IdCompania INT, @IdConciliacion BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.IdConciliacion, c.IdCuenta, FechaCorte = CONVERT(VARCHAR(10), c.FechaCorte, 120), c.SaldoEstadoBancario,
           SaldoLibros = cu.SaldoInicial + ISNULL(x.Neto, 0),
           Diferencia = c.SaldoEstadoBancario - (cu.SaldoInicial + ISNULL(x.Neto, 0)),
           c.Estado
      FROM dbo.IgConciliaciones c
           INNER JOIN dbo.IgCuentas cu ON cu.IdCuenta = c.IdCuenta
           OUTER APPLY (SELECT SUM(CAST(m.Signo AS DECIMAL(18,2)) * m.Monto) AS Neto
                          FROM dbo.IgMovimientosBancarios m
                         WHERE m.IdCuenta = c.IdCuenta AND m.Estado = 'A'
                           AND (m.IdConciliacion = c.IdConciliacion
                                OR m.IdConciliacion IN (SELECT IdConciliacion FROM dbo.IgConciliaciones
                                                         WHERE IdCuenta = c.IdCuenta AND Estado = 'C'))) x
     WHERE c.IdCompania = @IdCompania AND c.IdConciliacion = @IdConciliacion;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgConciliaciones_List
    @IdCompania INT, @IdCuenta INT = 0, @Estado CHAR(1) = ''
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.IdConciliacion, c.IdCuenta, cu.DescCuenta, cu.NumCuenta, NombreBanco = b.Nombre, cu.Moneda,
           FechaCorte = CONVERT(VARCHAR(10), c.FechaCorte, 103), c.SaldoEstadoBancario, c.SaldoLibros, c.Diferencia,
           c.Estado, DescEstado = CASE c.Estado WHEN 'B' THEN 'Borrador' WHEN 'C' THEN 'Cerrada' ELSE 'Anulada' END
      FROM dbo.IgConciliaciones c
           INNER JOIN dbo.IgCuentas cu ON cu.IdCuenta = c.IdCuenta
           INNER JOIN dbo.IgBancos b ON b.IdBanco = cu.IdBanco
     WHERE c.IdCompania = @IdCompania AND (@IdCuenta = 0 OR c.IdCuenta = @IdCuenta) AND (@Estado = '' OR c.Estado = @Estado)
     ORDER BY c.FechaCorte DESC, c.IdConciliacion DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgConciliaciones_Mant
    @IdConciliacion      BIGINT,    -- 0 = nueva
    @IdCompania          INT,
    @IdCuenta            INT,
    @FechaCorte          DATE,
    @SaldoEstadoBancario DECIMAL(18,2),
    @IdUsuario           INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @FechaCorte IS NULL THROW 50001, 'La fecha de corte es obligatoria.', 1;
    IF @FechaCorte > CAST(GETDATE() AS DATE) THROW 50001, 'La fecha de corte no puede ser futura.', 1;
    IF @SaldoEstadoBancario IS NULL THROW 50001, 'El saldo del estado bancario es obligatorio.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania)
        THROW 50003, 'La cuenta bancaria no existe.', 1;

    -- El corte debe ser posterior al de la ultima conciliacion cerrada de la cuenta
    IF EXISTS (SELECT 1 FROM dbo.IgConciliaciones WHERE IdCuenta = @IdCuenta AND Estado = 'C' AND FechaCorte >= @FechaCorte
                  AND IdConciliacion <> @IdConciliacion)
        THROW 50004, 'La fecha de corte debe ser posterior a la ultima conciliacion cerrada de la cuenta.', 1;

    IF @IdConciliacion = 0
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.IgConciliaciones WHERE IdCuenta = @IdCuenta AND Estado = 'B')
            THROW 50002, 'La cuenta ya tiene una conciliacion abierta (borrador). Cierrela o anulela primero.', 1;
        INSERT INTO dbo.IgConciliaciones (IdCompania, IdCuenta, FechaCorte, SaldoEstadoBancario, IdUsuario)
        VALUES (@IdCompania, @IdCuenta, @FechaCorte, @SaldoEstadoBancario, @IdUsuario);
        SELECT SCOPE_IDENTITY() AS IdConciliacion;
    END
    ELSE
    BEGIN
        DECLARE @Estado CHAR(1), @IdCuentaActual INT;
        SELECT @Estado = Estado, @IdCuentaActual = IdCuenta FROM dbo.IgConciliaciones
         WHERE IdConciliacion = @IdConciliacion AND IdCompania = @IdCompania;
        IF @Estado IS NULL THROW 50003, 'La conciliacion no existe.', 1;
        IF @Estado <> 'B' THROW 50004, 'Solo se puede modificar una conciliacion en borrador.', 1;
        IF @IdCuentaActual <> @IdCuenta THROW 50004, 'No se puede cambiar la cuenta de la conciliacion.', 1;
        IF EXISTS (SELECT 1 FROM dbo.IgMovimientosBancarios WHERE IdConciliacion = @IdConciliacion AND CAST(FechaMovimiento AS DATE) > @FechaCorte)
            THROW 50004, 'Hay movimientos marcados posteriores a la nueva fecha de corte.', 1;
        UPDATE dbo.IgConciliaciones SET FechaCorte = @FechaCorte, SaldoEstadoBancario = @SaldoEstadoBancario
         WHERE IdConciliacion = @IdConciliacion;
        SELECT @IdConciliacion AS IdConciliacion;
    END
END
GO

-- Movimientos vigentes de la cuenta hasta el corte, sin conciliar (o ya marcados en esta conciliacion)
CREATE OR ALTER PROCEDURE dbo.spIgConciliaciones_Pendientes
    @IdCompania INT, @IdConciliacion BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT m.IdMovimiento, FechaMovimiento = CONVERT(VARCHAR(10), m.FechaMovimiento, 103),
           m.TipoMovimiento,
           DescTipo = CASE m.TipoMovimiento
                        WHEN 'DEPOSITO' THEN 'Deposito' WHEN 'RETIRO' THEN 'Retiro'
                        WHEN 'TRANSFERENCIA_ENVIADA' THEN 'Transf. enviada' WHEN 'TRANSFERENCIA_RECIBIDA' THEN 'Transf. recibida'
                        WHEN 'NOTA_CREDITO' THEN 'Nota credito' WHEN 'NOTA_DEBITO' THEN 'Nota debito' ELSE 'Cheque' END,
           m.NumeroReferencia, m.Concepto, MontoFirmado = CAST(m.Signo AS DECIMAL(18,2)) * m.Monto,
           Marcado = CAST(CASE WHEN m.IdConciliacion = c.IdConciliacion THEN 1 ELSE 0 END AS BIT)
      FROM dbo.IgConciliaciones c
           INNER JOIN dbo.IgMovimientosBancarios m ON m.IdCuenta = c.IdCuenta
     WHERE c.IdCompania = @IdCompania AND c.IdConciliacion = @IdConciliacion
       AND m.Estado = 'A' AND CAST(m.FechaMovimiento AS DATE) <= c.FechaCorte
       AND (m.IdConciliacion IS NULL OR m.IdConciliacion = c.IdConciliacion)
     ORDER BY m.FechaMovimiento, m.IdMovimiento;
END
GO

-- Fija exactamente el conjunto de movimientos marcados (lista de ids separada por comas)
CREATE OR ALTER PROCEDURE dbo.spIgConciliaciones_SetMarcas
    @IdCompania INT, @IdConciliacion BIGINT, @Ids VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Estado CHAR(1), @IdCuenta INT, @Corte DATE;
    SELECT @Estado = Estado, @IdCuenta = IdCuenta, @Corte = FechaCorte
      FROM dbo.IgConciliaciones WHERE IdConciliacion = @IdConciliacion AND IdCompania = @IdCompania;
    IF @Estado IS NULL THROW 50003, 'La conciliacion no existe.', 1;
    IF @Estado <> 'B' THROW 50004, 'Solo se pueden marcar movimientos en una conciliacion en borrador.', 1;

    DECLARE @Sel TABLE (IdMovimiento BIGINT PRIMARY KEY);
    IF NULLIF(LTRIM(RTRIM(@Ids)), '') IS NOT NULL
    BEGIN
        DECLARE @x XML = CAST('<i>' + REPLACE(@Ids, ',', '</i><i>') + '</i>' AS XML);
        INSERT INTO @Sel
        SELECT DISTINCT TRY_CONVERT(BIGINT, t.c.value('.', 'VARCHAR(30)')) FROM @x.nodes('/i') t(c)
        WHERE TRY_CONVERT(BIGINT, t.c.value('.', 'VARCHAR(30)')) IS NOT NULL;
    END

    -- Todo lo seleccionado debe ser elegible
    IF EXISTS (SELECT 1 FROM @Sel s
                WHERE NOT EXISTS (SELECT 1 FROM dbo.IgMovimientosBancarios m
                                   WHERE m.IdMovimiento = s.IdMovimiento AND m.IdCuenta = @IdCuenta AND m.Estado = 'A'
                                     AND CAST(m.FechaMovimiento AS DATE) <= @Corte
                                     AND (m.IdConciliacion IS NULL OR m.IdConciliacion = @IdConciliacion)))
        THROW 50004, 'Algun movimiento seleccionado no es elegible (anulado, posterior al corte o ya conciliado).', 1;

    BEGIN TRANSACTION;

    -- Desmarcar lo que ya no esta seleccionado
    UPDATE m SET IdConciliacion = NULL
      FROM dbo.IgMovimientosBancarios m
     WHERE m.IdConciliacion = @IdConciliacion AND m.IdMovimiento NOT IN (SELECT IdMovimiento FROM @Sel);
    UPDATE d SET IdConciliacion = NULL
      FROM dbo.IgDepositos d
     WHERE d.IdConciliacion = @IdConciliacion
       AND (d.IdMovimiento IS NULL OR d.IdMovimiento NOT IN (SELECT IdMovimiento FROM @Sel));

    -- Marcar lo seleccionado (y su deposito de origen)
    UPDATE m SET IdConciliacion = @IdConciliacion
      FROM dbo.IgMovimientosBancarios m INNER JOIN @Sel s ON s.IdMovimiento = m.IdMovimiento;
    UPDATE d SET IdConciliacion = @IdConciliacion
      FROM dbo.IgDepositos d INNER JOIN @Sel s ON s.IdMovimiento = d.IdMovimiento;

    COMMIT TRANSACTION;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgConciliaciones_Cerrar
    @IdCompania INT, @IdConciliacion BIGINT, @IdUsuario INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;
    DECLARE @Estado CHAR(1);
    SELECT @Estado = Estado FROM dbo.IgConciliaciones WITH (UPDLOCK) WHERE IdConciliacion = @IdConciliacion AND IdCompania = @IdCompania;
    IF @Estado IS NULL THROW 50003, 'La conciliacion no existe.', 1;
    IF @Estado <> 'B' THROW 50004, 'Solo se puede cerrar una conciliacion en borrador.', 1;

    DECLARE @T TABLE (IdConciliacion BIGINT, IdCuenta INT, FechaCorte VARCHAR(10), SaldoEstadoBancario DECIMAL(18,2),
                      SaldoLibros DECIMAL(18,2), Diferencia DECIMAL(18,2), Estado CHAR(1));
    INSERT INTO @T EXEC dbo.spIgConciliaciones_Totales @IdCompania, @IdConciliacion;

    DECLARE @Dif DECIMAL(18,2), @Libros DECIMAL(18,2);
    SELECT @Dif = Diferencia, @Libros = SaldoLibros FROM @T;
    IF @Dif <> 0
    BEGIN
        DECLARE @Msg NVARCHAR(200) = N'No se puede cerrar: la diferencia debe ser 0. Diferencia actual: ' + CONVERT(NVARCHAR(30), @Dif, 1);
        THROW 50005, @Msg, 1;
    END

    UPDATE dbo.IgConciliaciones
       SET Estado = 'C', SaldoLibros = @Libros, Diferencia = @Dif, FechaCierre = SYSDATETIME(), IdUsuario = ISNULL(@IdUsuario, IdUsuario)
     WHERE IdConciliacion = @IdConciliacion;
    COMMIT TRANSACTION;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgConciliaciones_Anular
    @IdCompania INT, @IdConciliacion BIGINT, @Observacion VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Observacion = NULLIF(LTRIM(RTRIM(@Observacion)), '');
    IF @Observacion IS NULL THROW 50001, 'Indique el motivo de la anulacion.', 1;

    BEGIN TRANSACTION;
    DECLARE @Estado CHAR(1), @IdCuenta INT, @Corte DATE;
    SELECT @Estado = Estado, @IdCuenta = IdCuenta, @Corte = FechaCorte
      FROM dbo.IgConciliaciones WITH (UPDLOCK) WHERE IdConciliacion = @IdConciliacion AND IdCompania = @IdCompania;
    IF @Estado IS NULL THROW 50003, 'La conciliacion no existe.', 1;
    IF @Estado = 'X' THROW 50004, 'La conciliacion ya esta anulada.', 1;
    -- Una cerrada solo se anula si es la ultima cerrada de la cuenta (las siguientes dependen de ella)
    IF @Estado = 'C' AND EXISTS (SELECT 1 FROM dbo.IgConciliaciones WHERE IdCuenta = @IdCuenta AND Estado = 'C' AND FechaCorte > @Corte)
        THROW 50004, 'Solo se puede anular la ultima conciliacion cerrada de la cuenta.', 1;

    UPDATE dbo.IgMovimientosBancarios SET IdConciliacion = NULL WHERE IdConciliacion = @IdConciliacion;
    UPDATE dbo.IgDepositos SET IdConciliacion = NULL WHERE IdConciliacion = @IdConciliacion;
    UPDATE dbo.IgConciliaciones SET Estado = 'X', Observacion = @Observacion WHERE IdConciliacion = @IdConciliacion;
    COMMIT TRANSACTION;
END
GO

PRINT 'Fase 3 IG (Caja, Contabilidad y Conciliacion) completada.';
GO
