-- ============================================================
-- FASE 3 - MODULO DE COMPRAS: Ordenes de Compra
-- ============================================================

-- ============================================================
-- TABLAS
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CM_OrdenesCompra')
CREATE TABLE CM_OrdenesCompra (
    IdOrden      INT IDENTITY(1,1) PRIMARY KEY,
    IdCompania   INT NOT NULL,
    NumOrden     VARCHAR(20) NOT NULL,
    IdSuplidor   INT NOT NULL,
    FecOrden     DATE NOT NULL,
    FecVencimiento DATE NULL,
    Observacion  VARCHAR(500) NULL,
    SubTotal     DECIMAL(18,2) NOT NULL DEFAULT 0,
    TotalITBIS   DECIMAL(18,2) NOT NULL DEFAULT 0,
    Total        DECIMAL(18,2) NOT NULL DEFAULT 0,
    Estado       VARCHAR(20) NOT NULL DEFAULT 'BORRADOR',
    Usuario      VARCHAR(50) NULL,
    Programa     VARCHAR(50) NULL,
    FechaUdt     DATETIME NULL DEFAULT GETDATE()
)
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CM_OrdenesCompraDetalle')
CREATE TABLE CM_OrdenesCompraDetalle (
    IdDetalle    INT IDENTITY(1,1) PRIMARY KEY,
    IdOrden      INT NOT NULL REFERENCES CM_OrdenesCompra(IdOrden),
    IdProducto   INT NOT NULL REFERENCES CM_Productos(IdProducto),
    Cantidad     DECIMAL(18,2) NOT NULL DEFAULT 0,
    PrecioUnit   DECIMAL(18,2) NOT NULL DEFAULT 0,
    PorcITBIS    DECIMAL(5,2)  NOT NULL DEFAULT 0,
    MontoITBIS   DECIMAL(18,2) NOT NULL DEFAULT 0,
    Subtotal     DECIMAL(18,2) NOT NULL DEFAULT 0
)
GO

-- ============================================================
-- STORED PROCEDURES - Suplidores (select para UserControl)
-- ============================================================

IF OBJECT_ID('sp_Suplidores_select') IS NOT NULL DROP PROCEDURE sp_Suplidores_select
GO
CREATE PROCEDURE sp_Suplidores_select
    @IdCompania INT
AS
BEGIN
    SELECT Id AS IdSuplidor, Suplidor AS Descripcion
    FROM Suplidores
    WHERE IdCompania = @IdCompania AND Estado = 'A'
    ORDER BY Suplidor
END
GO

-- ============================================================
-- STORED PROCEDURES - CM_OrdenesCompra
-- ============================================================

IF OBJECT_ID('sp_OrdenesCompra_list') IS NOT NULL DROP PROCEDURE sp_OrdenesCompra_list
GO
CREATE PROCEDURE sp_OrdenesCompra_list
    @IdCompania INT
AS
BEGIN
    SELECT
        o.IdOrden,
        o.NumOrden,
        o.FecOrden,
        o.IdSuplidor,
        ISNULL(s.Suplidor, '') AS Suplidor,
        ISNULL(s.Telefono, '') AS SuplidorTel,
        o.FecVencimiento,
        o.SubTotal,
        o.TotalITBIS,
        o.Total,
        o.Estado,
        o.Observacion
    FROM CM_OrdenesCompra o
    LEFT JOIN Suplidores s ON s.Id = o.IdSuplidor AND s.IdCompania = o.IdCompania
    WHERE o.IdCompania = @IdCompania
    ORDER BY o.IdOrden DESC
END
GO

IF OBJECT_ID('sp_OrdenesCompra_edit') IS NOT NULL DROP PROCEDURE sp_OrdenesCompra_edit
GO
CREATE PROCEDURE sp_OrdenesCompra_edit
    @IdCompania INT,
    @IdOrden INT
AS
BEGIN
    SELECT
        o.IdOrden,
        o.NumOrden,
        o.FecOrden,
        o.IdSuplidor,
        ISNULL(s.Suplidor, '') AS Suplidor,
        o.FecVencimiento,
        o.Observacion,
        o.SubTotal,
        o.TotalITBIS,
        o.Total,
        o.Estado
    FROM CM_OrdenesCompra o
    LEFT JOIN Suplidores s ON s.Id = o.IdSuplidor AND s.IdCompania = o.IdCompania
    WHERE o.IdCompania = @IdCompania AND o.IdOrden = @IdOrden
END
GO

IF OBJECT_ID('sp_OrdenesCompra_exist') IS NOT NULL DROP PROCEDURE sp_OrdenesCompra_exist
GO
CREATE PROCEDURE sp_OrdenesCompra_exist
    @IdCompania INT,
    @IdOrden INT
AS
BEGIN
    SELECT COUNT(1) FROM CM_OrdenesCompra
    WHERE IdCompania = @IdCompania AND IdOrden = @IdOrden
END
GO

IF OBJECT_ID('sp_OrdenesCompra_insert') IS NOT NULL DROP PROCEDURE sp_OrdenesCompra_insert
GO
CREATE PROCEDURE sp_OrdenesCompra_insert
    @pPrograma   VARCHAR(50),
    @pUsuario    VARCHAR(50),
    @IdCompania  INT,
    @IdSuplidor  INT,
    @FecOrden    DATE,
    @FecVencimiento DATE,
    @Observacion VARCHAR(500),
    @SubTotal    DECIMAL(18,2),
    @TotalITBIS  DECIMAL(18,2),
    @Total       DECIMAL(18,2)
