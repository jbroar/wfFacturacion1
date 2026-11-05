/*
  MODULO INGRESOS Y GASTOS (IG) - Fase 1: Bancos, Cuentas bancarias y Depositos

  Jerarquia:  IgBancos -> IgCuentas (cuenta bancaria) -> IgDepositos

  - IgBancos      : tabla nueva (antes los bancos salian de Codigos via viBancos).
                    Se siembra con los IdBanco ya usados por IgCuentas para no romper datos.
  - IgCuentas     : se EVOLUCIONA (no se crea IgCuentasBancarias): se agregan TipoCuenta,
                    Moneda y SaldoInicial, IdBanco pasa a NOT NULL con FK a IgBancos.
  - IgDepositos   : se recrea (la tabla anterior solo tenia IdDeposito/Idcuenta/Estado y 0 filas).
                    Incluye columnas de enlace para fases siguientes (movimiento bancario,
                    caja, comprobante contable, conciliacion) sin FK todavia.

  Ejecutar con sqlcmd -I (QUOTED_IDENTIFIER ON, requerido por el indice filtrado).
  Las reglas de negocio se validan en los SP con THROW (50001+); la pagina muestra el mensaje.
*/

-- ============================================================
-- 1. IgBancos
-- ============================================================
IF OBJECT_ID('dbo.IgBancos', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.IgBancos
    (
        IdBanco  INT IDENTITY(1,1) NOT NULL,
        Codigo   VARCHAR(20)  NOT NULL,
        Nombre   VARCHAR(150) NOT NULL,
        Estado   CHAR(1)      NOT NULL CONSTRAINT DF_IgBancos_Estado DEFAULT 'A',
        CONSTRAINT PK_IgBancos        PRIMARY KEY (IdBanco),
        CONSTRAINT UQ_IgBancos_Codigo UNIQUE (Codigo),
        CONSTRAINT UQ_IgBancos_Nombre UNIQUE (Nombre),
        CONSTRAINT CK_IgBancos_Estado CHECK (Estado IN ('A', 'I'))
    );

    -- Se conservan los Id que ya usa IgCuentas.IdBanco (1 = BPD, 2 = BanReservas, 3 = BHD)
    SET IDENTITY_INSERT dbo.IgBancos ON;
    INSERT INTO dbo.IgBancos (IdBanco, Codigo, Nombre, Estado) VALUES
        (1, 'BPD',         'Banco Popular Dominicano', 'A'),
        (2, 'BANRESERVAS', 'Banco de Reservas',        'A'),
        (3, 'BHD',         'Banco BHD Leon',           'A');
    SET IDENTITY_INSERT dbo.IgBancos OFF;
    DBCC CHECKIDENT ('dbo.IgBancos', RESEED, 3) WITH NO_INFOMSGS;
    PRINT 'OK: IgBancos creada y sembrada.';
END
GO

-- ============================================================
-- 2. IgCuentas (cuenta bancaria): columnas nuevas
-- ============================================================
IF COL_LENGTH('dbo.IgCuentas', 'TipoCuenta') IS NULL
    ALTER TABLE dbo.IgCuentas ADD TipoCuenta VARCHAR(20) NOT NULL
        CONSTRAINT DF_IgCuentas_TipoCuenta DEFAULT 'CORRIENTE';
IF COL_LENGTH('dbo.IgCuentas', 'Moneda') IS NULL
    ALTER TABLE dbo.IgCuentas ADD Moneda CHAR(3) NOT NULL
        CONSTRAINT DF_IgCuentas_Moneda DEFAULT 'DOP';
IF COL_LENGTH('dbo.IgCuentas', 'SaldoInicial') IS NULL
    ALTER TABLE dbo.IgCuentas ADD SaldoInicial DECIMAL(18,2) NOT NULL
        CONSTRAINT DF_IgCuentas_SaldoInicial DEFAULT 0;
GO

-- Las cuentas existentes ya tienen IdBanco; se exige y se relaciona con IgBancos
IF EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdBanco IS NULL OR IdBanco NOT IN (SELECT IdBanco FROM dbo.IgBancos))
    THROW 50000, 'IgCuentas tiene cuentas sin banco o con un banco que no existe en IgBancos. Corrija antes de continuar.', 1;
GO

