-- ============================================================
-- FASE 7 - VENTAS DE PRODUCTOS (con descuento de stock)
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CM_VentasProductos')
CREATE TABLE CM_VentasProductos (
    IdVenta      INT IDENTITY(1,1) PRIMARY KEY,
    IdCompania   INT NOT NULL,
    NumVenta     VARCHAR(20) NOT NULL,
    Cliente      VARCHAR(150) NOT NULL,
    FecVenta     DATE NOT NULL,
    Observacion  VARCHAR(500) NULL,
    SubTotal     DECIMAL(18,2) NOT NULL DEFAULT 0,
    TotalITBIS   DECIMAL(18,2) NOT NULL DEFAULT 0,
    Total        DECIMAL(18,2) NOT NULL DEFAULT 0,
    Estado       VARCHAR(20) NOT NULL DEFAULT 'PENDIENTE',
    Usuario      VARCHAR(50) NULL,
    Programa     VARCHAR(50) NULL,
    FechaUdt     DATETIME NULL DEFAULT GETDATE()
)
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CM_VentasProductosDetalle')
CREATE TABLE CM_VentasProductosDetalle (
    IdDetalle    INT IDENTITY(1,1) PRIMARY KEY,
    IdVenta      INT NOT NULL REFERENCES CM_VentasProductos(IdVenta),
    IdProducto   INT NOT NULL REFERENCES CM_Productos(IdProducto),
    Cantidad     DECIMAL(18,2) NOT NULL DEFAULT 0,
    PrecioUnit   DECIMAL(18,2) NOT NULL DEFAULT 0,
    PorcITBIS    DECIMAL(5,2)  NOT NULL DEFAULT 0,
    MontoITBIS   DECIMAL(18,2) NOT NULL DEFAULT 0,
    Subtotal     DECIMAL(18,2) NOT NULL DEFAULT 0
)
GO

-- ============================================================
-- STORED PROCEDURES - CM_VentasProductos
-- ============================================================

IF OBJECT_ID('sp_VentasProductos_list') IS NOT NULL DROP PROCEDURE sp_VentasProductos_list
GO
CREATE PROCEDURE sp_VentasProductos_list
    @IdCompania INT
AS
BEGIN
    SELECT
        v.IdVenta,
        v.NumVenta,
        v.Cliente,
        CONVERT(VARCHAR(10), v.FecVenta, 103) AS FecVenta,
        v.SubTotal,
        v.TotalITBIS,
        v.Total,
        v.Estado
    FROM CM_VentasProductos v
    WHERE v.IdCompania = @IdCompania
    ORDER BY v.IdVenta DESC
END
GO

IF OBJECT_ID('sp_VentasProductos_edit') IS NOT NULL DROP PROCEDURE sp_VentasProductos_edit
GO
CREATE PROCEDURE sp_VentasProductos_edit
    @IdCompania INT,
    @IdVenta    INT
AS
BEGIN
    SELECT
        v.IdVenta,
        v.NumVenta,
        v.Cliente,
        CONVERT(VARCHAR(10), v.FecVenta, 103) AS FecVenta,
        v.Observacion,
        v.SubTotal,
        v.TotalITBIS,
        v.Total,
        v.Estado
    FROM CM_VentasProductos v
    WHERE v.IdCompania = @IdCompania AND v.IdVenta = @IdVenta
END
GO

IF OBJECT_ID('sp_VentasProductos_exist') IS NOT NULL DROP PROCEDURE sp_VentasProductos_exist
GO
CREATE PROCEDURE sp_VentasProductos_exist
    @IdCompania INT,
    @IdVenta    INT
AS
BEGIN
    SELECT COUNT(1) FROM CM_VentasProductos
    WHERE IdCompania = @IdCompania AND IdVenta = @IdVenta
END
GO

IF OBJECT_ID('sp_VentasProductos_insert') IS NOT NULL DROP PROCEDURE sp_VentasProductos_insert
GO
CREATE PROCEDURE sp_VentasProductos_insert
    @pPrograma   VARCHAR(50),
    @pUsuario    VARCHAR(50),
    @IdCompania  INT,
    @Cliente     VARCHAR(150),
    @FecVenta    DATE,
    @Observacion VARCHAR(500),
    @SubTotal    DECIMAL(18,2),
    @TotalITBIS  DECIMAL(18,2),
    @Total       DECIMAL(18,2)
