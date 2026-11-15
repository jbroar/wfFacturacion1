/*
  sp_Rpt_EnviosPeriodo: igual que sp_Rpt_CuadreEnvios pero por AGENCIA y RANGO DE FECHAS
  (el cuadre diario filtra por usuario y una sola fecha). Mismas columnas de salida.
    ORIGEN : envios registrados en la agencia con FecFactura entre @FecIni y @FecFin.
    DESTINO: entregas hechas en la agencia (FecRecibo en el rango) y envios recibidos en la
             agencia que siguen pendientes de cobro al cierre del rango (FecFactura <= @FecFin).
  Uso: sqlcmd -S DESKTOP-UVDLFBO -d AsodumihaPro -I -b -i db_sp_Rpt_EnviosPeriodo.sql
*/
CREATE OR ALTER PROCEDURE dbo.sp_Rpt_EnviosPeriodo
(
    @IdCompania int,
    @IdAgencia  int,
    @FecIni     date,
    @FecFin     date
)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 'ORIGEN' AS Oficina,
           'REGISTRADO' AS Concepto,
           f.IdFactura,
           f.NumFactura,
           CAST(f.FecFactura AS date) AS Fecha,
           f.QuienEnvia,
           f.QuienRecibe,
           f.Importe,
           CASE WHEN f.Pagado = 1 AND pe.CobradoEntrega = 0 THEN f.Importe ELSE 0 END AS Cobrado,
           CASE WHEN f.Pagado = 1 AND pe.CobradoEntrega = 0 THEN 0 ELSE f.Importe END AS Pendiente
      FROM dbo.envFacturas f
           CROSS APPLY (SELECT CASE WHEN EXISTS (SELECT 1 FROM dbo.envRecibos r
                                                  WHERE r.IdEnvioFac = f.IdFactura
                                                    AND r.Estado = 'A'
                                                    AND ISNULL(r.Cobrado, 0) > 0)
                                    THEN 1 ELSE 0 END AS CobradoEntrega) pe
     WHERE f.IdCompania = @IdCompania
       AND f.Estado = 'A'
       AND f.IdAgencia = @IdAgencia
       AND CAST(f.FecFactura AS date) BETWEEN @FecIni AND @FecFin
    UNION ALL
    SELECT 'DESTINO', 'ENTREGADO',
           f.IdFactura, f.NumFactura, r.FecRecibo,
           f.QuienEnvia, f.QuienRecibe, f.Importe,
           ISNULL(r.Cobrado, 0), 0
      FROM dbo.envRecibos r
           INNER JOIN dbo.envFacturas f ON f.IdFactura = r.IdEnvioFac
     WHERE f.IdCompania = @IdCompania
       AND r.Estado = 'A'
       AND f.IdAgenciaDestino = @IdAgencia
       AND r.FecRecibo BETWEEN @FecIni AND @FecFin
    UNION ALL
    SELECT 'DESTINO', 'PENDIENTE DE COBRO',
           f.IdFactura, f.NumFactura, CAST(f.FecFactura AS date),
           f.QuienEnvia, f.QuienRecibe, f.Importe,
           0, f.Importe
      FROM dbo.envFacturas f
     WHERE f.IdCompania = @IdCompania
       AND f.Estado = 'A'
       AND f.IdAgenciaDestino = @IdAgencia
       AND f.EstadoEnvio = 3
       AND f.Pagado = 0
       AND CAST(f.FecFactura AS date) <= @FecFin
    ORDER BY 1, 2, 5, 4;
END;
GO
