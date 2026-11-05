-- ============================================================
-- FASE 1 - MODULO DE COMPRAS: Tablas y Stored Procedures
-- Ejecutar en la base de datos de la companía
-- ============================================================

-- ============================================================
-- TABLAS
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CM_CategoriasProductos')
CREATE TABLE CM_CategoriasProductos (
    IdCategoria  INT IDENTITY(1,1) PRIMARY KEY,
    IdCompania   INT NOT NULL,
    Descripcion  VARCHAR(100) NOT NULL,
    Estado       CHAR(1) NOT NULL DEFAULT 'A'
)
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CM_MarcasProductos')
CREATE TABLE CM_MarcasProductos (
    IdMarca      INT IDENTITY(1,1) PRIMARY KEY,
    IdCompania   INT NOT NULL,
    Descripcion  VARCHAR(100) NOT NULL,
    Estado       CHAR(1) NOT NULL DEFAULT 'A'
)
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CM_Productos')
CREATE TABLE CM_Productos (
    IdProducto   INT IDENTITY(1,1) PRIMARY KEY,
    IdCompania   INT NOT NULL,
    Codigo       VARCHAR(30) NOT NULL,
    Descripcion  VARCHAR(150) NOT NULL,
    IdCategoria  INT NULL REFERENCES CM_CategoriasProductos(IdCategoria),
    IdMarca      INT NULL REFERENCES CM_MarcasProductos(IdMarca),
    TipMedida    VARCHAR(10) NULL,
    PrecioCompra DECIMAL(18,2) NOT NULL DEFAULT 0,
    PrecioVenta  DECIMAL(18,2) NOT NULL DEFAULT 0,
    ITBIS        DECIMAL(5,2) NOT NULL DEFAULT 18,
    StockMinimo  DECIMAL(18,2) NOT NULL DEFAULT 0,
    StockReorden DECIMAL(18,2) NOT NULL DEFAULT 0,
    StockActual  DECIMAL(18,2) NOT NULL DEFAULT 0,
    Estado       CHAR(1) NOT NULL DEFAULT 'A',
    Usuario      VARCHAR(50) NULL,
    Programa     VARCHAR(50) NULL,
    FechaUdt     DATETIME NULL DEFAULT GETDATE(),
    CONSTRAINT UQ_Productos_Codigo UNIQUE (IdCompania, Codigo)
)
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CM_MovimientosStock')
CREATE TABLE CM_MovimientosStock (
    IdMovimiento  INT IDENTITY(1,1) PRIMARY KEY,
    IdCompania    INT NOT NULL,
    IdProducto    INT NOT NULL REFERENCES CM_Productos(IdProducto),
    Tipo          VARCHAR(20) NOT NULL, -- ENTRADA / SALIDA / AJUSTE
    Cantidad      DECIMAL(18,2) NOT NULL,
    RefTipo       VARCHAR(30) NULL,     -- RECEPCION / FACTURA / AJUSTE
    RefId         INT NULL,
    Comentario    VARCHAR(200) NULL,
    FecMovimiento DATETIME NOT NULL DEFAULT GETDATE(),
    IdUsuario     INT NULL,
    Usuario       VARCHAR(50) NULL
)
GO

-- ============================================================
-- STORED PROCEDURES - CM_CategoriasProductos
-- ============================================================

IF OBJECT_ID('sp_CatProductos_list') IS NOT NULL DROP PROCEDURE sp_CatProductos_list
GO
CREATE PROCEDURE sp_CatProductos_list
    @IdCompania INT
AS
BEGIN
    SELECT
        c.IdCategoria,
        c.Descripcion,
        c.Estado,
        CASE c.Estado WHEN 'A' THEN 'ACTIVO' WHEN 'I' THEN 'INACTIVO' ELSE c.Estado END AS DescEstado
    FROM CM_CategoriasProductos c
    WHERE c.IdCompania = @IdCompania
    ORDER BY c.Descripcion
END
GO

IF OBJECT_ID('sp_CatProductos_edit') IS NOT NULL DROP PROCEDURE sp_CatProductos_edit
GO
CREATE PROCEDURE sp_CatProductos_edit
    @IdCompania INT,
    @IdCategoria INT
AS
BEGIN
    SELECT
        c.IdCategoria,
        c.Descripcion,
        c.Estado,
        CASE c.Estado WHEN 'A' THEN 'ACTIVO' WHEN 'I' THEN 'INACTIVO' ELSE c.Estado END AS DescEstado
    FROM CM_CategoriasProductos c
    WHERE c.IdCompania = @IdCompania AND c.IdCategoria = @IdCategoria
END
GO

