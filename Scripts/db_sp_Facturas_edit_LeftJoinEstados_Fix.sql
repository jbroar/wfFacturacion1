/*
============================================================================
 Fix: sp_Facturas_edit no devolvia filas cuando el Estado de la factura
      (ej. 'A' recien insertada) no calzaba con viE_Estados.

 El INNER JOIN contra viE_Estados descartaba la fila completa de Facturas
 si no habia match exacto en la vista de estados, causando que
 QueryFirstOrDefault(Of dtoFacturasEdit) regresara Nothing justo despues
 de insertar la factura (visto en fc_Ventas_Partes.aspx.vb -> Impresion_Factura
 -> Class_POSPrint.PrintFactura, NullReferenceException en factura.FecFactura).

 Cambio: INNER JOIN -> LEFT JOIN, igual que el resto de los joins de este
 procedure (Fichas, Socios, Autorizadores, Bombas, Choferes).
============================================================================
*/

USE [dbAsodumiha3]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [dbo].[sp_Facturas_edit]
(
    @IdCompania  int,
    @IdFactura   int,
    @FecFactura  date
)
AS
BEGIN
    SELECT t.Usuario,
           t.Programa,
           t.FechaUdt,
           t.IdCompania,
           t.IdFactura,
           t.FecFactura,
           t.IdFicha,
           s.Nombre     socio,
           t.IdChofer,
           c.apodo as Chofer,
           t.IdFichaOrigen,
           t.TipFactura,
           t.FecPago,
           t.Condicion,
           t.Importe,
           t.Mora,
           t.Cobrado,
           t.Comentario,
           t.Estado,
           t.Placa,
           t.Lavado,
           e.DescEstado,
           t.IdSocioResponsable,
           (case when t.IdSocioResponsable = 0 then '' else a.nombre end) Autorizador,
           t.IdBomba,
           t.LecturaBomba,
           Bomba = b.Nombre
      FROM [dbo].[Facturas] t
           LEFT JOIN viE_Estados      e ON t.Estado = e.IdEstado
           LEFT JOIN dbo.Fichas        f ON f.IdCompania = t.IdCompania AND f.IdFicha = t.IdFicha
           LEFT JOIN dbo.Socios        s ON s.IdCompania = f.IdCompania AND s.IdSocio = f.IdSocio
           LEFT JOIN dbo.Autorizadores a ON t.IdSocioResponsable = a.Id
		   LEFT JOIN dbo.Bombas        b ON b.IdCompania = t.IdCompania AND b.IdBomba = t.IdBomba
           LEFT JOIN dbo.Choferes      c ON c.IdCompania = t.IdCompania AND c.IdChofer = t.IdChofer
     WHERE t.IdCompania = @IdCompania
       AND t.FecFactura = @FecFactura
       AND t.IdFactura = @IdFactura
     order by FechaUdt desc;

END;
GO