ALTER TABLE dbo.IgCuentas ALTER COLUMN IdBanco INT NOT NULL;
GO

IF OBJECT_ID('dbo.FK_IgCuentas_IgBancos', 'F') IS NULL
    ALTER TABLE dbo.IgCuentas ADD CONSTRAINT FK_IgCuentas_IgBancos
        FOREIGN KEY (IdBanco) REFERENCES dbo.IgBancos (IdBanco);
IF OBJECT_ID('dbo.UQ_IgCuentas_Banco_Numero', 'UQ') IS NULL
    ALTER TABLE dbo.IgCuentas ADD CONSTRAINT UQ_IgCuentas_Banco_Numero
        UNIQUE (IdCompania, IdBanco, NumCuenta);
IF OBJECT_ID('dbo.CK_IgCuentas_TipoCuenta', 'C') IS NULL
    ALTER TABLE dbo.IgCuentas ADD CONSTRAINT CK_IgCuentas_TipoCuenta
        CHECK (TipoCuenta IN ('CORRIENTE', 'AHORROS'));
IF OBJECT_ID('dbo.CK_IgCuentas_Moneda', 'C') IS NULL
    ALTER TABLE dbo.IgCuentas ADD CONSTRAINT CK_IgCuentas_Moneda
        CHECK (Moneda IN ('DOP', 'USD', 'EUR'));
GO
PRINT 'OK: IgCuentas evolucionada.';
GO

-- ============================================================
-- 3. IgDepositos (se recrea; solo si esta vacia)
-- ============================================================
IF OBJECT_ID('dbo.IgDepositos', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.IgDepositos', 'IdCompania') IS NULL      -- estructura anterior
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.IgDepositos)
        THROW 50000, 'IgDepositos (estructura anterior) tiene datos; no se recrea.', 1;
    DROP TABLE dbo.IgDepositos;
END
GO

