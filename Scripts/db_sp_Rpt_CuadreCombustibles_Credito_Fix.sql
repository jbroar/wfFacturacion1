/*
============================================================================
 Mejora: sp_Rpt_CuadreCombustibles_Credito ya no usa las tablas fisicas
         dbo.tmpPartes / dbo.tmpCombustibles.

 Problemas que tenia la version anterior al usar esas tablas globales:
 1) Concurrencia: son tablas compartidas por TODAS las sesiones. Si dos
    usuarios corren el reporte al mismo tiempo (incluso para companias
    distintas), un DELETE de una sesion puede borrar filas que la otra
    sesion todavia esta leyendo/escribiendo, corrompiendo el resultado.
 2) Bug de esquema: dbo.tmpPartes tiene 8 columnas (incluye FecFactura y
    dia), pero el INSERT original solo enviaba 6 valores sin lista de
    columnas -> "Column name or number of supplied values does not match
    table definition." El procedure fallaba en cuanto se ejecutaba.
 3) Bug de columna inexistente: el SELECT usaba "IdParte" sin calificar,
    pero esa columna NO existe en RecibosDetalle ni en Facturas (los unicos
    joins que hacia el procedure) -> "Invalid column name 'IdParte'."
    IdParte solo existe en FacturasDetalle, que no se estaba uniendo. Se
    agrega ese JOIN (mismo patron usado en spRpt_ResumenCobro para el mismo
    tipo de reporte: FacturasDetalle unido por IdCompania+IdFactura+
    FecFactura+IdFicha).
    NOTA: si una factura llegara a tener mas de una linea en
    FacturasDetalle, el Cobrado de RecibosDetalle se contaria una vez por
    cada linea (mismo comportamiento ya aceptado en spRpt_ResumenCobro). No
    afecta a facturas de combustible con una sola linea, que es el caso
    tipico de este reporte.

 La logica de negocio (agrupar por tipFactura/IdParte/IdRecibo, asignar
 una linea por cada cambio de IdParte, y solo volcar el IdParte '1001' en
 las columnas Recibo1/Importe1) se mantiene igual; unicamente se reemplazan
 las tablas fisicas por tablas temporales locales (#Partes/#Combustibles),
 que SQL Server crea y destruye por sesion/ejecucion sin ningun riesgo de
 colision entre usuarios.
============================================================================
*/
CREATE OR ALTER PROCEDURE [dbo].[sp_Rpt_CuadreCombustibles_Credito]
(
    @pCompania int,
    @pFecha    datetime
)
AS
    SET NOCOUNT ON;
    DECLARE @idParteAnt nvarchar(5), @Linea int, @Recibo int, @Importe Decimal(12,2), @g int,
            @tipFactura int, @IdParte nvarchar(5), @IdRecibo int, @cobrado numeric(12,2);

    BEGIN TRY

        CREATE TABLE #Partes
        (
            IdCompania int,
            TipFactura int,
            IdParte    nvarchar(5),
            IdRecibo   int,
            IdFactura  int,
            Cobrado    numeric(12,2)
        );

        CREATE TABLE #Combustibles
        (
            IdCompania int,
            IdLinea    int,
            Recibo1  int, Importe1 numeric(12,2),
            Recibo2  int, Importe2 numeric(12,2),
            Recibo3  int, Importe3 numeric(12,2),
            Recibo4  int, Importe4 numeric(12,2),
            Recibo5  int, Importe5 numeric(12,2),
            Recibo6  int, Importe6 numeric(12,2),
            Recibo7  int, Importe7 numeric(12,2)
        );

        INSERT INTO #Partes (IdCompania, TipFactura, IdParte, IdRecibo, IdFactura, Cobrado)
        SELECT r.IdCompania, f.TipFactura, fd.IdParte, r.IdRecibo, r.IdFactura, r.Cobrado
          FROM RecibosDetalle r
          INNER JOIN Facturas f ON f.IdCompania = r.IdCompania AND f.IdFactura = r.IdFactura
                                AND f.FecFactura = r.FecFactura AND f.TipFactura = r.TipFactura
                                AND f.IdFicha = r.IdFicha
          INNER JOIN FacturasDetalle fd ON fd.IdCompania = r.IdCompania AND fd.IdFactura = r.IdFactura
                                AND fd.FecFactura = r.FecFactura AND fd.IdFicha = r.IdFicha
         WHERE f.TipFactura = 1
           AND r.Estado IN ('A', 'P')
           AND r.FecRecibo = @pFecha
           AND r.IdCompania = @pCompania;

        DECLARE crsFichas CURSOR LOCAL FAST_FORWARD FOR
            SELECT TipFactura, IdParte, IdRecibo, SUM(Cobrado)
              FROM #Partes
             GROUP BY TipFactura, IdParte, IdRecibo
             ORDER BY TipFactura, IdParte, IdRecibo;

        SET @Linea = 1;
        SET @g = 0;
        SET @idParteAnt = ' ';

        OPEN crsFichas;
        FETCH NEXT FROM crsFichas INTO @tipFactura, @IdParte, @IdRecibo, @cobrado;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF @IdParte <> @idParteAnt
            BEGIN
                SET @Linea = 1;
                SET @g = @g + 1;
                SET @idParteAnt = @IdParte;
            END

            IF NOT EXISTS (SELECT 1 FROM #Combustibles WHERE IdLinea = @Linea AND IdCompania = @pCompania)
            BEGIN
                INSERT INTO #Combustibles
                VALUES (@pCompania, @Linea, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
            END

            IF @IdParte = '1001'
            BEGIN
                UPDATE #Combustibles
                   SET Recibo1  = @IdRecibo,
                       Importe1 = @cobrado
                 WHERE IdLinea = @Linea AND IdCompania = @pCompania;
            END

            SET @Linea = @Linea + 1;

            FETCH NEXT FROM crsFichas INTO @tipFactura, @IdParte, @IdRecibo, @cobrado;
        END
        CLOSE crsFichas;
        DEALLOCATE crsFichas;

        SELECT IdCompania, IdLinea, Recibo1, Importe1, Recibo2, Importe2, Recibo3, Importe3,
               Recibo4, Importe4, Recibo5, Importe5, Recibo6, Importe6, Recibo7, Importe7
          FROM #Combustibles
         WHERE IdCompania = @pCompania;

        DROP TABLE #Partes;
        DROP TABLE #Combustibles;

    END TRY
    BEGIN CATCH
        IF OBJECT_ID('tempdb..#Partes') IS NOT NULL DROP TABLE #Partes;
        IF OBJECT_ID('tempdb..#Combustibles') IS NOT NULL DROP TABLE #Combustibles;

        INSERT INTO Mensajes
        VALUES (USER, GETDATE(), 'sp_Rpt_CuadreCombustibles_Credito', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');

    END CATCH
GO
PRINT 'OK: sp_Rpt_CuadreCombustibles_Credito actualizado (sin tmpPartes/tmpCombustibles).';
