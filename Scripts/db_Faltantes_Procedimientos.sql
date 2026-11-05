/*
 Procedimientos que el codigo de wfFacturacion invoca y que no existian en dbAsodumiha3.
 Detectados con la revision estatica (ver Scripts/Depuracion_BD_y_Archivos.md y el analisis de paginas).
 Los contratos (parametros y columnas) se dedujeron de las llamadas en las paginas y de los DTO de
 App_Code/ModelosFacturacion.vb. Script idempotente (CREATE OR ALTER).

 Modulo Compras (CM):  sp_OrdenesCompra_list / _edit / _listAprobadas, sp_Recepciones_list / _edit,
                       sp_rpt_OrdenesCompra, sp_rpt_ComprasSuplidor
 Compras por ficha:    sp_ComprasDetalle_list
 Maestros:             sp_Codigos_Exist, sp_Estados_Exist, sp_MEstados_Exist / _Insert / _update
 Facturacion:          Busca_TipoFacturaId
 Cuadre mensual:       spRpt_CuadreRodajesMes (Rodajes y Controles)

 Nota: sp_ComprasDetalle_insert solo aparece en codigo comentado (fc_Facturas_Compras), no se crea.
*/
SET NOCOUNT ON;
GO

-- ============================================================================
-- Ordenes de compra
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_OrdenesCompra_list
    @IdCompania INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.IdOrden, o.NumOrden, o.FecOrden, o.IdSuplidor,
           ISNULL(s.nombreCompania, N'') AS Suplidor,
           ISNULL(s.Telefono, N'')       AS SuplidorTel,
           o.FecVencimiento, o.SubTotal, o.TotalITBIS, o.Total, o.Estado,
           ISNULL(o.Observacion, '')     AS Observacion
      FROM dbo.CM_OrdenesCompra o
      LEFT JOIN dbo.Suplidores s ON s.Id = o.IdSuplidor
     WHERE o.IdCompania = @IdCompania
     ORDER BY o.IdOrden DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_OrdenesCompra_edit
    @IdCompania INT,
    @IdOrden    INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Las fechas salen como texto ISO (yyyy-MM-dd) porque el DTO las espera como String y la pagina las convierte con CDate
    SELECT o.IdOrden, o.NumOrden,
           CONVERT(VARCHAR(10), o.FecOrden, 120)               AS FecOrden,
           o.IdSuplidor,
           ISNULL(s.nombreCompania, N'')                       AS Suplidor,
           ISNULL(CONVERT(VARCHAR(10), o.FecVencimiento, 120), '') AS FecVencimiento,
           ISNULL(o.Observacion, '')                           AS Observacion,
           o.SubTotal, o.TotalITBIS, o.Total, o.Estado
      FROM dbo.CM_OrdenesCompra o
      LEFT JOIN dbo.Suplidores s ON s.Id = o.IdSuplidor
     WHERE o.IdCompania = @IdCompania AND o.IdOrden = @IdOrden;
END
GO

-- Ordenes APROBADAS que todavia no tienen una recepcion activa (para el combo de cm_Recepciones)
CREATE OR ALTER PROCEDURE dbo.sp_OrdenesCompra_listAprobadas
    @IdCompania INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.IdOrden,
           o.NumOrden + N' - ' + ISNULL(s.nombreCompania, N'') + N' (' + CONVERT(NVARCHAR(30), CAST(o.Total AS MONEY), 1) + N')' AS Descripcion,
           o.IdSuplidor
      FROM dbo.CM_OrdenesCompra o
      LEFT JOIN dbo.Suplidores s ON s.Id = o.IdSuplidor
     WHERE o.IdCompania = @IdCompania
       AND o.Estado = 'APROBADA'
       AND NOT EXISTS (SELECT 1 FROM dbo.CM_Recepciones r
                        WHERE r.IdCompania = o.IdCompania AND r.IdOrden = o.IdOrden AND r.Estado <> 'ANULADA')
     ORDER BY o.IdOrden DESC;
END
GO