IF OBJECT_ID('dbo.IgDepositos', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.IgDepositos
    (
        IdDeposito            BIGINT IDENTITY(1,1) NOT NULL,
        IdCompania            INT           NOT NULL,
        IdCuenta              INT           NOT NULL,   -- IgCuentas.IdCuenta es INT
        FechaDeposito         DATETIME2(0)  NOT NULL,
        Monto                 DECIMAL(18,2) NOT NULL,
        TipoDeposito          VARCHAR(20)   NOT NULL,
        NumeroReferencia      VARCHAR(50)   NULL,
        NumeroComprobante     VARCHAR(50)   NULL,
        Concepto              VARCHAR(250)  NULL,
        OrigenFondos          VARCHAR(100)  NULL,
        Beneficiario          VARCHAR(150)  NULL,
        Estado                CHAR(1)       NOT NULL CONSTRAINT DF_IgDepositos_Estado DEFAULT 'P',
        Observacion           VARCHAR(500)  NULL,

        -- Enlaces para fases siguientes (sin FK hasta que existan las tablas)
        IdMovimiento          BIGINT NULL,   -- IgMovimientosBancarios
        IdCaja                INT    NULL,   -- Caja de origen del efectivo
        IdComprobanteContable BIGINT NULL,   -- Asiento/comprobante contable
        IdConciliacion        BIGINT NULL,   -- Conciliacion bancaria

        -- Auditoria
        IdUsuario             INT          NULL,
        FechaRegistro         DATETIME2(0) NOT NULL CONSTRAINT DF_IgDepositos_FechaRegistro DEFAULT SYSDATETIME(),
        FechaConfirmacion     DATETIME2(0) NULL,

        CONSTRAINT PK_IgDepositos PRIMARY KEY (IdDeposito),
        CONSTRAINT FK_IgDepositos_IgCuentas FOREIGN KEY (IdCuenta) REFERENCES dbo.IgCuentas (IdCuenta),
        CONSTRAINT CK_IgDepositos_Monto  CHECK (Monto > 0),
        CONSTRAINT CK_IgDepositos_Tipo   CHECK (TipoDeposito IN ('EFECTIVO', 'CHEQUE', 'TRANSFERENCIA')),
        -- P = Pendiente, C = Confirmado, X = Anulado
        CONSTRAINT CK_IgDepositos_Estado CHECK (Estado IN ('P', 'C', 'X'))
    );

    -- Una misma referencia (cheque / transferencia) no se registra dos veces en la cuenta
    CREATE UNIQUE INDEX UX_IgDepositos_Cuenta_Referencia
        ON dbo.IgDepositos (IdCuenta, NumeroReferencia)
        WHERE NumeroReferencia IS NOT NULL AND Estado <> 'X';

    CREATE INDEX IX_IgDepositos_Compania_Fecha ON dbo.IgDepositos (IdCompania, FechaDeposito);
    PRINT 'OK: IgDepositos creada.';
END
GO

-- ============================================================
-- 4. SP IgBancos
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgBancos_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT b.IdBanco, b.Codigo, b.Nombre, b.Estado,
           DescEstado = CASE b.Estado WHEN 'A' THEN 'Activo' ELSE 'Inactivo' END
      FROM dbo.IgBancos b
     ORDER BY b.Nombre;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgBancos_Edit
    @IdBanco INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT b.IdBanco, b.Codigo, b.Nombre, b.Estado,
           DescEstado = CASE b.Estado WHEN 'A' THEN 'Activo' ELSE 'Inactivo' END
      FROM dbo.IgBancos b
     WHERE b.IdBanco = @IdBanco;
END
GO

-- Bancos activos para combos
CREATE OR ALTER PROCEDURE dbo.spIgBancos_Combo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdBanco, Nombre FROM dbo.IgBancos WHERE Estado = 'A' ORDER BY Nombre;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgBancos_Mant
    @IdBanco INT,            -- 0 = nuevo
    @Codigo  VARCHAR(20),
    @Nombre  VARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Codigo = UPPER(LTRIM(RTRIM(ISNULL(@Codigo, ''))));
    SET @Nombre = LTRIM(RTRIM(ISNULL(@Nombre, '')));

    IF @Codigo = '' THROW 50001, 'El codigo del banco es obligatorio.', 1;
    IF @Nombre = '' THROW 50001, 'El nombre del banco es obligatorio.', 1;

    IF EXISTS (SELECT 1 FROM dbo.IgBancos WHERE Codigo = @Codigo AND IdBanco <> @IdBanco)
        THROW 50002, 'Ya existe un banco con ese codigo.', 1;
    IF EXISTS (SELECT 1 FROM dbo.IgBancos WHERE Nombre = @Nombre AND IdBanco <> @IdBanco)
        THROW 50002, 'Ya existe un banco con ese nombre.', 1;

    IF @IdBanco = 0
    BEGIN
        INSERT INTO dbo.IgBancos (Codigo, Nombre, Estado) VALUES (@Codigo, @Nombre, 'A');
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdBanco;
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.IgBancos WHERE IdBanco = @IdBanco)
            THROW 50003, 'El banco no existe.', 1;
        UPDATE dbo.IgBancos SET Codigo = @Codigo, Nombre = @Nombre WHERE IdBanco = @IdBanco;
        SELECT @IdBanco AS IdBanco;
    END
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgBancos_Est
    @IdBanco INT,
    @Estado  CHAR(1)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Estado NOT IN ('A', 'I') THROW 50001, 'Estado invalido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgBancos WHERE IdBanco = @IdBanco)
        THROW 50003, 'El banco no existe.', 1;

    IF @Estado = 'I' AND EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdBanco = @IdBanco AND RTRIM(Estado) = 'A')
        THROW 50004, 'No se puede inactivar: el banco tiene cuentas activas.', 1;

    UPDATE dbo.IgBancos SET Estado = @Estado WHERE IdBanco = @IdBanco;
END
GO

