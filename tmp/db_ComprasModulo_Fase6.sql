-- ============================================================
-- FASE 6 - REPORTES DE COMPRAS E INVENTARIO
-- ============================================================

IF OBJECT_ID('sp_rpt_StockMinimo') IS NOT NULL DROP PROCEDURE sp_rpt_StockMinimo
GO
CREATE PROCEDURE sp_rpt_StockMinimo
    @IdCompania INT,
    @SoloVacios BIT = 0   -- 0: bajo minimo, 1: tambien stock=0
AS
BEGIN
    SELECT
        p.Codigo,
        p.Descripcion,
        ISNULL(c.Descripcion, '') AS DescCategoria,
        ISNULL(m.Descripcion, '') AS DescMarca,
        ISNULL(p.TipMedida, '')   AS TipMedida,
        p.StockMinimo,
        p.StockReorden,
        p.StockActual,
        CASE
            WHEN p.StockActual <= 0               THEN 'SIN STOCK'
            WHEN p.StockActual <= p.StockMinimo   THEN 'CRITICO'
            WHEN p.StockActual <= p.StockReorden  THEN 'REORDENAR'
        END AS Alerta
    FROM CM_Productos p
    LEFT JOIN CM_CategoriasProductos c ON c.IdCategoria = p.IdCategoria AND c.IdCompania = p.IdCompania
    LEFT JOIN CM_MarcasProductos     m ON m.IdMarca     = p.IdMarca     AND m.IdCompania = p.IdCompania
    WHERE p.IdCompania  = @IdCompania
      AND p.Estado      = 'A'
      AND p.StockActual <= p.StockReorden
    ORDER BY p.StockActual ASC, p.Descripcion
END
GO

IF OBJECT_ID('sp_rpt_ComprasSuplidor') IS NOT NULL DROP PROCEDURE sp_rpt_ComprasSuplidor
GO
CREATE PROCEDURE sp_rpt_ComprasSuplidor
    @IdCompania INT,
    @FecDesde   DATE,
    @FecHasta   DATE
AS
BEGIN
    SELECT
        r.IdSuplidor,
        ISNULL(s.Suplidor, 'SIN NOMBRE') AS Suplidor,
        COUNT(r.IdRecepcion)              AS NumRecepciones,
        SUM(r.SubTotal)                   AS SubTotal,
        SUM(r.TotalITBIS)                 AS TotalITBIS,
        SUM(r.Total)                      AS Total
    FROM CM_Recepciones r
    LEFT JOIN Suplidores s ON s.Id = r.IdSuplidor AND s.IdCompania = r.IdCompania
    WHERE r.IdCompania    = @IdCompania
      AND r.Estado        = 'CONFIRMADA'
      AND r.FecRecepcion BETWEEN @FecDesde AND @FecHasta
    GROUP BY r.IdSuplidor, s.Suplidor
    ORDER BY SUM(r.Total) DESC
END
GO

IF OBJECT_ID('sp_rpt_OrdenesCompra') IS NOT NULL DROP PROCEDURE sp_rpt_OrdenesCompra
GO
CREATE PROCEDURE sp_rpt_OrdenesCompra
    @IdCompania INT,
    @FecDesde   DATE,
    @FecHasta   DATE,
    @Estado     VARCHAR(20) = ''
AS
BEGIN
    SELECT
        o.NumOrden,
        CONVERT(VARCHAR(10), o.FecOrden, 103)         AS FecOrden,
        CONVERT(VARCHAR(10), o.FecVencimiento, 103)   AS FecVencimiento,
        ISNULL(s.Suplidor, '') AS Suplidor,
        o.SubTotal,
        o.TotalITBIS,
        o.Total,
        o.Estado
    FROM CM_OrdenesCompra o
    LEFT JOIN Suplidores s ON s.Id = o.IdSuplidor AND s.IdCompania = o.IdCompania
    WHERE o.IdCompania = @IdCompania
      AND o.FecOrden  BETWEEN @FecDesde AND @FecHasta
      AND (@Estado = '' OR o.Estado = @Estado)
    ORDER BY o.IdOrden DESC
END
GO

IF OBJECT_ID('sp_rpt_Recepciones') IS NOT NULL DROP PROCEDURE sp_rpt_Recepciones
GO
CREATE PROCEDURE sp_rpt_Recepciones
    @IdCompania INT,
    @FecDesde   DATE,
    @FecHasta   DATE
AS
BEGIN
    SELECT
        r.NumRecepcion,
        CONVERT(VARCHAR(10), r.FecRecepcion, 103) AS FecRecepcion,
        ISNULL(o.NumOrden, '') AS NumOrden,
        ISNULL(s.Suplidor, '') AS Suplidor,
        r.SubTotal,
        r.TotalITBIS,
        r.Total,
        r.Estado
    FROM CM_Recepciones r
    LEFT JOIN CM_OrdenesCompra o ON o.IdOrden = r.IdOrden
    LEFT JOIN Suplidores s ON s.Id = r.IdSuplidor AND s.IdCompania = r.IdCompania
    WHERE r.IdCompania   = @IdCompania
      AND r.FecRecepcion BETWEEN @FecDesde AND @FecHasta
    ORDER BY r.IdRecepcion DESC
END
GO