IF OBJECT_ID('sp_CatProductos_exist') IS NOT NULL DROP PROCEDURE sp_CatProductos_exist
GO
CREATE PROCEDURE sp_CatProductos_exist
    @IdCompania INT,
    @IdCategoria INT
AS
BEGIN
    SELECT COUNT(1) FROM CM_CategoriasProductos
    WHERE IdCompania = @IdCompania AND IdCategoria = @IdCategoria
END
GO

IF OBJECT_ID('sp_CatProductos_insert') IS NOT NULL DROP PROCEDURE sp_CatProductos_insert
GO
CREATE PROCEDURE sp_CatProductos_insert
    @IdCompania INT,
    @Descripcion VARCHAR(100),
    @Estado CHAR(1)
AS
BEGIN
    INSERT INTO CM_CategoriasProductos (IdCompania, Descripcion, Estado)
    VALUES (@IdCompania, @Descripcion, @Estado)
    SELECT 0
END
GO

IF OBJECT_ID('sp_CatProductos_update') IS NOT NULL DROP PROCEDURE sp_CatProductos_update
GO
CREATE PROCEDURE sp_CatProductos_update
    @IdCompania INT,
    @IdCategoria INT,
    @Descripcion VARCHAR(100),
    @Estado CHAR(1)
AS
BEGIN
    UPDATE CM_CategoriasProductos
    SET Descripcion = @Descripcion, Estado = @Estado
    WHERE IdCompania = @IdCompania AND IdCategoria = @IdCategoria
    SELECT 0
END
GO

IF OBJECT_ID('sp_CatProductos_est') IS NOT NULL DROP PROCEDURE sp_CatProductos_est
GO
CREATE PROCEDURE sp_CatProductos_est
    @IdCompania INT,
    @IdCategoria INT,
    @Estado CHAR(1)
AS
BEGIN
    UPDATE CM_CategoriasProductos
    SET Estado = @Estado
    WHERE IdCompania = @IdCompania AND IdCategoria = @IdCategoria
END
GO

-- ============================================================
-- STORED PROCEDURES - CM_MarcasProductos
-- ============================================================

IF OBJECT_ID('sp_MarcasProductos_list') IS NOT NULL DROP PROCEDURE sp_MarcasProductos_list
GO
CREATE PROCEDURE sp_MarcasProductos_list
    @IdCompania INT
AS
BEGIN
    SELECT
        m.IdMarca,
        m.Descripcion,
        m.Estado,
        CASE m.Estado WHEN 'A' THEN 'ACTIVO' WHEN 'I' THEN 'INACTIVO' ELSE m.Estado END AS DescEstado
    FROM CM_MarcasProductos m
    WHERE m.IdCompania = @IdCompania
    ORDER BY m.Descripcion
END
GO

IF OBJECT_ID('sp_MarcasProductos_edit') IS NOT NULL DROP PROCEDURE sp_MarcasProductos_edit
GO
CREATE PROCEDURE sp_MarcasProductos_edit
    @IdCompania INT,
    @IdMarca INT
AS
BEGIN
    SELECT
        m.IdMarca,
        m.Descripcion,
        m.Estado,
        CASE m.Estado WHEN 'A' THEN 'ACTIVO' WHEN 'I' THEN 'INACTIVO' ELSE m.Estado END AS DescEstado
    FROM CM_MarcasProductos m
    WHERE m.IdCompania = @IdCompania AND m.IdMarca = @IdMarca
END
GO

IF OBJECT_ID('sp_MarcasProductos_exist') IS NOT NULL DROP PROCEDURE sp_MarcasProductos_exist
GO
CREATE PROCEDURE sp_MarcasProductos_exist
    @IdCompania INT,
    @IdMarca INT
AS
BEGIN
    SELECT COUNT(1) FROM CM_MarcasProductos
    WHERE IdCompania = @IdCompania AND IdMarca = @IdMarca
END
GO

IF OBJECT_ID('sp_MarcasProductos_insert') IS NOT NULL DROP PROCEDURE sp_MarcasProductos_insert
GO
CREATE PROCEDURE sp_MarcasProductos_insert
    @IdCompania INT,
    @Descripcion VARCHAR(100),
    @Estado CHAR(1)
AS
BEGIN
    INSERT INTO CM_MarcasProductos (IdCompania, Descripcion, Estado)
    VALUES (@IdCompania, @Descripcion, @Estado)
    SELECT 0
END
GO

IF OBJECT_ID('sp_MarcasProductos_update') IS NOT NULL DROP PROCEDURE sp_MarcasProductos_update
GO
CREATE PROCEDURE sp_MarcasProductos_update
    @IdCompania INT,
    @IdMarca INT,
    @Descripcion VARCHAR(100),
    @Estado CHAR(1)
