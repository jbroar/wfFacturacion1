-- ============================================================
-- FASE 4 - MODULO DE COMPRAS: Recepciones de Mercancía
-- ============================================================

-- ============================================================
-- TABLAS
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CM_Recepciones')
CREATE TABLE CM_Recepciones (
    IdRecepcion   INT IDENTITY(1,1) PRIMARY KEY,
    IdCompania    INT NOT NULL,
    NumRecepcion  VARCHAR(20) NOT NULL,
    IdOrden       INT NULL REFERENCES CM_OrdenesCompra(IdOrden),
    IdSuplidor    INT NOT NULL,
    FecRecepcion  DATE NOT NULL,
    Observacion   VARCHAR(500) NULL,
    SubTotal      DECIMAL(18,2) NOT NULL DEFAULT 0,
    TotalITBIS    DECIMAL(18,2) NOT NULL DEFAULT 0,
    Total         DECIMAL(18,2) NOT NULL DEFAULT 0,
    Estado        VARCHAR(20) NOT NULL DEFAULT 'PENDIENTE',
    Usuario       VARCHAR(50) NULL,
    Programa      VARCHAR(50) NULL,
    FechaUdt      DATETIME NULL DEFAULT GETDATE()
)
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CM_RecepcionesDetalle')
CREATE TABLE CM_RecepcionesDetalle (
    IdDetalle     INT IDENTITY(1,1) PRIMARY KEY,
    IdRecepcion   INT NOT NULL REFERENCES CM_Recepciones(IdRecepcion),
    IdProducto    INT NOT NULL REFERENCES CM_Productos(IdProducto),
    CantOrdenada  DECIMAL(18,2) NOT NULL DEFAULT 0,
    CantRecibida  DECIMAL(18,2) NOT NULL DEFAULT 0,
    PrecioUnit    DECIMAL(18,2) NOT NULL DEFAULT 0,
    PorcITBIS     DECIMAL(5,2)  NOT NULL DEFAULT 0,
    MontoITBIS    DECIMAL(18,2) NOT NULL DEFAULT 0,
    Subtotal      DECIMAL(18,2) NOT NULL DEFAULT 0
)
GO

-- ============================================================
-- STORED PROCEDURES - Órdenes aprobadas (para dropdown)
-- ============================================================

IF OBJECT_ID('sp_OrdenesCompra_listAprobadas') IS NOT NULL DROP PROCEDURE sp_OrdenesCompra_listAprobadas
GO
CREATE PROCEDURE sp_OrdenesCompra_listAprobadas
    @IdCompania INT
AS
BEGIN
    SELECT
        o.IdOrden,
        o.NumOrden + ' - ' + ISNULL(s.Suplidor, '') AS Descripcion,
        o.IdSuplidor
    FROM CM_OrdenesCompra o
    LEFT JOIN Suplidores s ON s.Id = o.IdSuplidor AND s.IdCompania = o.IdCompania
    WHERE o.IdCompania = @IdCompania AND o.Estado = 'APROBADA'
    ORDER BY o.IdOrden DESC
END
GO

-- ============================================================
-- STORED PROCEDURES - CM_Recepciones
-- ============================================================

IF OBJECT_ID('sp_Recepciones_list') IS NOT NULL DROP PROCEDURE sp_Recepciones_list
GO
CREATE PROCEDURE sp_Recepciones_list
    @IdCompania INT
AS
BEGIN
    SELECT
        r.IdRecepcion,
        r.NumRecepcion,
        r.FecRecepcion,
        r.IdOrden,
        ISNULL(o.NumOrden, '') AS NumOrden,
        r.IdSuplidor,
        ISNULL(s.Suplidor, '') AS Suplidor,
        r.SubTotal,
        r.TotalITBIS,
        r.Total,
        r.Estado,
        r.Observacion
    FROM CM_Recepciones r
    LEFT JOIN CM_OrdenesCompra o ON o.IdOrden = r.IdOrden
    LEFT JOIN Suplidores s ON s.Id = r.IdSuplidor AND s.IdCompania = r.IdCompania
    WHERE r.IdCompania = @IdCompania
    ORDER BY r.IdRecepcion DESC
END
GO

IF OBJECT_ID('sp_Recepciones_edit') IS NOT NULL DROP PROCEDURE sp_Recepciones_edit
GO
CREATE PROCEDURE sp_Recepciones_edit
    @IdCompania INT,
    @IdRecepcion INT