-- ============================================================
-- 5. SP IgCuentas (cuenta bancaria). Se conservan nombres y parametros previos;
--    los nuevos parametros llevan valor por defecto.
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgCuentas_List
    @IdCompania INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.IdCompania, c.IdCuenta, c.NumCuenta, c.DescCuenta, c.Estado,
           NombreBanco = b.Nombre, c.TipoCuenta, c.Moneda, c.SaldoInicial, c.Balance,
           DescEstado = e.DescEstado
      FROM dbo.IgCuentas c
           INNER JOIN dbo.IgBancos   b ON b.IdBanco = c.IdBanco
           INNER JOIN dbo.viE_Estados e ON e.IdEstado = c.Estado
     WHERE c.IdCompania = @IdCompania
     ORDER BY b.Nombre, c.NumCuenta;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCuentas_Edit
    @IdCompania INT,
    @IdCuenta   INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.IdCompania, c.IdCuenta, c.NumCuenta, c.DescCuenta, c.IdBanco, c.Balance, c.Estado,
           c.TipoCuenta, c.Moneda, c.SaldoInicial,
           DescEstado = e.DescEstado
      FROM dbo.IgCuentas c
           INNER JOIN dbo.viE_Estados e ON e.IdEstado = c.Estado
     WHERE c.IdCompania = @IdCompania AND c.IdCuenta = @IdCuenta;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCuentas_Mant
    @IdCuenta     INT,              -- 0 = nueva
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
                @TipoCuenta, @Moneda, @SaldoInicial);   -- sin movimientos, el balance parte del saldo inicial
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdCuenta;
    END
    ELSE
    BEGIN
        DECLARE @MonedaActual CHAR(3), @BancoActual INT;
        SELECT @MonedaActual = Moneda, @BancoActual = IdBanco
          FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;
        IF @MonedaActual IS NULL THROW 50003, 'La cuenta no existe.', 1;

        -- Con depositos registrados no se cambia la moneda ni el banco
        IF (@Moneda <> @MonedaActual OR @IdBanco <> @BancoActual)
           AND EXISTS (SELECT 1 FROM dbo.IgDepositos WHERE IdCuenta = @IdCuenta AND Estado <> 'X')
            THROW 50004, 'No se puede cambiar la moneda ni el banco: la cuenta tiene depositos.', 1;

        UPDATE dbo.IgCuentas
           SET NumCuenta = @NumCuenta, DescCuenta = @DescCuenta, IdBanco = @IdBanco,
               TipoCuenta = @TipoCuenta, Moneda = @Moneda
         WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;
        -- Balance y SaldoInicial no se editan aqui: el balance se calcula con movimientos (Fase 2)
        SELECT @IdCuenta AS IdCuenta;
    END
END
GO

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
    IF @Estado = 'A' AND NOT EXISTS (SELECT 1 FROM dbo.IgCuentas c INNER JOIN dbo.IgBancos b ON b.IdBanco = c.IdBanco
                                      WHERE c.IdCuenta = @IdCuenta AND b.Estado = 'A')
        THROW 50004, 'No se puede activar: el banco de la cuenta esta inactivo.', 1;

    UPDATE dbo.IgCuentas SET Estado = @Estado WHERE IdCuenta = @IdCuenta;
END
GO

-- ============================================================
-- 6. SP IgDepositos
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgDepositos_List
    @IdCompania INT,
    @Desde      DATE,
    @Hasta      DATE,
    @IdCuenta   INT = 0,      -- 0 = todas
    @Estado     CHAR(1) = ''  -- '' = todos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.IdDeposito, d.IdCuenta, c.DescCuenta, c.NumCuenta, NombreBanco = b.Nombre, c.Moneda,
           FechaDeposito = CONVERT(VARCHAR(10), d.FechaDeposito, 103),
           d.Monto, d.TipoDeposito, d.NumeroReferencia, d.Concepto, d.Estado,
           DescEstado = CASE d.Estado WHEN 'P' THEN 'Pendiente' WHEN 'C' THEN 'Confirmado' ELSE 'Anulado' END
      FROM dbo.IgDepositos d
           INNER JOIN dbo.IgCuentas c ON c.IdCuenta = d.IdCuenta
           INNER JOIN dbo.IgBancos  b ON b.IdBanco = c.IdBanco
     WHERE d.IdCompania = @IdCompania
       AND CAST(d.FechaDeposito AS DATE) BETWEEN @Desde AND @Hasta
       AND (@IdCuenta = 0 OR d.IdCuenta = @IdCuenta)
       AND (@Estado = '' OR d.Estado = @Estado)
     ORDER BY d.FechaDeposito DESC, d.IdDeposito DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgDepositos_Edit
    @IdCompania INT,
    @IdDeposito BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.IdDeposito, d.IdCompania, d.IdCuenta,
           FechaDeposito = CONVERT(VARCHAR(10), d.FechaDeposito, 120),   -- yyyy-MM-dd para <input type=date>
           d.Monto, d.TipoDeposito, d.NumeroReferencia, d.NumeroComprobante, d.Concepto,
           d.OrigenFondos, d.Beneficiario, d.Estado, d.Observacion,
           DescEstado = CASE d.Estado WHEN 'P' THEN 'Pendiente' WHEN 'C' THEN 'Confirmado' ELSE 'Anulado' END,
           d.IdConciliacion
      FROM dbo.IgDepositos d
     WHERE d.IdCompania = @IdCompania AND d.IdDeposito = @IdDeposito;