AS
BEGIN
    DECLARE @IdOrden INT

    INSERT INTO CM_OrdenesCompra
        (IdCompania, NumOrden, IdSuplidor, FecOrden, FecVencimiento,
         Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
    VALUES
        (@IdCompania, '', @IdSuplidor, @FecOrden, NULLIF(@FecVencimiento, ''),
         @Observacion, @SubTotal, @TotalITBIS, @Total,
         'BORRADOR', @pUsuario, @pPrograma, GETDATE())

    SET @IdOrden = SCOPE_IDENTITY()

    -- Actualiza NumOrden con el ID generado
    UPDATE CM_OrdenesCompra
    SET NumOrden = 'OC-' + RIGHT('000000' + CAST(@IdOrden AS VARCHAR), 6)
    WHERE IdOrden = @IdOrden

    SELECT @IdOrden  -- retorna el nuevo IdOrden
END
GO

IF OBJECT_ID('sp_OrdenesCompra_update') IS NOT NULL DROP PROCEDURE sp_OrdenesCompra_update
GO
CREATE PROCEDURE sp_OrdenesCompra_update
    @pPrograma   VARCHAR(50),
    @pUsuario    VARCHAR(50),
    @IdCompania  INT,
    @IdOrden     INT,
    @IdSuplidor  INT,
    @FecOrden    DATE,
    @FecVencimiento DATE,
    @Observacion VARCHAR(500),
    @SubTotal    DECIMAL(18,2),
    @TotalITBIS  DECIMAL(18,2),
    @Total       DECIMAL(18,2)
AS
BEGIN
    UPDATE CM_OrdenesCompra
    SET IdSuplidor     = @IdSuplidor,
        FecOrden       = @FecOrden,
        FecVencimiento = NULLIF(@FecVencimiento, ''),
        Observacion    = @Observacion,
        SubTotal       = @SubTotal,
        TotalITBIS     = @TotalITBIS,
        Total          = @Total,
        Usuario        = @pUsuario,
        Programa       = @pPrograma,
        FechaUdt       = GETDATE()
    WHERE IdCompania = @IdCompania AND IdOrden = @IdOrden
    SELECT 0
END
GO

IF OBJECT_ID('sp_OrdenesCompra_aprobar') IS NOT NULL DROP PROCEDURE sp_OrdenesCompra_aprobar
GO
CREATE PROCEDURE sp_OrdenesCompra_aprobar
    @IdCompania INT,
    @IdOrden    INT,
    @pUsuario   VARCHAR(50)
AS
BEGIN
    UPDATE CM_OrdenesCompra
    SET Estado = 'APROBADA', Usuario = @pUsuario, FechaUdt = GETDATE()
    WHERE IdCompania = @IdCompania AND IdOrden = @IdOrden AND Estado = 'BORRADOR'
END
GO

IF OBJECT_ID('sp_OrdenesCompra_anular') IS NOT NULL DROP PROCEDURE sp_OrdenesCompra_anular
GO
CREATE PROCEDURE sp_OrdenesCompra_anular
    @IdCompania INT,
    @IdOrden    INT,
    @pUsuario   VARCHAR(50)
AS
BEGIN
    UPDATE CM_OrdenesCompra
    SET Estado = 'ANULADA', Usuario = @pUsuario, FechaUdt = GETDATE()
    WHERE IdCompania = @IdCompania AND IdOrden = @IdOrden AND Estado IN ('BORRADOR','APROBADA')
END
GO

-- ============================================================
-- STORED PROCEDURES - CM_OrdenesCompraDetalle
-- ============================================================

IF OBJECT_ID('sp_OrdenesCompraDet_list') IS NOT NULL DROP PROCEDURE sp_OrdenesCompraDet_list
GO
CREATE PROCEDURE sp_OrdenesCompraDet_list
    @IdOrden INT
AS
BEGIN
    SELECT
        d.IdDetalle,
        d.IdOrden,
        d.IdProducto,
        p.Codigo,
        p.Descripcion,
        d.Cantidad,
        d.PrecioUnit,
        d.PorcITBIS,
        d.MontoITBIS,
        d.Subtotal
    FROM CM_OrdenesCompraDetalle d
    INNER JOIN CM_Productos p ON p.IdProducto = d.IdProducto
    WHERE d.IdOrden = @IdOrden
    ORDER BY d.IdDetalle
END
GO

IF OBJECT_ID('sp_OrdenesCompraDet_delete') IS NOT NULL DROP PROCEDURE sp_OrdenesCompraDet_delete
GO
CREATE PROCEDURE sp_OrdenesCompraDet_delete
    @IdOrden INT
AS
BEGIN
    DELETE FROM CM_OrdenesCompraDetalle WHERE IdOrden = @IdOrden
END
GO

IF OBJECT_ID('sp_OrdenesCompraDet_insert') IS NOT NULL DROP PROCEDURE sp_OrdenesCompraDet_insert
GO
CREATE PROCEDURE sp_OrdenesCompraDet_insert
    @IdOrden    INT,
    @IdProducto INT,
    @Cantidad   DECIMAL(18,2),
    @PrecioUnit DECIMAL(18,2),
    @PorcITBIS  DECIMAL(5,2),
    @MontoITBIS DECIMAL(18,2),
    @Subtotal   DECIMAL(18,2)
AS
BEGIN
    INSERT INTO CM_OrdenesCompraDetalle
        (IdOrden, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal)
    VALUES
        (@IdOrden, @IdProducto, @Cantidad, @PrecioUnit, @PorcITBIS, @MontoITBIS, @Subtotal)
END
GO