AS
BEGIN
    SELECT
        r.IdRecepcion,
        r.NumRecepcion,
        r.IdOrden,
        ISNULL(o.NumOrden, '') AS NumOrden,
        r.IdSuplidor,
        ISNULL(s.Suplidor, '') AS Suplidor,
        r.FecRecepcion,
        r.Observacion,
        r.SubTotal,
        r.TotalITBIS,
        r.Total,
        r.Estado
    FROM CM_Recepciones r
    LEFT JOIN CM_OrdenesCompra o ON o.IdOrden = r.IdOrden
    LEFT JOIN Suplidores s ON s.Id = r.IdSuplidor AND s.IdCompania = r.IdCompania
    WHERE r.IdCompania = @IdCompania AND r.IdRecepcion = @IdRecepcion
END
GO

IF OBJECT_ID('sp_Recepciones_exist') IS NOT NULL DROP PROCEDURE sp_Recepciones_exist
GO
CREATE PROCEDURE sp_Recepciones_exist
    @IdCompania INT,
    @IdRecepcion INT
AS
BEGIN
    SELECT COUNT(1) FROM CM_Recepciones
    WHERE IdCompania = @IdCompania AND IdRecepcion = @IdRecepcion
END
GO

IF OBJECT_ID('sp_Recepciones_insert') IS NOT NULL DROP PROCEDURE sp_Recepciones_insert
GO
CREATE PROCEDURE sp_Recepciones_insert
    @pPrograma     VARCHAR(50),
    @pUsuario      VARCHAR(50),
    @IdCompania    INT,
    @IdOrden       INT,
    @IdSuplidor    INT,
    @FecRecepcion  DATE,
    @Observacion   VARCHAR(500),
    @SubTotal      DECIMAL(18,2),
    @TotalITBIS    DECIMAL(18,2),
    @Total         DECIMAL(18,2)
AS
BEGIN
    DECLARE @IdRecepcion INT

    INSERT INTO CM_Recepciones
        (IdCompania, NumRecepcion, IdOrden, IdSuplidor, FecRecepcion,
         Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
    VALUES
        (@IdCompania, '', NULLIF(@IdOrden, 0), @IdSuplidor, @FecRecepcion,
         @Observacion, @SubTotal, @TotalITBIS, @Total,
         'PENDIENTE', @pUsuario, @pPrograma, GETDATE())

    SET @IdRecepcion = SCOPE_IDENTITY()

    UPDATE CM_Recepciones
    SET NumRecepcion = 'REC-' + RIGHT('000000' + CAST(@IdRecepcion AS VARCHAR), 6)
    WHERE IdRecepcion = @IdRecepcion

    SELECT @IdRecepcion
END
GO

IF OBJECT_ID('sp_Recepciones_update') IS NOT NULL DROP PROCEDURE sp_Recepciones_update
GO
CREATE PROCEDURE sp_Recepciones_update
    @pPrograma     VARCHAR(50),
    @pUsuario      VARCHAR(50),
    @IdCompania    INT,
    @IdRecepcion   INT,
    @IdSuplidor    INT,
    @FecRecepcion  DATE,
    @Observacion   VARCHAR(500),
    @SubTotal      DECIMAL(18,2),
    @TotalITBIS    DECIMAL(18,2),
    @Total         DECIMAL(18,2)
AS
BEGIN
    UPDATE CM_Recepciones
    SET IdSuplidor    = @IdSuplidor,
        FecRecepcion  = @FecRecepcion,
        Observacion   = @Observacion,
        SubTotal      = @SubTotal,
        TotalITBIS    = @TotalITBIS,
        Total         = @Total,
        Usuario       = @pUsuario,
        Programa      = @pPrograma,
        FechaUdt      = GETDATE()
    WHERE IdCompania = @IdCompania AND IdRecepcion = @IdRecepcion AND Estado = 'PENDIENTE'
    SELECT 0
END
GO

IF OBJECT_ID('sp_Recepciones_confirmar') IS NOT NULL DROP PROCEDURE sp_Recepciones_confirmar
GO
CREATE PROCEDURE sp_Recepciones_confirmar
    @IdCompania  INT,
    @IdRecepcion INT,
    @pUsuario    VARCHAR(50)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM CM_Recepciones
                   WHERE IdRecepcion = @IdRecepcion AND IdCompania = @IdCompania AND Estado = 'PENDIENTE')
    BEGIN
        SELECT -1
        RETURN
    END

    -- Actualizar stock de cada producto recibido
    UPDATE p
    SET p.StockActual = p.StockActual + d.CantRecibida,
        p.FechaUdt    = GETDATE()
    FROM CM_Productos p
    INNER JOIN CM_RecepcionesDetalle d ON d.IdProducto = p.IdProducto
    WHERE d.IdRecepcion = @IdRecepcion
      AND p.IdCompania  = @IdCompania
      AND d.CantRecibida > 0

    -- Registrar movimientos de entrada
    INSERT INTO CM_MovimientosStock
        (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, Usuario)
    SELECT
        @IdCompania,
        d.IdProducto,
        'ENTRADA',
        d.CantRecibida,
        'RECEPCION',
        @IdRecepcion,
        'Recepcion ' + r.NumRecepcion,
        GETDATE(),
        @pUsuario
    FROM CM_RecepcionesDetalle d
    INNER JOIN CM_Recepciones r ON r.IdRecepcion = d.IdRecepcion
    WHERE d.IdRecepcion  = @IdRecepcion
      AND d.CantRecibida > 0

    -- Confirmar recepcion
    UPDATE CM_Recepciones
    SET Estado   = 'CONFIRMADA',
        Usuario  = @pUsuario,
        FechaUdt = GETDATE()
    WHERE IdRecepcion = @IdRecepcion AND IdCompania = @IdCompania

    SELECT 0
