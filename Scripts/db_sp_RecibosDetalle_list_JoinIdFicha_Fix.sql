/*
============================================================================
 Fix: El recibo impreso (RECIBOS COBRO RODAJE / COMBUSTIBLE / PARTES) muestra
      cada linea del detalle DUPLICADA.

 Causa: sp_RecibosDetalle_list hace JOIN de RecibosDetalle contra Facturas
 usando solo (IdCompania, IdFactura, FecFactura). Pero la llave real de
 Facturas es (IdCompania, IdFactura, FecFactura, IdFicha) -- ver
 db_Facturas_PK_FecFactura_Fix.sql -- y el numero de factura SI se reutiliza
 entre fichas distintas en la misma fecha (comprobado: IdFactura=26080166
 existe el mismo dia tanto para F-02 como para F-04). Sin filtrar tambien
 por IdFicha, el JOIN encuentra 2 facturas que calzan y duplica cada fila
 del recibo.

 Se agrega "AND rd.IdFicha = f.IdFicha" al JOIN para que solo case con la
 factura correcta.
============================================================================
*/

USE [dbAsodumiha3]
GO

ALTER PROCEDURE [dbo].[sp_RecibosDetalle_list]
(
        @IdCompania   int,
        @idRecibo     int,
        @FecRecibo    date
)
AS

BEGIN

   SELECT distinct rd.[IdCompania], rd.[idRecibo], rd.[FecRecibo], rd.[Seq],
          rd.[idFactura], rd.[FecFactura], f.TipFactura, tf.DescCodigo as Descripcion, rd.[Cobrado], rd.[Estado],
          rd.[IdFicha], e.DescEstado
     FROM [dbo].[RecibosDetalle] rd inner join viE_estados e on rd.Estado = e.IdEstado
                                       inner join Facturas f on rd.IdCompania = f.IdCompania and rd.IdFactura = f.IdFactura
                                                               and rd.FecFactura = f.FecFactura
                                                               and rd.IdFicha = f.IdFicha
                                       inner join viTipoFacturas tf on f.TipFactura = tf.IdCodigo
    WHERE rd.idCompania = @IdCompania
      and ([idRecibo] = @idRecibo)
      and ([FecRecibo] = @FecRecibo)

END
GO
