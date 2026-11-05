/*
============================================================================
 Fix: Timeout en "Asignacion Rodajes" (cr_Facturas_Rodajes.aspx) al listar
      fichas sin rodaje del dia.

 Causa: la tabla dbo.Facturas ya tiene 400,000+ filas y solo cuenta con el
 indice de la llave primaria (IdCompania, IdFactura, FecFactura, IdFicha).
 El procedure spSelect_FichaRodaje ejecuta un NOT EXISTS correlacionado que
 filtra por (IdCompania, IdFicha, FecFactura, TipFactura, Estado) — ninguna
 de esas columnas esta al frente del indice de la PK, asi que SQL Server
 termina escaneando gran parte de la tabla por cada ficha evaluada, lo que
 agota el timeout de ejecucion (30s por defecto).

 Este mismo patron de filtro (IdFicha + FecFactura + TipFactura + Estado)
 se repite en varios stored procedures de facturacion usados en el sistema
 (sp_Facturas_List_Pend, sp_FacturasFichasRodaje_list, sp_Facturas_Rodaje_Pend,
 etc.), asi que este indice deberia acelerar tambien esas consultas.

 Este script solo AGREGA un indice; no modifica ni borra datos existentes.
============================================================================
*/

USE [dbAsodumiha3]
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID('dbo.Facturas')
      AND name = 'IX_Facturas_Compania_Ficha_Fecha_Tipo'
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Facturas_Compania_Ficha_Fecha_Tipo
        ON dbo.Facturas (IdCompania, IdFicha, FecFactura, TipFactura, Estado)
        INCLUDE (IdFactura, Importe, Cobrado)
    WITH (ONLINE = OFF)
END
GO