END
GO

IF OBJECT_ID('sp_Recepciones_anular') IS NOT NULL DROP PROCEDURE sp_Recepciones_anular
GO
CREATE PROCEDURE sp_Recepciones_anular
    @IdCompania  INT,
    @IdRecepcion INT,
    @pUsuario    VARCHAR(50)
AS
BEGIN
    UPDATE CM_Recepciones
    SET Estado   = 'ANULADA',
        Usuario  = @pUsuario,
        FechaUdt = GETDATE()
    WHERE IdCompania  = @IdCompania
      AND IdRecepcion = @IdRecepcion
      AND Estado      = 'PENDIENTE'
END
GO

-- ============================================================
-- STORED PROCEDURES - CM_RecepcionesDetalle
-- ============================================================

IF OBJECT_ID('sp_RecepcionesDet_list') IS NOT NULL DROP PROCEDURE sp_RecepcionesDet_list
GO
CREATE PROCEDURE sp_RecepcionesDet_list
    @IdRecepcion INT
AS
BEGIN
    SELECT
        d.IdDetalle,
        d.IdRecepcion,
        d.IdProducto,
        p.Codigo,
        p.Descripcion,
        d.CantOrdenada,
        d.CantRecibida,
        d.PrecioUnit,
        d.PorcITBIS,
        d.MontoITBIS,
        d.Subtotal
    FROM CM_RecepcionesDetalle d
    INNER JOIN CM_Productos p ON p.IdProducto = d.IdProducto
    WHERE d.IdRecepcion = @IdRecepcion
    ORDER BY d.IdDetalle
END
GO

IF OBJECT_ID('sp_RecepcionesDet_delete') IS NOT NULL DROP PROCEDURE sp_RecepcionesDet_delete
GO
CREATE PROCEDURE sp_RecepcionesDet_delete
    @IdRecepcion INT
AS
BEGIN
    DELETE FROM CM_RecepcionesDetalle WHERE IdRecepcion = @IdRecepcion
END
GO

IF OBJECT_ID('sp_RecepcionesDet_insert') IS NOT NULL DROP PROCEDURE sp_RecepcionesDet_insert
GO
CREATE PROCEDURE sp_RecepcionesDet_insert
    @IdRecepcion  INT,
    @IdProducto   INT,
    @CantOrdenada DECIMAL(18,2),
    @CantRecibida DECIMAL(18,2),
    @PrecioUnit   DECIMAL(18,2),
    @PorcITBIS    DECIMAL(5,2),
    @MontoITBIS   DECIMAL(18,2),
    @Subtotal     DECIMAL(18,2)
AS
BEGIN
    INSERT INTO CM_RecepcionesDetalle
        (IdRecepcion, IdProducto, CantOrdenada, CantRecibida, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal)
    VALUES
        (@IdRecepcion, @IdProducto, @CantOrdenada, @CantRecibida, @PrecioUnit, @PorcITBIS, @MontoITBIS, @Subtotal)
END
GO