AS
BEGIN
    UPDATE CM_MarcasProductos
    SET Descripcion = @Descripcion, Estado = @Estado
    WHERE IdCompania = @IdCompania AND IdMarca = @IdMarca
    SELECT 0
END
GO

IF OBJECT_ID('sp_MarcasProductos_est') IS NOT NULL DROP PROCEDURE sp_MarcasProductos_est
GO
CREATE PROCEDURE sp_MarcasProductos_est
    @IdCompania INT,
    @IdMarca INT,
    @Estado CHAR(1)
AS
BEGIN
    UPDATE CM_MarcasProductos
    SET Estado = @Estado
    WHERE IdCompania = @IdCompania AND IdMarca = @IdMarca
END
GO

-- ============================================================
-- STORED PROCEDURES - CM_Productos
-- ============================================================

IF OBJECT_ID('sp_Productos_list') IS NOT NULL DROP PROCEDURE sp_Productos_list
GO
CREATE PROCEDURE sp_Productos_list
    @IdCompania INT
AS
BEGIN
    SELECT
        p.IdProducto,
        p.Codigo,
        p.Descripcion,
        p.IdCategoria,
        ISNULL(c.Descripcion, '') AS DescCategoria,
        p.IdMarca,
        ISNULL(m.Descripcion, '') AS DescMarca,
        p.TipMedida,
        p.PrecioCompra,
        p.PrecioVenta,
        p.ITBIS,
        p.StockMinimo,
        p.StockReorden,
        p.StockActual,
        p.Estado,
        CASE p.Estado WHEN 'A' THEN 'ACTIVO' WHEN 'I' THEN 'INACTIVO' ELSE p.Estado END AS DescEstado
    FROM CM_Productos p
    LEFT JOIN CM_CategoriasProductos c ON c.IdCategoria = p.IdCategoria AND c.IdCompania = p.IdCompania
    LEFT JOIN CM_MarcasProductos m ON m.IdMarca = p.IdMarca AND m.IdCompania = p.IdCompania
    WHERE p.IdCompania = @IdCompania
    ORDER BY p.Descripcion
END
GO

IF OBJECT_ID('sp_Productos_edit') IS NOT NULL DROP PROCEDURE sp_Productos_edit
GO
CREATE PROCEDURE sp_Productos_edit
    @IdCompania INT,
    @IdProducto INT
AS
BEGIN
    SELECT
        p.IdProducto,
        p.Codigo,
        p.Descripcion,
        p.IdCategoria,
        ISNULL(c.Descripcion, '') AS DescCategoria,
        p.IdMarca,
        ISNULL(m.Descripcion, '') AS DescMarca,
        p.TipMedida,
        p.PrecioCompra,
        p.PrecioVenta,
        p.ITBIS,
        p.StockMinimo,
        p.StockReorden,
        p.StockActual,
        p.Estado,
        CASE p.Estado WHEN 'A' THEN 'ACTIVO' WHEN 'I' THEN 'INACTIVO' ELSE p.Estado END AS DescEstado
    FROM CM_Productos p
    LEFT JOIN CM_CategoriasProductos c ON c.IdCategoria = p.IdCategoria AND c.IdCompania = p.IdCompania
    LEFT JOIN CM_MarcasProductos m ON m.IdMarca = p.IdMarca AND m.IdCompania = p.IdCompania
    WHERE p.IdCompania = @IdCompania AND p.IdProducto = @IdProducto
END
GO

IF OBJECT_ID('sp_Productos_exist') IS NOT NULL DROP PROCEDURE sp_Productos_exist
GO
CREATE PROCEDURE sp_Productos_exist
    @IdCompania INT,
    @IdProducto INT
AS
BEGIN
    SELECT COUNT(1) FROM CM_Productos
    WHERE IdCompania = @IdCompania AND IdProducto = @IdProducto
END
GO

