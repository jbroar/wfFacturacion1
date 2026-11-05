-- ============================================================
-- FASE 5 - STOCK ACTUAL, KARDEX Y AJUSTE DE INVENTARIO
-- ============================================================

-- ============================================================
-- Stock Actual con indicador de alerta
-- ============================================================

IF OBJECT_ID('sp_StockActual_list') IS NOT NULL DROP PROCEDURE sp_StockActual_list
GO
CREATE PROCEDURE sp_StockActual_list
    @IdCompania INT
AS
BEGIN
    SELECT
        p.IdProducto,
        p.Codigo,
        p.Descripcion,
        ISNULL(c.Descripcion, '') AS DescCategoria,
        ISNULL(m.Descripcion, '') AS DescMarca,
        ISNULL(p.TipMedida, '')   AS TipMedida,
        p.PrecioVenta,
        p.StockMinimo,
        p.StockReorden,
        p.StockActual,
        CASE
            WHEN p.StockActual <= p.StockMinimo  THEN 'CRITICO'
            WHEN p.StockActual <= p.StockReorden THEN 'BAJO'
            ELSE 'OK'
        END AS Alerta,
        p.Estado
    FROM CM_Productos p
    LEFT JOIN CM_CategoriasProductos c ON c.IdCategoria = p.IdCategoria AND c.IdCompania = p.IdCompania
    LEFT JOIN CM_MarcasProductos     m ON m.IdMarca     = p.IdMarca     AND m.IdCompania = p.IdCompania
    WHERE p.IdCompania = @IdCompania AND p.Estado = 'A'
    ORDER BY
        CASE WHEN p.StockActual <= p.StockMinimo  THEN 1
             WHEN p.StockActual <= p.StockReorden THEN 2
             ELSE 3 END,
        p.Descripcion
END
GO

-- ============================================================
-- Kardex (movimientos con saldo acumulado)
-- ============================================================

IF OBJECT_ID('sp_Kardex_list') IS NOT NULL DROP PROCEDURE sp_Kardex_list
GO
CREATE PROCEDURE sp_Kardex_list
    @IdCompania INT,
    @IdProducto INT,
    @FecDesde   DATE = NULL,
    @FecHasta   DATE = NULL
AS
BEGIN
    SELECT
        m.IdMovimiento,
        CONVERT(VARCHAR(10), m.FecMovimiento, 103) AS FecMovimiento,
        m.Tipo,
        ISNULL(m.RefTipo,    '') AS RefTipo,
        ISNULL(m.Comentario, '') AS Comentario,
        CASE WHEN m.Tipo = 'ENTRADA' THEN m.Cantidad ELSE 0 END AS Entrada,
        CASE WHEN m.Tipo = 'SALIDA'  THEN m.Cantidad ELSE 0 END AS Salida,
        SUM(CASE WHEN m.Tipo = 'ENTRADA' THEN m.Cantidad ELSE -m.Cantidad END)
            OVER (ORDER BY m.IdMovimiento ROWS UNBOUNDED PRECEDING) AS Saldo,
        ISNULL(m.Usuario, '') AS Usuario
    FROM CM_MovimientosStock m
    WHERE m.IdCompania  = @IdCompania
      AND m.IdProducto  = @IdProducto
      AND (@FecDesde IS NULL OR CAST(m.FecMovimiento AS DATE) >= @FecDesde)
      AND (@FecHasta IS NULL OR CAST(m.FecMovimiento AS DATE) <= @FecHasta)
    ORDER BY m.IdMovimiento
END
GO

-- ============================================================
-- Ajuste de Inventario
-- ============================================================

IF OBJECT_ID('sp_AjusteInventario_insertar') IS NOT NULL DROP PROCEDURE sp_AjusteInventario_insertar
GO
CREATE PROCEDURE sp_AjusteInventario_insertar
    @pPrograma  VARCHAR(50),
    @pUsuario   VARCHAR(50),
    @IdCompania INT,
    @IdProducto INT,
    @TipoAjuste VARCHAR(10),   -- 'ENTRADA' o 'SALIDA'
    @Cantidad   DECIMAL(18,2),
    @Comentario VARCHAR(200)
AS
BEGIN
    IF @Cantidad <= 0
    BEGIN
        SELECT -1   -- cantidad invalida
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM CM_Productos WHERE IdProducto = @IdProducto AND IdCompania = @IdCompania)
    BEGIN
        SELECT -2   -- producto no encontrado
        RETURN
    END

    IF @TipoAjuste = 'SALIDA'
    BEGIN
        IF (SELECT StockActual FROM CM_Productos WHERE IdProducto = @IdProducto) < @Cantidad
        BEGIN
            SELECT -3   -- stock insuficiente
            RETURN
        END
    END

    UPDATE CM_Productos
    SET StockActual = CASE @TipoAjuste
                        WHEN 'ENTRADA' THEN StockActual + @Cantidad
                        ELSE                StockActual - @Cantidad
                      END,
        FechaUdt    = GETDATE()
    WHERE IdProducto = @IdProducto AND IdCompania = @IdCompania

    INSERT INTO CM_MovimientosStock
        (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, Usuario)
    VALUES
        (@IdCompania, @IdProducto, @TipoAjuste, @Cantidad, 'AJUSTE', NULL, @Comentario, GETDATE(), @pUsuario)

    SELECT 0
END
GO

IF OBJECT_ID('sp_AjusteInventario_list') IS NOT NULL DROP PROCEDURE sp_AjusteInventario_list
GO
CREATE PROCEDURE sp_AjusteInventario_list
    @IdCompania INT,
    @Filas      INT = 50
AS
BEGIN
    SELECT TOP (@Filas)
        m.IdMovimiento,
        CONVERT(VARCHAR(10), m.FecMovimiento, 103) AS FecMovimiento,
        p.Codigo,
        p.Descripcion AS Producto,
        m.Tipo,
        m.Cantidad,
        ISNULL(m.Comentario, '') AS Comentario,
        ISNULL(m.Usuario, '')    AS Usuario
    FROM CM_MovimientosStock m
    INNER JOIN CM_Productos p ON p.IdProducto = m.IdProducto
    WHERE m.IdCompania = @IdCompania
      AND m.RefTipo    = 'AJUSTE'
    ORDER BY m.IdMovimiento DESC
END
GO