-- ============================================================================
-- Recepciones
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Recepciones_list
    @IdCompania INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.IdRecepcion, r.NumRecepcion,
           CONVERT(VARCHAR(10), r.FecRecepcion, 120) AS FecRecepcion,
           ISNULL(r.IdOrden, 0)                      AS IdOrden,
           ISNULL(o.NumOrden, '')                    AS NumOrden,
           r.IdSuplidor,
           ISNULL(s.nombreCompania, N'')             AS Suplidor,
           r.SubTotal, r.TotalITBIS, r.Total, r.Estado,
           ISNULL(r.Observacion, '')                 AS Observacion
      FROM dbo.CM_Recepciones r
      LEFT JOIN dbo.CM_OrdenesCompra o ON o.IdOrden = r.IdOrden AND o.IdCompania = r.IdCompania
      LEFT JOIN dbo.Suplidores s       ON s.Id = r.IdSuplidor
     WHERE r.IdCompania = @IdCompania
     ORDER BY r.IdRecepcion DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Recepciones_edit
    @IdCompania  INT,
    @IdRecepcion INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.IdRecepcion, r.NumRecepcion,
           ISNULL(r.IdOrden, 0)                      AS IdOrden,
           ISNULL(o.NumOrden, '')                    AS NumOrden,
           r.IdSuplidor,
           ISNULL(s.nombreCompania, N'')             AS Suplidor,
           CONVERT(VARCHAR(10), r.FecRecepcion, 120) AS FecRecepcion,
           ISNULL(r.Observacion, '')                 AS Observacion,
           r.SubTotal, r.TotalITBIS, r.Total, r.Estado
      FROM dbo.CM_Recepciones r
      LEFT JOIN dbo.CM_OrdenesCompra o ON o.IdOrden = r.IdOrden AND o.IdCompania = r.IdCompania
      LEFT JOIN dbo.Suplidores s       ON s.Id = r.IdSuplidor
     WHERE r.IdCompania = @IdCompania AND r.IdRecepcion = @IdRecepcion;
END
GO

-- ============================================================================
-- Reportes de compras
-- ============================================================================
-- @Estado vacio = todos. Las fechas salen como dd/MM/yyyy porque la pagina las muestra tal cual.
CREATE OR ALTER PROCEDURE dbo.sp_rpt_OrdenesCompra
    @IdCompania INT,
    @FecDesde   DATE,
    @FecHasta   DATE,
    @Estado     VARCHAR(20) = ''
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.NumOrden,
           CONVERT(VARCHAR(10), o.FecOrden, 103)                          AS FecOrden,
           ISNULL(CONVERT(VARCHAR(10), o.FecVencimiento, 103), '')        AS FecVencimiento,
           ISNULL(s.nombreCompania, N'')                                  AS Suplidor,
           o.SubTotal, o.TotalITBIS, o.Total, o.Estado
      FROM dbo.CM_OrdenesCompra o
      LEFT JOIN dbo.Suplidores s ON s.Id = o.IdSuplidor
     WHERE o.IdCompania = @IdCompania
       AND o.FecOrden BETWEEN @FecDesde AND @FecHasta
       AND (ISNULL(@Estado, '') = '' OR o.Estado = @Estado)
     ORDER BY o.FecOrden, o.IdOrden;
END
GO

-- Compras (recepciones) por suplidor en el periodo. Se excluyen las ANULADAS y las PENDIENTES (aun no entran al inventario).
CREATE OR ALTER PROCEDURE dbo.sp_rpt_ComprasSuplidor
    @IdCompania INT,
    @FecDesde   DATE,
    @FecHasta   DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.IdSuplidor,
           ISNULL(s.nombreCompania, N'')  AS Suplidor,
           COUNT(*)                       AS NumRecepciones,
           SUM(r.SubTotal)                AS SubTotal,
           SUM(r.TotalITBIS)              AS TotalITBIS,
           SUM(r.Total)                   AS Total
      FROM dbo.CM_Recepciones r
      LEFT JOIN dbo.Suplidores s ON s.Id = r.IdSuplidor
     WHERE r.IdCompania = @IdCompania
       AND r.FecRecepcion BETWEEN @FecDesde AND @FecHasta
       AND r.Estado NOT IN ('ANULADA', 'PENDIENTE')
     GROUP BY r.IdSuplidor, s.nombreCompania
     ORDER BY Total DESC;