IF OBJECT_ID('sp_Productos_insert') IS NOT NULL DROP PROCEDURE sp_Productos_insert
GO
CREATE PROCEDURE sp_Productos_insert
    @pPrograma  VARCHAR(50),
    @pUsuario   VARCHAR(50),
    @IdCompania INT,
    @Codigo     VARCHAR(30),
    @Descripcion VARCHAR(150),
    @IdCategoria INT,
    @IdMarca    INT,
    @TipMedida  VARCHAR(10),
    @PrecioCompra DECIMAL(18,2),
    @PrecioVenta  DECIMAL(18,2),
    @ITBIS        DECIMAL(5,2),
    @StockMinimo  DECIMAL(18,2),
    @StockReorden DECIMAL(18,2),
    @Estado     CHAR(1)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM CM_Productos WHERE IdCompania = @IdCompania AND Codigo = @Codigo)
    BEGIN
        SELECT -1  -- codigo duplicado
        RETURN
    END
    INSERT INTO CM_Productos
        (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida,
         PrecioCompra, PrecioVenta, ITBIS, StockMinimo, StockReorden, StockActual,
         Estado, Usuario, Programa, FechaUdt)
    VALUES
        (@IdCompania, @Codigo, @Descripcion,
         NULLIF(@IdCategoria, 0), NULLIF(@IdMarca, 0), NULLIF(@TipMedida, ''),
         @PrecioCompra, @PrecioVenta, @ITBIS, @StockMinimo, @StockReorden, 0,
         @Estado, @pUsuario, @pPrograma, GETDATE())
    SELECT 0
END
GO

IF OBJECT_ID('sp_Productos_update') IS NOT NULL DROP PROCEDURE sp_Productos_update
GO
CREATE PROCEDURE sp_Productos_update
    @pPrograma  VARCHAR(50),
    @pUsuario   VARCHAR(50),
    @IdCompania INT,
    @IdProducto INT,
    @Codigo     VARCHAR(30),
    @Descripcion VARCHAR(150),
    @IdCategoria INT,
    @IdMarca    INT,
    @TipMedida  VARCHAR(10),
    @PrecioCompra DECIMAL(18,2),
    @PrecioVenta  DECIMAL(18,2),
    @ITBIS        DECIMAL(5,2),
    @StockMinimo  DECIMAL(18,2),
    @StockReorden DECIMAL(18,2),
    @Estado     CHAR(1)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM CM_Productos
               WHERE IdCompania = @IdCompania AND Codigo = @Codigo AND IdProducto <> @IdProducto)
    BEGIN
        SELECT -1  -- codigo duplicado en otro producto
        RETURN
    END
    UPDATE CM_Productos
    SET Codigo       = @Codigo,
        Descripcion  = @Descripcion,
        IdCategoria  = NULLIF(@IdCategoria, 0),
        IdMarca      = NULLIF(@IdMarca, 0),
        TipMedida    = NULLIF(@TipMedida, ''),
        PrecioCompra = @PrecioCompra,
        PrecioVenta  = @PrecioVenta,
        ITBIS        = @ITBIS,
        StockMinimo  = @StockMinimo,
        StockReorden = @StockReorden,
        Estado       = @Estado,
        Usuario      = @pUsuario,
        Programa     = @pPrograma,
        FechaUdt     = GETDATE()
    WHERE IdCompania = @IdCompania AND IdProducto = @IdProducto
    SELECT 0
END
GO

IF OBJECT_ID('sp_Productos_est') IS NOT NULL DROP PROCEDURE sp_Productos_est
GO
CREATE PROCEDURE sp_Productos_est
    @IdCompania INT,
    @IdProducto INT,
    @Estado CHAR(1)
AS
BEGIN
    UPDATE CM_Productos
    SET Estado = @Estado
    WHERE IdCompania = @IdCompania AND IdProducto = @IdProducto
END
GO

-- SP para UserControl: lista productos activos
IF OBJECT_ID('sp_Productos_select') IS NOT NULL DROP PROCEDURE sp_Productos_select
GO
CREATE PROCEDURE sp_Productos_select
    @IdCompania INT
AS
BEGIN
    SELECT IdProducto,
           Codigo + ' - ' + Descripcion AS Descripcion
    FROM CM_Productos
    WHERE IdCompania = @IdCompania AND Estado = 'A'
    ORDER BY Descripcion
END
GO

-- SP lista de categorias activas (para UserControl)
IF OBJECT_ID('sp_CatProductos_select') IS NOT NULL DROP PROCEDURE sp_CatProductos_select
GO
CREATE PROCEDURE sp_CatProductos_select
    @IdCompania INT
AS
BEGIN
    SELECT IdCategoria, Descripcion
    FROM CM_CategoriasProductos
    WHERE IdCompania = @IdCompania AND Estado = 'A'
    ORDER BY Descripcion
END
GO

-- SP lista de marcas activas (para UserControl)
IF OBJECT_ID('sp_MarcasProductos_select') IS NOT NULL DROP PROCEDURE sp_MarcasProductos_select
GO
CREATE PROCEDURE sp_MarcasProductos_select
    @IdCompania INT
AS
BEGIN
    SELECT IdMarca, Descripcion
    FROM CM_MarcasProductos
    WHERE IdCompania = @IdCompania AND Estado = 'A'
    ORDER BY Descripcion
END
GO
