/* Vacia las tablas de movimientos/maestros con TRUNCATE.
   TRUNCATE falla (Msg 4712) si la tabla es referenciada por una FOREIGN KEY, aunque la tabla hija este vacia.
   Aqui se referencian: Facturas, Fichas, Recibos y Socios. Se eliminan esas 4 FK, se trunca y se recrean.
   OJO: borra TODOS los datos de estas tablas y reinicia los IDENTITY. Hacer respaldo antes. */
USE AsodumihaPro;
GO

SET XACT_ABORT ON;
BEGIN TRAN;

-- 1) Quitar las FK que apuntan a las tablas a truncar
ALTER TABLE dbo.FacturasDetalle DROP CONSTRAINT FK_FacturasDetalle_Facturas;
ALTER TABLE dbo.RecibosDetalle  DROP CONSTRAINT FK_RecibosDetalle_Recibos;
ALTER TABLE dbo.Recibos         DROP CONSTRAINT FK_Recibos_Fichas;
ALTER TABLE dbo.Fichas          DROP CONSTRAINT FK_Fichas_Socios;

-- 2) Truncar
TRUNCATE TABLE dbo.envRecibos;
TRUNCATE TABLE dbo.envFacturas;
TRUNCATE TABLE dbo.envEnviosDetalle;
TRUNCATE TABLE dbo.envEnvios;
TRUNCATE TABLE dbo.FacturaSecuenciasMensuales;
TRUNCATE TABLE dbo.Partes;
TRUNCATE TABLE dbo.RecibosDetalle;
TRUNCATE TABLE dbo.Recibos;
TRUNCATE TABLE dbo.FacturasDetalle;
TRUNCATE TABLE dbo.Facturas;
TRUNCATE TABLE dbo.FacturasTransfDetalle;
TRUNCATE TABLE dbo.FacturasTransf;
TRUNCATE TABLE dbo.Fichas;
TRUNCATE TABLE dbo.Socios;

-- 3) Recrear las FK (mismas columnas y acciones NO ACTION que tenian)
ALTER TABLE dbo.Fichas ADD CONSTRAINT FK_Fichas_Socios
    FOREIGN KEY (IdCompania, IdSocio) REFERENCES dbo.Socios (IdCompania, IdSocio);
ALTER TABLE dbo.Recibos ADD CONSTRAINT FK_Recibos_Fichas
    FOREIGN KEY (IdCompania, IdFicha) REFERENCES dbo.Fichas (IdCompania, IdFicha);
ALTER TABLE dbo.RecibosDetalle ADD CONSTRAINT FK_RecibosDetalle_Recibos
    FOREIGN KEY (IdCompania, IdRecibo, FecRecibo) REFERENCES dbo.Recibos (IdCompania, IdRecibo, FecRecibo);
ALTER TABLE dbo.FacturasDetalle ADD CONSTRAINT FK_FacturasDetalle_Facturas
    FOREIGN KEY (IdCompania, IdFactura, FecFactura, IdFicha) REFERENCES dbo.Facturas (IdCompania, IdFactura, FecFactura, IdFicha);

COMMIT;
GO