END
GO

-- ============================================================================
-- Compras por ficha (pantalla vieja fc_Facturas_Compras): detalle de una compra
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_ComprasDetalle_list
    @IdCompania INT,
    @IdCompra   INT,
    @FecCompra  DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.Id, d.IdCompra, d.IdParte,
           ISNULL(p.Descripcion, N'')   AS Descripcion,
           ISNULL(d.Cantidad, 0)        AS Cantidad,
           ISNULL(d.Precio, 0)          AS Precio,
           ISNULL(d.Importe, 0)         AS Importe,
           d.Estado,
           ISNULL(e.DescEstado, N'')    AS DescEstado
      FROM dbo.ComprasDet d
      LEFT JOIN dbo.Partes p ON p.IdCompania = @IdCompania AND p.IdParte = d.IdParte
      LEFT JOIN dbo.viE_Estados e ON e.IdEstado = d.Estado
     WHERE d.IdCompra = @IdCompra
       AND EXISTS (SELECT 1 FROM dbo.Compras c
                    WHERE c.IdCompania = @IdCompania AND c.IdCompra = @IdCompra
                      AND CAST(c.FecCompra AS DATE) = @FecCompra)
     ORDER BY d.Id;
END
GO

-- ============================================================================
-- Maestros: existencia (devuelven el numero de coincidencias)
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Codigos_Exist
    @IdMCodigo INT,
    @IdCodigo  INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(1) FROM dbo.Codigos WHERE IdMCodigo = @IdMCodigo AND IdCodigo = @IdCodigo;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Estados_Exist
    @IdMEstado NCHAR(2),
    @IdEstado  NCHAR(1)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(1) FROM dbo.Estados WHERE IdMEstado = @IdMEstado AND IdEstado = @IdEstado;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_MEstados_Exist
    @IdMEstado NCHAR(2)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(1) FROM dbo.MEstados WHERE IdMEstado = @IdMEstado;
END
GO

-- Insert/update de maestros de estados (mismo patron que sp_Estados_insert/update: RETURN 0 = correcto)
CREATE OR ALTER PROCEDURE dbo.sp_MEstados_Insert
    @IdMEstado   NCHAR(2),
    @DescMEstado NVARCHAR(50),
    @Estado      NCHAR(1)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.MEstados (IdMEstado, DescMEstado, Modulo, Estado)
        VALUES (@IdMEstado, @DescMEstado, NULL, @Estado);
        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), 'sp_MEstados_Insert', ERROR_PROCEDURE(), ERROR_PROCEDURE(),
                ERROR_NUMBER(), ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');
        RETURN ERROR_NUMBER();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_MEstados_update
    @IdMEstado   NCHAR(2),
    @DescMEstado NVARCHAR(50),
    @Estado      NCHAR(1)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE dbo.MEstados
           SET DescMEstado = @DescMEstado, Estado = @Estado
         WHERE IdMEstado = @IdMEstado;
        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), 'sp_MEstados_update', ERROR_PROCEDURE(), ERROR_PROCEDURE(),
                ERROR_NUMBER(), ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');
        RETURN ERROR_NUMBER();
    END CATCH
END
GO

-- ============================================================================
-- Descripcion del tipo de factura (maestro de codigos 2)
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.Busca_TipoFacturaId
    @IdTipFactura INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DescCodigo AS DescTipFactura FROM dbo.viTipoFacturas WHERE IdCodigo = @IdTipFactura;
END
GO