AS
BEGIN
    DECLARE @IdVenta INT

    INSERT INTO CM_VentasProductos
        (IdCompania, NumVenta, Cliente, FecVenta, Observacion,
         SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
    VALUES
        (@IdCompania, '', @Cliente, @FecVenta, @Observacion,
         @SubTotal, @TotalITBIS, @Total,
         'PENDIENTE', @pUsuario, @pPrograma, GETDATE())

    SET @IdVenta = SCOPE_IDENTITY()

    UPDATE CM_VentasProductos
    SET NumVenta = 'VEN-' + RIGHT('000000' + CAST(@IdVenta AS VARCHAR), 6)
    WHERE IdVenta = @IdVenta

    SELECT @IdVenta
END
GO

IF OBJECT_ID('sp_VentasProductos_update') IS NOT NULL DROP PROCEDURE sp_VentasProductos_update
GO
CREATE PROCEDURE sp_VentasProductos_update
    @pPrograma   VARCHAR(50),
    @pUsuario    VARCHAR(50),
    @IdCompania  INT,
    @IdVenta     INT,
    @Cliente     VARCHAR(150),
    @FecVenta    DATE,
    @Observacion VARCHAR(500),
    @SubTotal    DECIMAL(18,2),
    @TotalITBIS  DECIMAL(18,2),
    @Total       DECIMAL(18,2)
AS
BEGIN
    UPDATE CM_VentasProductos
    SET Cliente     = @Cliente,
        FecVenta    = @FecVenta,
        Observacion = @Observacion,
        SubTotal    = @SubTotal,
        TotalITBIS  = @TotalITBIS,
        Total       = @Total,
        Usuario     = @pUsuario,
        Programa    = @pPrograma,
        FechaUdt    = GETDATE()
    WHERE IdCompania = @IdCompania AND IdVenta = @IdVenta AND Estado = 'PENDIENTE'
    SELECT 0
END
GO

IF OBJECT_ID('sp_VentasProductos_confirmar') IS NOT NULL DROP PROCEDURE sp_VentasProductos_confirmar
GO
CREATE PROCEDURE sp_VentasProductos_confirmar
    @IdCompania INT,
    @IdVenta    INT,
    @pUsuario   VARCHAR(50)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM CM_VentasProductos
                   WHERE IdVenta = @IdVenta AND IdCompania = @IdCompania AND Estado = 'PENDIENTE')
    BEGIN
        SELECT -1   -- no en estado PENDIENTE
        RETURN
    END

    -- Verificar stock suficiente para todos los productos
    IF EXISTS (
        SELECT 1
        FROM CM_VentasProductosDetalle d
        INNER JOIN CM_Productos p ON p.IdProducto = d.IdProducto AND p.IdCompania = @IdCompania
        WHERE d.IdVenta = @IdVenta AND p.StockActual < d.Cantidad
    )
    BEGIN
        SELECT -2   -- stock insuficiente en uno o mas productos
        RETURN
    END

    -- Descontar stock
    UPDATE p
    SET p.StockActual = p.StockActual - d.Cantidad,
        p.FechaUdt    = GETDATE()
    FROM CM_Productos p
    INNER JOIN CM_VentasProductosDetalle d ON d.IdProducto = p.IdProducto
    WHERE d.IdVenta      = @IdVenta
      AND p.IdCompania   = @IdCompania

    -- Registrar salidas en movimientos
    INSERT INTO CM_MovimientosStock
        (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, Usuario)
    SELECT
        @IdCompania,
        d.IdProducto,
        'SALIDA',
        d.Cantidad,
        'VENTA',
        @IdVenta,
        'Venta ' + v.NumVenta + ' - ' + v.Cliente,
        GETDATE(),
        @pUsuario
    FROM CM_VentasProductosDetalle d
    INNER JOIN CM_VentasProductos v ON v.IdVenta = d.IdVenta
    WHERE d.IdVenta = @IdVenta

    -- Confirmar venta
    UPDATE CM_VentasProductos
    SET Estado   = 'CONFIRMADA',
        Usuario  = @pUsuario,
        FechaUdt = GETDATE()
    WHERE IdVenta = @IdVenta AND IdCompania = @IdCompania

    SELECT 0
END
GO

IF OBJECT_ID('sp_VentasProductos_anular') IS NOT NULL DROP PROCEDURE sp_VentasProductos_anular
GO
CREATE PROCEDURE sp_VentasProductos_anular
    @IdCompania INT,
    @IdVenta    INT,
    @pUsuario   VARCHAR(50)
AS
BEGIN
    UPDATE CM_VentasProductos
    SET Estado   = 'ANULADA',
        Usuario  = @pUsuario,
        FechaUdt = GETDATE()
    WHERE IdCompania = @IdCompania AND IdVenta = @IdVenta AND Estado = 'PENDIENTE'
END
GO

-- ============================================================
-- STORED PROCEDURES - CM_VentasProductosDetalle
-- ============================================================

IF OBJECT_ID('sp_VentasProductosDet_list') IS NOT NULL DROP PROCEDURE sp_VentasProductosDet_list
GO
CREATE PROCEDURE sp_VentasProductosDet_list
    @IdVenta INT
AS
BEGIN
    SELECT
        d.IdDetalle,
        d.IdVenta,
        d.IdProducto,
        p.Codigo,
        p.Descripcion,
        d.Cantidad,
        d.PrecioUnit,
        d.PorcITBIS,
        d.MontoITBIS,
        d.Subtotal,
        p.StockActual
    FROM CM_VentasProductosDetalle d
    INNER JOIN CM_Productos p ON p.IdProducto = d.IdProducto
    WHERE d.IdVenta = @IdVenta
    ORDER BY d.IdDetalle
END
GO

IF OBJECT_ID('sp_VentasProductosDet_delete') IS NOT NULL DROP PROCEDURE sp_VentasProductosDet_delete
GO
CREATE PROCEDURE sp_VentasProductosDet_delete
    @IdVenta INT
AS
BEGIN
    DELETE FROM CM_VentasProductosDetalle WHERE IdVenta = @IdVenta
END
GO

IF OBJECT_ID('sp_VentasProductosDet_insert') IS NOT NULL DROP PROCEDURE sp_VentasProductosDet_insert
GO
CREATE PROCEDURE sp_VentasProductosDet_insert
    @IdVenta    INT,
    @IdProducto INT,
    @Cantidad   DECIMAL(18,2),
    @PrecioUnit DECIMAL(18,2),
    @PorcITBIS  DECIMAL(5,2),
    @MontoITBIS DECIMAL(18,2),
    @Subtotal   DECIMAL(18,2)
AS
BEGIN
    INSERT INTO CM_VentasProductosDetalle
        (IdVenta, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal)
    VALUES
        (@IdVenta, @IdProducto, @Cantidad, @PrecioUnit, @PorcITBIS, @MontoITBIS, @Subtotal)
END
GO