END
GO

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
    @IdUsuario         INT          = NULL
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

    IF @FechaDeposito IS NULL THROW 50001, 'La fecha del deposito es obligatoria.', 1;
    IF @FechaDeposito > CAST(GETDATE() AS DATE) THROW 50001, 'La fecha del deposito no puede ser futura.', 1;
    IF @Monto IS NULL OR @Monto <= 0 THROW 50001, 'El monto debe ser mayor que cero.', 1;
    IF @TipoDeposito NOT IN ('EFECTIVO', 'CHEQUE', 'TRANSFERENCIA')
        THROW 50001, 'Tipo de deposito invalido.', 1;
    IF @TipoDeposito IN ('CHEQUE', 'TRANSFERENCIA') AND @NumeroReferencia IS NULL
        THROW 50001, 'Para cheque o transferencia el numero de referencia es obligatorio.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania)
        THROW 50003, 'La cuenta bancaria no existe.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania AND RTRIM(Estado) = 'A')
        THROW 50004, 'La cuenta bancaria esta inactiva.', 1;

    IF @NumeroReferencia IS NOT NULL
       AND EXISTS (SELECT 1 FROM dbo.IgDepositos
                    WHERE IdCuenta = @IdCuenta AND NumeroReferencia = @NumeroReferencia
                      AND Estado <> 'X' AND IdDeposito <> @IdDeposito)
        THROW 50002, 'Esa referencia ya fue registrada en un deposito de esta cuenta.', 1;

    IF @IdDeposito = 0
    BEGIN
        INSERT INTO dbo.IgDepositos (IdCompania, IdCuenta, FechaDeposito, Monto, TipoDeposito, NumeroReferencia,
                                     NumeroComprobante, Concepto, OrigenFondos, Beneficiario, Estado, Observacion, IdUsuario)
        VALUES (@IdCompania, @IdCuenta, @FechaDeposito, @Monto, @TipoDeposito, @NumeroReferencia,
                @NumeroComprobante, @Concepto, @OrigenFondos, @Beneficiario, 'P', @Observacion, @IdUsuario);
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
               OrigenFondos = @OrigenFondos, Beneficiario = @Beneficiario, Observacion = @Observacion
         WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;
        SELECT @IdDeposito AS IdDeposito;
    END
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

    DECLARE @Estado CHAR(1);
    SELECT @Estado = Estado FROM dbo.IgDepositos WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;
    IF @Estado IS NULL THROW 50003, 'El deposito no existe.', 1;
    IF @Estado <> 'P'  THROW 50004, 'Solo se pueden confirmar depositos pendientes.', 1;

    -- Fase 2: aqui se generara el IgMovimientosBancarios y se actualizara el balance de la cuenta
    UPDATE dbo.IgDepositos
       SET Estado = 'C', FechaConfirmacion = SYSDATETIME(), IdUsuario = ISNULL(@IdUsuario, IdUsuario)
     WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;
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

    DECLARE @Estado CHAR(1), @IdConciliacion BIGINT;
    SELECT @Estado = Estado, @IdConciliacion = IdConciliacion
      FROM dbo.IgDepositos WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;
    IF @Estado IS NULL THROW 50003, 'El deposito no existe.', 1;
    IF @Estado = 'X'   THROW 50004, 'El deposito ya esta anulado.', 1;
    IF @IdConciliacion IS NOT NULL THROW 50004, 'El deposito esta conciliado y no se puede anular.', 1;

    UPDATE dbo.IgDepositos SET Estado = 'X', Observacion = @Observacion
     WHERE IdDeposito = @IdDeposito AND IdCompania = @IdCompania;
END
GO

PRINT 'Fase 1 IG (Bancos, Cuentas, Depositos) completada.';
GO