-- ============================================================================
-- Cuadre mensual por ficha (Rodajes @TipFactura = 4, Controles @TipFactura = 3)
-- Una fila por ficha con lo cobrado: D01..D31 = por dia del mes, TOTAL = total del mes,
-- MESANT = cobrado en el mes anterior, ANTIG = cobrado antes del mes anterior.
-- Se toma RecibosDetalle.Cobrado con Estado 'A'. @Linea, @p1 y @p2 se conservan por compatibilidad
-- con la llamada de las paginas (no se usan).
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.spRpt_CuadreRodajesMes
    @IdCompania  INT,
    @Mes         INT,
    @Ano         INT,
    @Linea       INT = NULL,
    @p1          INT = NULL,
    @p2          INT = NULL,
    @TipFactura  INT = 4
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Ini  DATE = DATEFROMPARTS(@Ano, @Mes, 1);
    DECLARE @Fin  DATE = DATEADD(MONTH, 1, @Ini);          -- primer dia del mes siguiente (exclusivo)
    DECLARE @IniAnt DATE = DATEADD(MONTH, -1, @Ini);

    SELECT r.IdFicha AS FICHA,
           SUM(CASE WHEN r.FecRecibo <  @IniAnt THEN r.Cobrado ELSE 0 END)                         AS ANTIG,
           SUM(CASE WHEN r.FecRecibo >= @IniAnt AND r.FecRecibo < @Ini THEN r.Cobrado ELSE 0 END)  AS MESANT,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 1  THEN r.Cobrado ELSE 0 END) AS D01,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 2  THEN r.Cobrado ELSE 0 END) AS D02,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 3  THEN r.Cobrado ELSE 0 END) AS D03,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 4  THEN r.Cobrado ELSE 0 END) AS D04,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 5  THEN r.Cobrado ELSE 0 END) AS D05,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 6  THEN r.Cobrado ELSE 0 END) AS D06,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 7  THEN r.Cobrado ELSE 0 END) AS D07,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 8  THEN r.Cobrado ELSE 0 END) AS D08,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 9  THEN r.Cobrado ELSE 0 END) AS D09,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 10 THEN r.Cobrado ELSE 0 END) AS D10,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 11 THEN r.Cobrado ELSE 0 END) AS D11,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 12 THEN r.Cobrado ELSE 0 END) AS D12,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 13 THEN r.Cobrado ELSE 0 END) AS D13,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 14 THEN r.Cobrado ELSE 0 END) AS D14,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 15 THEN r.Cobrado ELSE 0 END) AS D15,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 16 THEN r.Cobrado ELSE 0 END) AS D16,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 17 THEN r.Cobrado ELSE 0 END) AS D17,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 18 THEN r.Cobrado ELSE 0 END) AS D18,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 19 THEN r.Cobrado ELSE 0 END) AS D19,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 20 THEN r.Cobrado ELSE 0 END) AS D20,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 21 THEN r.Cobrado ELSE 0 END) AS D21,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 22 THEN r.Cobrado ELSE 0 END) AS D22,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 23 THEN r.Cobrado ELSE 0 END) AS D23,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 24 THEN r.Cobrado ELSE 0 END) AS D24,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 25 THEN r.Cobrado ELSE 0 END) AS D25,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 26 THEN r.Cobrado ELSE 0 END) AS D26,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 27 THEN r.Cobrado ELSE 0 END) AS D27,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 28 THEN r.Cobrado ELSE 0 END) AS D28,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 29 THEN r.Cobrado ELSE 0 END) AS D29,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 30 THEN r.Cobrado ELSE 0 END) AS D30,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin AND DAY(r.FecRecibo) = 31 THEN r.Cobrado ELSE 0 END) AS D31,
           SUM(CASE WHEN r.FecRecibo >= @Ini AND r.FecRecibo < @Fin THEN r.Cobrado ELSE 0 END)     AS TOTAL
      FROM dbo.RecibosDetalle r
     WHERE r.IdCompania = @IdCompania
       AND r.TipFactura = @TipFactura
       AND r.Estado = 'A'
       AND r.FecRecibo < @Fin
     GROUP BY r.IdFicha
     ORDER BY r.IdFicha;
END
GO
