Imports Microsoft.VisualBasic
Imports Dapper

' ============================================================
' Mantenimiento de Recibos - equivalente al Partial Class de LINQ
' ============================================================

Public Class Class_Recibos

    'Public Shared Function RecibosID(ByVal pIdCnia As Integer, ByVal pIdRecibo As Integer,
    '                                 ByVal pFecRecibo As Date) As Recibo
    '    Using db = DbConnectionFactory.CrearConexion()
    '        Return db.QueryFirstOrDefault(Of Recibo)(
    '            "SELECT * FROM Recibos
    '              WHERE IdCompania = @IdCompania AND IdRecibo = @IdRecibo AND FecRecibo = @FecRecibo",
    '            New With {.IdCompania = pIdCnia, .IdRecibo = pIdRecibo, .FecRecibo = pFecRecibo})
    '    End Using
    'End Function

    Public Shared Function RecibosList(ByVal pIdCnia As Integer) As IEnumerable(Of Recibo)
        Using db = DbConnectionFactory.CrearConexion()
            Return db.Query(Of Recibo)(
                "SELECT * FROM Recibos WHERE IdCompania = @IdCompania",
                New With {.IdCompania = pIdCnia})
        End Using
    End Function

    '''' <summary>
    '''' Inserta o actualiza un recibo. Retorna 0 si OK, -1 si error.
    '''' </summary>
    'Public Shared Function RecibosMant(ByVal pIdCnia As Integer, ByVal pIdRecibo As Integer,
    '                                   ByVal pFecRecibo As Date, ByVal pIdFicha As String,
    '                                   ByVal pTipPago As Integer, ByVal pImporte As Double,
    '                                   ByVal pComentario As String, ByVal pEstado As String) As Integer
    '    Try
    '        Using db = DbConnectionFactory.CrearConexion()
    '            Dim existe = db.ExecuteScalar(Of Integer)(
    '                "SELECT COUNT(1) FROM Recibos
    '                  WHERE IdCompania = @IdCompania AND IdRecibo = @IdRecibo AND FecRecibo = @FecRecibo",
    '                New With {.IdCompania = pIdCnia, .IdRecibo = pIdRecibo, .FecRecibo = pFecRecibo})

    '            If existe > 0 Then
    '                db.Execute(
    '                    "UPDATE Recibos SET IdFicha = @IdFicha, TipPago = @TipPago,
    '                            Importe = @Importe, Comentario = @Comentario, Estado = @Estado
    '                      WHERE IdCompania = @IdCompania AND IdRecibo = @IdRecibo AND FecRecibo = @FecRecibo",
    '                    New With {.IdFicha = pIdFicha, .TipPago = pTipPago, .Importe = pImporte,
    '                              .Comentario = pComentario, .Estado = pEstado,
    '                              .IdCompania = pIdCnia, .IdRecibo = pIdRecibo, .FecRecibo = pFecRecibo})
    '            Else
    '                db.Execute(
    '                    "INSERT INTO Recibos (IdCompania, IdRecibo, FecRecibo, IdFicha, TipPago,
    '                                          Importe, Comentario, Estado)
    '                     VALUES (@IdCompania, @IdRecibo, @FecRecibo, @IdFicha, @TipPago,
    '                             @Importe, @Comentario, @Estado)",
    '                    New With {.IdCompania = pIdCnia, .IdRecibo = pIdRecibo, .FecRecibo = pFecRecibo,
    '                              .IdFicha = pIdFicha, .TipPago = pTipPago, .Importe = pImporte,
    '                              .Comentario = pComentario, .Estado = pEstado})
    '            End If
    '        End Using
    '    Catch ex As Exception
    '        Return -1
    '    End Try
    '    Return 0
    'End Function

    '''' <summary>
    '''' Recalcula el importe del recibo sumando sus detalles. Retorna el importe o -1 si error.
    '''' </summary>
    'Public Shared Function RecibosUdpImporte(ByVal pIdCnia As Integer, ByVal pIdRecibo As Integer,
    '                                         ByVal pFecRecibo As Date) As Double
    '    Try
    '        Using db = DbConnectionFactory.CrearConexion()
    '            Dim dImporte = db.ExecuteScalar(Of Double?)(
    '                "SELECT SUM(Importe) FROM RecibosDetalle
    '                  WHERE IdCompania = @IdCompania AND IdRecibo = @IdRecibo AND FecRecibo = @FecRecibo",
    '                New With {.IdCompania = pIdCnia, .IdRecibo = pIdRecibo, .FecRecibo = pFecRecibo})

    '            Dim total As Double = If(dImporte, 0.0)

    '            db.Execute(
    '                "UPDATE Recibos SET Importe = @Importe
    '                  WHERE IdCompania = @IdCompania AND IdRecibo = @IdRecibo AND FecRecibo = @FecRecibo",
    '                New With {.Importe = total, .IdCompania = pIdCnia,
    '                          .IdRecibo = pIdRecibo, .FecRecibo = pFecRecibo})

    '            Return total
    '        End Using
    '    Catch ex As Exception
    '        Return -1
    '    End Try
    'End Function

End Class
