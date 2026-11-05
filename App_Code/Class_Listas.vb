Imports Microsoft.VisualBasic
Imports Dapper
Imports System.Collections.Generic

' ============================================================
' Consultas de listas / reportes - equivalente al Partial Class de LINQ
' Retorna colecciones de DTOs en lugar de tipos anonimos de LINQ
' ============================================================

Public Class Class_Listas

    '' Facturas pendientes de cobro por ficha
    Public Shared Function Busca_FactPendientes(ByVal pCompania As Integer, ByVal pFicha As String,
                                               ByVal pFecha As Date, ByVal pTipFactura As Integer) As IEnumerable(Of DtoFacturaPendiente)
        Using db = DbConnectionFactory.CrearConexion()
            Return db.Query(Of DtoFacturaPendiente)(
                "SELECT a.IdFactura, a.FecFactura, c.DescCodigo AS Descripcion, " &
                "       a.Chofer, a.IdFichaOrigen, a.Importe, a.Cobrado, " &
                "       (a.Importe + a.Mora - a.Cobrado) AS Pendiente " &
                "  FROM Facturas a " &
                "  JOIN Codigos c ON a.Condicion = c.IdCodigo AND c.IdMCodigo = a.IdCompania " &
                " WHERE a.Estado = 'A' AND a.IdCompania = @IdCompania " &
                "   AND a.IdFicha = @IdFicha AND a.Importe > a.Cobrado " &
                "   AND (@TipFactura = 0 OR a.TipFactura = @TipFactura) " &
                "   AND a.FecFactura <= @Fecha " &
                " ORDER BY a.FecFactura",
                New With {.IdCompania = pCompania, .IdFicha = pFicha,
                          .Fecha = pFecha, .TipFactura = pTipFactura})
        End Using
    End Function

    '' Total de facturas pendientes por ficha
    Public Shared Function Busca_TotalFactPendientes(ByVal pCompania As Integer, ByVal pFicha As String,
                                                     ByVal pFecha As Date, ByVal pTipFactura As Integer) As Double
        Using db = DbConnectionFactory.CrearConexion()
            Dim result = db.ExecuteScalar(Of Double?)(
                "SELECT SUM(a.Importe + a.Mora - a.Cobrado) " &
                "  FROM Facturas a " &
                " WHERE a.Estado = 'A' AND a.IdCompania = @IdCompania " &
                "   AND a.IdFicha = @IdFicha AND a.Importe > a.Cobrado " &
                "   AND (@TipFactura = 0 OR a.TipFactura = @TipFactura) " &
                "   AND a.FecFactura <= @Fecha",
                New With {.IdCompania = pCompania, .IdFicha = pFicha,
                          .Fecha = pFecha, .TipFactura = pTipFactura})
            Return If(result, 0.0)
        End Using
    End Function

    ' Facturas de rodaje/lavado del dia
    Public Shared Function Busca_FichaSinRodaje(ByVal pCompania As Integer, ByVal pFecha As Date) As IEnumerable(Of dtoFichaSinRodaje)
        Using db = DbConnectionFactory.CrearConexion()
            Return db.Query(Of dtoFichaSinRodaje)(
                "SELECT a.IdFicha, a.IdFactura, a.FecFactura, a.Importe, a.Cobrado, " &
                "       CASE a.TipFactura WHEN 4 THEN 'Rodaje' ELSE 'Lavado' END AS DescEstado " &
                "  FROM Facturas a " &
                " WHERE a.IdCompania = @IdCompania AND a.FecFactura = @Fecha " &
                "   AND (a.TipFactura = 4 OR a.TipFactura = 8) AND a.Estado = 'A' " &
                " ORDER BY a.IdFicha",
                New With {.IdCompania = pCompania, .Fecha = pFecha})
        End Using
    End Function

    ' Facturas de rodaje/lavado del dia
    Public Shared Function Busca_FactRodaje(ByVal pCompania As Integer, ByVal pFecha As Date) As IEnumerable(Of DtoFacturaRodaje)
        Using db = DbConnectionFactory.CrearConexion()
            Return db.Query(Of DtoFacturaRodaje)(
                "SELECT a.IdFicha, a.IdFactura, a.FecFactura, a.Importe, a.Cobrado, " &
                "       CASE a.TipFactura WHEN 4 THEN 'Rodaje' ELSE 'Lavado' END AS DescEstado " &
                "  FROM Facturas a " &
                " WHERE a.IdCompania = @IdCompania AND a.FecFactura = @Fecha " &
                "   AND (a.TipFactura = 4 OR a.TipFactura = 8) AND a.Estado = 'A' " &
                " ORDER BY a.IdFicha",
                New With {.IdCompania = pCompania, .Fecha = pFecha})
        End Using
    End Function

    '' Facturas de controles del dia
    Public Shared Function Busca_FactControles(ByVal pCompania As Integer, ByVal pFecha As Date) As IEnumerable(Of DtoFacturaRodaje)
        Using db = DbConnectionFactory.CrearConexion()
            Return db.Query(Of DtoFacturaRodaje)(
                "SELECT a.IdFicha, a.IdFactura, a.FecFactura, a.Importe, a.Cobrado, " &
                "       'Controles' AS DescEstado " &
                "  FROM Facturas a " &
                " WHERE a.IdCompania = @IdCompania AND a.FecFactura = @Fecha " &
                "   AND a.TipFactura = 3 AND a.Estado = 'A' " &
                " ORDER BY a.IdFicha",
                New With {.IdCompania = pCompania, .Fecha = pFecha})
        End Using
    End Function

    '' Facturas del dia con detalle de socio
    Public Shared Function Busca_FacturasDia(ByVal pCompania As Integer, ByVal pFecha As Date,
                                             ByVal pTipFactura As Integer) As IEnumerable(Of DtoFacturaDia)
        Using db = DbConnectionFactory.CrearConexion()
            Return db.Query(Of DtoFacturaDia)(
                "SELECT a.IdFicha, s.Nombre, a.IdFactura, a.FecFactura, d.Chofer, " &
                "       c.DescCodigo AS Descripcion, d.Importe, d.Cobrado, " &
                "       (d.Importe + d.Mora - d.Cobrado) AS Pendiente " &
                "  FROM FacturasDetalle a " &
                "  JOIN Facturas d      ON a.IdFactura = d.IdFactura AND a.FecFactura = d.FecFactura " &
                "                     AND a.IdFicha = d.IdFicha AND a.IdCompania = d.IdCompania " &
                "  JOIN Fichas f        ON d.IdCompania = f.IdCompania AND d.IdFicha = f.IdFicha " &
                "  JOIN Socios s        ON d.IdCompania = s.IdCompania AND f.IdSocio = s.IdSocio " &
                "  JOIN Codigos c       ON d.Condicion = c.IdCodigo AND c.IdMCodigo = d.IdCompania " &
                " WHERE a.Estado = 'A' AND a.IdCompania = @IdCompania " &
                "   AND a.Estado <> 'T' " &
                "   AND d.TipFactura = @TipFactura AND a.FecFactura <= @Fecha",
                New With {.IdCompania = pCompania, .Fecha = pFecha, .TipFactura = pTipFactura})
        End Using
    End Function

    '' Facturas lavado/parqueo pendientes (sin fecha especifica)
    Public Shared Function Busca_FacturasLavadoParqueo(ByVal pCompania As Integer) As IEnumerable(Of DtoFacturaPendiente)
        Using db = DbConnectionFactory.CrearConexion()
            Return db.Query(Of DtoFacturaPendiente)(
                "SELECT a.IdFicha, a.IdFactura, a.FecFactura, a.Chofer, " &
                "       c.DescCodigo AS Descripcion, a.Importe, a.Cobrado, " &
                "       (a.Importe + a.Mora - a.Cobrado) AS Pendiente " &
                "  FROM Facturas a " &
                "  JOIN Codigos c ON a.Condicion = c.IdCodigo AND c.IdMCodigo = a.IdCompania " &
                " WHERE a.IdCompania = @IdCompania " &
                "   AND a.Estado <> 'T' AND a.Estado <> 'I' " &
                "   AND (a.TipFactura = 8 OR a.TipFactura = 9) " &
                "   AND a.Importe > a.Cobrado " &
                " ORDER BY a.FechaUdt DESC",
                New With {.IdCompania = pCompania})
        End Using
    End Function

    '' Facturas pendientes por ficha con tipo de servicio
    Public Shared Function Buscar_FacturasPendientesPorFicha(ByVal pCompania As Integer,
                                                             ByVal pFicha As String,
                                                             ByVal pFechaCorte As Date) As IEnumerable(Of DtoDeudaPendienteFicha)
        Using db = DbConnectionFactory.CrearConexion()
            Return db.Query(Of DtoDeudaPendienteFicha)(
                "SELECT a.IdFactura, a.FecFactura, " &
                "       (a.Importe - a.Cobrado) AS Importe, " &
                "       a.TipFactura, " &
                "       CASE a.TipFactura " &
                "           WHEN 4 THEN 'Rodaje' " &
                "           WHEN 8 THEN 'Lavado' " &
                "           ELSE 'Parqueo' " &
                "       END AS TipoServicio, " &
                "       0 AS Chkselecion " &
                "  FROM Facturas a " &
                " WHERE a.Importe > a.Cobrado " &
                "   AND a.Estado = 'A' " &
                "   AND (a.TipFactura = 4 OR a.TipFactura = 8 OR a.TipFactura = 9) " &
                "   AND a.FecPago <= @FechaCorte " &
                "   AND a.IdFicha = @IdFicha " &
                "   AND a.IdCompania = @IdCompania " &
                " ORDER BY a.FecFactura, a.IdFactura",
                New With {.IdCompania = pCompania, .IdFicha = pFicha, .FechaCorte = pFechaCorte})
        End Using
    End Function

End Class
