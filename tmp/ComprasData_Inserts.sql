-- ============================================================
-- DATOS DE PRUEBA - Base de datos [ComprasData]
-- Rango de fechas: 15/06/2026 - 02/08/2026
-- Respeta el orden de dependencias (FK) de ComprasData.sql:
--   Companias -> Usuarios -> Clientes
--   Suplidores, CM_CategoriasProductos, CM_MarcasProductos -> CM_Productos
--   CM_Productos -> CM_OrdenesCompra(Detalle) -> CM_Recepciones(Detalle) -> CM_MovimientosStock
--   CM_Productos -> CM_VentasProductos(Detalle) -> CM_MovimientosStock
--
-- Los PK son IDENTITY (excepto Companias.IdCompania), asi que cada header
-- se inserta y su Id se captura con SCOPE_IDENTITY() antes de insertar
-- el detalle / los movimientos que lo referencian.
-- ============================================================

USE [dbAsodumiha3]
GO

SET NOCOUNT ON

DECLARE @IdCompania INT = 1

-- ============================================================
-- Companias  (IdCompania NO es IDENTITY)
-- ============================================================
-- INSERT INTO dbo.Companias
--     (Usuario, Programa, FechaUdt, IdCompania, Rnc, NombreComp, Direccion, Sector, Municipio, Seccion, Provincia, Telefono, Fax, FecUltCierre, FecAct, FecLimPrueba, Tiempo, Estado)
-- VALUES
--     ('JRoa', 'SEED', '2026-06-15 08:00:00', @IdCompania, '130-12345-6', 'Asociacion Dumiha', 'Av. Duarte #45', 'Centro', 'Santo Domingo', 'Ciudad Nueva', 'Santo Domingo', '809-555-0100', '809-555-0101', '2999-12-31', '2026-06-15', '2999-12-31', 365, 'A')

-- ============================================================
-- Usuarios
-- ============================================================
DECLARE @IdUsr1 INT, DECLARE @IdUsr2 INT

INSERT INTO dbo.Usuarios (IdAgencia, NombreUsr, Password, Correo, CoreoNormalizado, Estado)
VALUES (1, 'jroa', NULL, 'roar.juan@gmail.com', 'ROAR.JUAN@GMAIL.COM', 'A')
SET @IdUsr1 = SCOPE_IDENTITY()

INSERT INTO dbo.Usuarios (IdAgencia, NombreUsr, Password, Correo, CoreoNormalizado, Estado)
VALUES (1, 'mgarcia', NULL, 'mgarcia@asodumiha.com', 'MGARCIA@ASODUMIHA.COM', 'A')
SET @IdUsr2 = SCOPE_IDENTITY()

-- ============================================================
-- Clientes (portal de clientes; UsuarioId no tiene FK fisica, se deja consistente igual)
-- ============================================================
INSERT INTO dbo.Clientes
    (UsuarioId, EMail, EMailNormalizado, Password, TipDoc, DocID, Nombre, Apellidos, Direccion, TelefRes, TelefTrab, Celular1, Celular2, FecInicio, Estado)
VALUES
    (@IdUsr1, 'progreso@ferreteria.com', 'PROGRESO@FERRETERIA.COM', 'x', 1, '001-1111111-1', 'Ferreteria', 'El Progreso', 'Calle 27 de Febrero #12', '809-555-0201', NULL, '829-555-0201', NULL, '2026-06-15', 1),
    (@IdUsr1, 'reyes@constructora.com', 'REYES@CONSTRUCTORA.COM', 'x', 1, '001-2222222-2', 'Constructora', 'Reyes SRL', 'Av. Winston Churchill #88', '809-555-0202', NULL, '829-555-0202', NULL, '2026-06-15', 1),
    (@IdUsr2, 'penha@electricidad.com', 'PENHA@ELECTRICIDAD.COM', 'x', 1, '001-3333333-3', 'Electricidad', 'Pena', 'Calle Mella #5', '809-555-0203', NULL, '829-555-0203', NULL, '2026-06-15', 1)

-- ============================================================
-- Suplidores
-- ============================================================
DECLARE @IdSup1 INT, @IdSup2 INT, @IdSup3 INT, @IdSup4 INT

INSERT INTO dbo.Suplidores (IdCompania, Suplidor, direccion, Telefono, Celular, Contacto, Estado)
VALUES (@IdCompania, 'Distribuidora Ferretera del Caribe', 'Zona Industrial Herrera', '809-555-1001', '829-555-1001', 'Luis Sanchez', 'A')
SET @IdSup1 = SCOPE_IDENTITY()

INSERT INTO dbo.Suplidores (IdCompania, Suplidor, direccion, Telefono, Celular, Contacto, Estado)
VALUES (@IdCompania, 'Suplidora Industrial RD', 'Av. Independencia #210', '809-555-1002', '829-555-1002', 'Carla Nunez', 'A')
SET @IdSup2 = SCOPE_IDENTITY()

INSERT INTO dbo.Suplidores (IdCompania, Suplidor, direccion, Telefono, Celular, Contacto, Estado)
VALUES (@IdCompania, 'Almacenes Vega', 'Autopista Duarte Km 12', '809-555-1003', '829-555-1003', 'Pedro Vega', 'A')
SET @IdSup3 = SCOPE_IDENTITY()

INSERT INTO dbo.Suplidores (IdCompania, Suplidor, direccion, Telefono, Celular, Contacto, Estado)
VALUES (@IdCompania, 'Comercial Paulino', 'Calle Duarte #77, Los Alcarrizos', '809-555-1004', '829-555-1004', 'Ana Paulino', 'A')
SET @IdSup4 = SCOPE_IDENTITY()

-- ============================================================
-- CM_CategoriasProductos
-- ============================================================
DECLARE @IdCat1 INT, @IdCat2 INT, @IdCat3 INT, @IdCat4 INT

INSERT INTO dbo.CM_CategoriasProductos (IdCompania, Descripcion, Estado) VALUES (@IdCompania, 'Ferreteria', 'A')
SET @IdCat1 = SCOPE_IDENTITY()
INSERT INTO dbo.CM_CategoriasProductos (IdCompania, Descripcion, Estado) VALUES (@IdCompania, 'Plomeria', 'A')
SET @IdCat2 = SCOPE_IDENTITY()
INSERT INTO dbo.CM_CategoriasProductos (IdCompania, Descripcion, Estado) VALUES (@IdCompania, 'Electricos', 'A')
SET @IdCat3 = SCOPE_IDENTITY()
INSERT INTO dbo.CM_CategoriasProductos (IdCompania, Descripcion, Estado) VALUES (@IdCompania, 'Pintura', 'A')
SET @IdCat4 = SCOPE_IDENTITY()

-- ============================================================
-- CM_MarcasProductos
-- ============================================================
DECLARE @IdMarca1 INT, @IdMarca2 INT, @IdMarca3 INT, @IdMarca4 INT

INSERT INTO dbo.CM_MarcasProductos (IdCompania, Descripcion, Estado) VALUES (@IdCompania, 'Truper', 'A')
SET @IdMarca1 = SCOPE_IDENTITY()
INSERT INTO dbo.CM_MarcasProductos (IdCompania, Descripcion, Estado) VALUES (@IdCompania, 'Stanley', 'A')
SET @IdMarca2 = SCOPE_IDENTITY()
INSERT INTO dbo.CM_MarcasProductos (IdCompania, Descripcion, Estado) VALUES (@IdCompania, 'Pavco', 'A')
SET @IdMarca3 = SCOPE_IDENTITY()
INSERT INTO dbo.CM_MarcasProductos (IdCompania, Descripcion, Estado) VALUES (@IdCompania, 'Sherwin Williams', 'A')
SET @IdMarca4 = SCOPE_IDENTITY()

-- ============================================================
-- CM_Productos
-- StockActual ya se deja en el valor final, consistente con las
-- recepciones/ventas/ajustes que se insertan mas abajo (ver comentario
-- al final del script con el detalle del calculo).
-- ============================================================
DECLARE @IdProd1 INT, @IdProd2 INT, @IdProd3 INT, @IdProd4 INT, @IdProd5 INT,
        @IdProd6 INT, @IdProd7 INT, @IdProd8 INT, @IdProd9 INT, @IdProd10 INT

INSERT INTO dbo.CM_Productos (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida, PrecioCompra, PrecioVenta, ITBIS, StockMinimo, StockReorden, StockActual, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'COD-001', 'Martillo 16oz', @IdCat1, @IdMarca1, 'UND', 250, 375, 18, 5, 10, 15, 'A', 'JRoa', 'SEED', '2026-06-15 08:30:00')
SET @IdProd1 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_Productos (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida, PrecioCompra, PrecioVenta, ITBIS, StockMinimo, StockReorden, StockActual, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'COD-002', 'Destornillador Phillips', @IdCat1, @IdMarca1, 'UND', 90, 140, 18, 10, 20, 45, 'A', 'JRoa', 'SEED', '2026-06-15 08:30:00')
SET @IdProd2 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_Productos (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida, PrecioCompra, PrecioVenta, ITBIS, StockMinimo, StockReorden, StockActual, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'COD-003', 'Cinta Metrica 5m', @IdCat1, @IdMarca2, 'UND', 180, 270, 18, 5, 10, 10, 'A', 'JRoa', 'SEED', '2026-06-15 08:30:00')
SET @IdProd3 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_Productos (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida, PrecioCompra, PrecioVenta, ITBIS, StockMinimo, StockReorden, StockActual, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'COD-004', 'Llave Inglesa 10"', @IdCat1, @IdMarca2, 'UND', 320, 480, 18, 5, 10, 9, 'A', 'JRoa', 'SEED', '2026-06-15 08:30:00')
SET @IdProd4 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_Productos (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida, PrecioCompra, PrecioVenta, ITBIS, StockMinimo, StockReorden, StockActual, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'COD-005', 'Tubo PVC 1/2" x 6m', @IdCat2, @IdMarca3, 'UND', 150, 225, 18, 10, 20, 22, 'A', 'JRoa', 'SEED', '2026-06-15 08:30:00')
SET @IdProd5 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_Productos (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida, PrecioCompra, PrecioVenta, ITBIS, StockMinimo, StockReorden, StockActual, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'COD-006', 'Codo PVC 1/2"', @IdCat2, @IdMarca3, 'UND', 15, 25, 18, 20, 40, 85, 'A', 'JRoa', 'SEED', '2026-06-15 08:30:00')
SET @IdProd6 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_Productos (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida, PrecioCompra, PrecioVenta, ITBIS, StockMinimo, StockReorden, StockActual, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'COD-007', 'Llave de Paso 1/2"', @IdCat2, @IdMarca3, 'UND', 220, 330, 18, 5, 10, 16, 'A', 'JRoa', 'SEED', '2026-06-15 08:30:00')
SET @IdProd7 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_Productos (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida, PrecioCompra, PrecioVenta, ITBIS, StockMinimo, StockReorden, StockActual, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'COD-008', 'Cable THHN #12 (rollo 100m)', @IdCat3, @IdMarca1, 'UND', 2800, 3900, 18, 2, 5, 6, 'A', 'JRoa', 'SEED', '2026-06-15 08:30:00')
SET @IdProd8 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_Productos (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida, PrecioCompra, PrecioVenta, ITBIS, StockMinimo, StockReorden, StockActual, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'COD-009', 'Breaker 20A', @IdCat3, @IdMarca1, 'UND', 180, 270, 18, 10, 20, 45, 'A', 'JRoa', 'SEED', '2026-06-15 08:30:00')
SET @IdProd9 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_Productos (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida, PrecioCompra, PrecioVenta, ITBIS, StockMinimo, StockReorden, StockActual, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'COD-010', 'Pintura Latex Blanca 1 Gal', @IdCat4, @IdMarca4, 'GAL', 650, 950, 18, 5, 10, 18, 'A', 'JRoa', 'SEED', '2026-06-15 08:30:00')
SET @IdProd10 = SCOPE_IDENTITY()

-- ============================================================
-- CM_OrdenesCompra + CM_OrdenesCompraDetalle
-- ============================================================
DECLARE @IdOrden1 INT, @IdOrden2 INT, @IdOrden3 INT, @IdOrden4 INT, @IdOrden5 INT, @IdOrden6 INT

-- OC-2026-001 (16/06) - recibida completa en R1
INSERT INTO dbo.CM_OrdenesCompra (IdCompania, NumOrden, IdSuplidor, FecOrden, FecVencimiento, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'OC-2026-001', @IdSup1, '2026-06-16', '2026-06-26', 'Reposicion de herramienta manual', 10400.00, 1872.00, 12272.00, 'RECIBIDA', 'JRoa', 'CM_OrdenesCompra', '2026-06-16 09:00:00')
SET @IdOrden1 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_OrdenesCompraDetalle (IdOrden, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdOrden1, @IdProd1, 20, 250, 18, 900.00,  5000.00),
    (@IdOrden1, @IdProd2, 30, 90,  18, 486.00,  2700.00),
    (@IdOrden1, @IdProd3, 15, 180, 18, 486.00,  2700.00)

-- OC-2026-002 (22/06) - recibida completa en R2
INSERT INTO dbo.CM_OrdenesCompra (IdCompania, NumOrden, IdSuplidor, FecOrden, FecVencimiento, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'OC-2026-002', @IdSup3, '2026-06-22', '2026-07-02', 'Material de plomeria', 13000.00, 2340.00, 15340.00, 'RECIBIDA', 'JRoa', 'CM_OrdenesCompra', '2026-06-22 09:00:00')
SET @IdOrden2 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_OrdenesCompraDetalle (IdOrden, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdOrden2, @IdProd5, 40,  150, 18, 1080.00, 6000.00),
    (@IdOrden2, @IdProd6, 100, 15,  18, 270.00,  1500.00),
    (@IdOrden2, @IdProd7, 25,  220, 18, 990.00,  5500.00)

-- OC-2026-003 (01/07) - recibida completa en R3
INSERT INTO dbo.CM_OrdenesCompra (IdCompania, NumOrden, IdSuplidor, FecOrden, FecVencimiento, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'OC-2026-003', @IdSup2, '2026-07-01', '2026-07-11', 'Material electrico', 35200.00, 6336.00, 41536.00, 'RECIBIDA', 'JRoa', 'CM_OrdenesCompra', '2026-07-01 09:00:00')
SET @IdOrden3 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_OrdenesCompraDetalle (IdOrden, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdOrden3, @IdProd8, 10, 2800, 18, 5040.00, 28000.00),
    (@IdOrden3, @IdProd9, 40, 180,  18, 1296.00, 7200.00)

-- OC-2026-004 (10/07) - recibida completa en R4
INSERT INTO dbo.CM_OrdenesCompra (IdCompania, NumOrden, IdSuplidor, FecOrden, FecVencimiento, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'OC-2026-004', @IdSup4, '2026-07-10', '2026-07-20', 'Pintura y ferreteria varios', 23340.00, 4201.20, 27541.20, 'RECIBIDA', 'JRoa', 'CM_OrdenesCompra', '2026-07-10 09:00:00')
SET @IdOrden4 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_OrdenesCompraDetalle (IdOrden, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdOrden4, @IdProd10, 30, 650, 18, 3510.00, 19500.00),
    (@IdOrden4, @IdProd4,  12, 320, 18, 691.20,  3840.00)

-- OC-2026-005 (22/07) - aprobada, aun no recibida
INSERT INTO dbo.CM_OrdenesCompra (IdCompania, NumOrden, IdSuplidor, FecOrden, FecVencimiento, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'OC-2026-005', @IdSup1, '2026-07-22', '2026-08-01', 'Reposicion herramienta manual', 5675.00, 1021.50, 6696.50, 'APROBADA', 'JRoa', 'CM_OrdenesCompra', '2026-07-22 09:00:00')
SET @IdOrden5 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_OrdenesCompraDetalle (IdOrden, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdOrden5, @IdProd1, 15, 255, 18, 688.50, 3825.00),
    (@IdOrden5, @IdProd3, 10, 185, 18, 333.00, 1850.00)

-- OC-2026-006 (01/08) - borrador, sin recibir
INSERT INTO dbo.CM_OrdenesCompra (IdCompania, NumOrden, IdSuplidor, FecOrden, FecVencimiento, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'OC-2026-006', @IdSup3, '2026-08-01', '2026-08-11', 'Material de plomeria', 3050.00, 549.00, 3599.00, 'BORRADOR', 'JRoa', 'CM_OrdenesCompra', '2026-08-01 09:00:00')
SET @IdOrden6 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_OrdenesCompraDetalle (IdOrden, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdOrden6, @IdProd6, 50, 16,  18, 144.00, 800.00),
    (@IdOrden6, @IdProd7, 10, 225, 18, 405.00, 2250.00)

-- ============================================================
-- CM_Recepciones + CM_RecepcionesDetalle + CM_MovimientosStock (ENTRADA)
-- ============================================================
DECLARE @IdRecepcion1 INT, @IdRecepcion2 INT, @IdRecepcion3 INT, @IdRecepcion4 INT, @IdRecepcion5 INT

-- R1: recibe OC-2026-001 completa (20/06)
INSERT INTO dbo.CM_Recepciones (IdCompania, NumRecepcion, IdOrden, IdSuplidor, FecRecepcion, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'REC-2026-001', @IdOrden1, @IdSup1, '2026-06-20', 'Recepcion completa OC-2026-001', 10400.00, 1872.00, 12272.00, 'COMPLETA', 'JRoa', 'CM_Recepciones', '2026-06-20 10:00:00')
SET @IdRecepcion1 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_RecepcionesDetalle (IdRecepcion, IdProducto, CantOrdenada, CantRecibida, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdRecepcion1, @IdProd1, 20, 20, 250, 18, 900.00, 5000.00),
    (@IdRecepcion1, @IdProd2, 30, 30, 90,  18, 486.00, 2700.00),
    (@IdRecepcion1, @IdProd3, 15, 15, 180, 18, 486.00, 2700.00)

INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd1, 'ENTRADA', 20, 'RECEPCION', @IdRecepcion1, 'REC-2026-001', '2026-06-20 10:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd2, 'ENTRADA', 30, 'RECEPCION', @IdRecepcion1, 'REC-2026-001', '2026-06-20 10:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd3, 'ENTRADA', 15, 'RECEPCION', @IdRecepcion1, 'REC-2026-001', '2026-06-20 10:00:00', @IdUsr1, 'JRoa')

-- R2: recibe OC-2026-002 completa (27/06)
INSERT INTO dbo.CM_Recepciones (IdCompania, NumRecepcion, IdOrden, IdSuplidor, FecRecepcion, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'REC-2026-002', @IdOrden2, @IdSup3, '2026-06-27', 'Recepcion completa OC-2026-002', 13000.00, 2340.00, 15340.00, 'COMPLETA', 'JRoa', 'CM_Recepciones', '2026-06-27 10:00:00')
SET @IdRecepcion2 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_RecepcionesDetalle (IdRecepcion, IdProducto, CantOrdenada, CantRecibida, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdRecepcion2, @IdProd5, 40,  40,  150, 18, 1080.00, 6000.00),
    (@IdRecepcion2, @IdProd6, 100, 100, 15,  18, 270.00,  1500.00),
    (@IdRecepcion2, @IdProd7, 25,  25,  220, 18, 990.00,  5500.00)

INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd5, 'ENTRADA', 40,  'RECEPCION', @IdRecepcion2, 'REC-2026-002', '2026-06-27 10:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd6, 'ENTRADA', 100, 'RECEPCION', @IdRecepcion2, 'REC-2026-002', '2026-06-27 10:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd7, 'ENTRADA', 25,  'RECEPCION', @IdRecepcion2, 'REC-2026-002', '2026-06-27 10:00:00', @IdUsr1, 'JRoa')

-- R3: recibe OC-2026-003 completa (08/07)
INSERT INTO dbo.CM_Recepciones (IdCompania, NumRecepcion, IdOrden, IdSuplidor, FecRecepcion, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'REC-2026-003', @IdOrden3, @IdSup2, '2026-07-08', 'Recepcion completa OC-2026-003', 35200.00, 6336.00, 41536.00, 'COMPLETA', 'JRoa', 'CM_Recepciones', '2026-07-08 10:00:00')
SET @IdRecepcion3 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_RecepcionesDetalle (IdRecepcion, IdProducto, CantOrdenada, CantRecibida, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdRecepcion3, @IdProd8, 10, 10, 2800, 18, 5040.00, 28000.00),
    (@IdRecepcion3, @IdProd9, 40, 40, 180,  18, 1296.00, 7200.00)

INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd8, 'ENTRADA', 10, 'RECEPCION', @IdRecepcion3, 'REC-2026-003', '2026-07-08 10:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd9, 'ENTRADA', 40, 'RECEPCION', @IdRecepcion3, 'REC-2026-003', '2026-07-08 10:00:00', @IdUsr1, 'JRoa')

-- R4: recibe OC-2026-004 completa (17/07)
INSERT INTO dbo.CM_Recepciones (IdCompania, NumRecepcion, IdOrden, IdSuplidor, FecRecepcion, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'REC-2026-004', @IdOrden4, @IdSup4, '2026-07-17', 'Recepcion completa OC-2026-004', 23340.00, 4201.20, 27541.20, 'COMPLETA', 'JRoa', 'CM_Recepciones', '2026-07-17 10:00:00')
SET @IdRecepcion4 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_RecepcionesDetalle (IdRecepcion, IdProducto, CantOrdenada, CantRecibida, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdRecepcion4, @IdProd10, 30, 30, 650, 18, 3510.00, 19500.00),
    (@IdRecepcion4, @IdProd4,  12, 12, 320, 18, 691.20,  3840.00)

INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd10, 'ENTRADA', 30, 'RECEPCION', @IdRecepcion4, 'REC-2026-004', '2026-07-17 10:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd4,  'ENTRADA', 12, 'RECEPCION', @IdRecepcion4, 'REC-2026-004', '2026-07-17 10:00:00', @IdUsr1, 'JRoa')

-- R5: compra directa sin orden (25/07)
INSERT INTO dbo.CM_Recepciones (IdCompania, NumRecepcion, IdOrden, IdSuplidor, FecRecepcion, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'REC-2026-005', NULL, @IdSup1, '2026-07-25', 'Compra directa sin orden', 4570.00, 822.60, 5392.60, 'COMPLETA', 'JRoa', 'CM_Recepciones', '2026-07-25 10:00:00')
SET @IdRecepcion5 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_RecepcionesDetalle (IdRecepcion, IdProducto, CantOrdenada, CantRecibida, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdRecepcion5, @IdProd2, 0, 20, 92,  18, 331.20, 1840.00),
    (@IdRecepcion5, @IdProd9, 0, 15, 182, 18, 491.40, 2730.00)

INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd2, 'ENTRADA', 20, 'RECEPCION', @IdRecepcion5, 'REC-2026-005', '2026-07-25 10:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd9, 'ENTRADA', 15, 'RECEPCION', @IdRecepcion5, 'REC-2026-005', '2026-07-25 10:00:00', @IdUsr1, 'JRoa')

-- ============================================================
-- CM_VentasProductos + CM_VentasProductosDetalle + CM_MovimientosStock (SALIDA)
-- ============================================================
DECLARE @IdVenta1 INT, @IdVenta2 INT, @IdVenta3 INT, @IdVenta4 INT, @IdVenta5 INT, @IdVenta6 INT

INSERT INTO dbo.CM_VentasProductos (IdCompania, NumVenta, Cliente, FecVenta, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'V-2026-001', 'Ferreteria El Progreso', '2026-06-25', NULL, 1825.00, 328.50, 2153.50, 'FACTURADA', 'JRoa', 'CM_VentasProductos', '2026-06-25 11:00:00')
SET @IdVenta1 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_VentasProductosDetalle (IdVenta, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdVenta1, @IdProd1, 3, 375, 18, 202.50, 1125.00),
    (@IdVenta1, @IdProd2, 5, 140, 18, 126.00, 700.00)

INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd1, 'SALIDA', 3, 'VENTA', @IdVenta1, 'V-2026-001', '2026-06-25 11:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd2, 'SALIDA', 5, 'VENTA', @IdVenta1, 'V-2026-001', '2026-06-25 11:00:00', @IdUsr1, 'JRoa')

INSERT INTO dbo.CM_VentasProductos (IdCompania, NumVenta, Cliente, FecVenta, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'V-2026-002', 'Constructora Reyes SRL', '2026-07-02', NULL, 4400.00, 792.00, 5192.00, 'FACTURADA', 'JRoa', 'CM_VentasProductos', '2026-07-02 11:00:00')
SET @IdVenta2 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_VentasProductosDetalle (IdVenta, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdVenta2, @IdProd5, 10, 225, 18, 405.00, 2250.00),
    (@IdVenta2, @IdProd6, 20, 25,  18, 90.00,  500.00),
    (@IdVenta2, @IdProd7, 5,  330, 18, 297.00, 1650.00)

INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd5, 'SALIDA', 10, 'VENTA', @IdVenta2, 'V-2026-002', '2026-07-02 11:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd6, 'SALIDA', 20, 'VENTA', @IdVenta2, 'V-2026-002', '2026-07-02 11:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd7, 'SALIDA', 5,  'VENTA', @IdVenta2, 'V-2026-002', '2026-07-02 11:00:00', @IdUsr1, 'JRoa')

-- ajuste manual: rotura (05/07)
INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd3, 'SALIDA', 1, 'AJUSTE', NULL, 'Rotura en almacen', '2026-07-05 15:00:00', @IdUsr2, 'mgarcia')

INSERT INTO dbo.CM_VentasProductos (IdCompania, NumVenta, Cliente, FecVenta, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'V-2026-003', 'Plomeria Martinez', '2026-07-12', NULL, 3120.00, 561.60, 3681.60, 'FACTURADA', 'JRoa', 'CM_VentasProductos', '2026-07-12 11:00:00')
SET @IdVenta3 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_VentasProductosDetalle (IdVenta, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdVenta3, @IdProd5, 8, 225, 18, 324.00, 1800.00),
    (@IdVenta3, @IdProd7, 4, 330, 18, 237.60, 1320.00)

INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd5, 'SALIDA', 8, 'VENTA', @IdVenta3, 'V-2026-003', '2026-07-12 11:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd7, 'SALIDA', 4, 'VENTA', @IdVenta3, 'V-2026-003', '2026-07-12 11:00:00', @IdUsr1, 'JRoa')

INSERT INTO dbo.CM_VentasProductos (IdCompania, NumVenta, Cliente, FecVenta, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'V-2026-004', 'Electricidad Pena', '2026-07-19', NULL, 18300.00, 3294.00, 21594.00, 'FACTURADA', 'JRoa', 'CM_VentasProductos', '2026-07-19 11:00:00')
SET @IdVenta4 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_VentasProductosDetalle (IdVenta, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdVenta4, @IdProd8, 4,  3900, 18, 2808.00, 15600.00),
    (@IdVenta4, @IdProd9, 10, 270,  18, 486.00,  2700.00)

INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd8, 'SALIDA', 4,  'VENTA', @IdVenta4, 'V-2026-004', '2026-07-19 11:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd9, 'SALIDA', 10, 'VENTA', @IdVenta4, 'V-2026-004', '2026-07-19 11:00:00', @IdUsr1, 'JRoa')

-- ajuste manual: conteo fisico (30/07)
INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd6, 'ENTRADA', 5, 'AJUSTE', NULL, 'Ajuste por conteo fisico', '2026-07-30 15:00:00', @IdUsr2, 'mgarcia')

INSERT INTO dbo.CM_VentasProductos (IdCompania, NumVenta, Cliente, FecVenta, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'V-2026-005', 'Pinturas y Acabados JL', '2026-07-28', NULL, 11400.00, 2052.00, 13452.00, 'FACTURADA', 'JRoa', 'CM_VentasProductos', '2026-07-28 11:00:00')
SET @IdVenta5 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_VentasProductosDetalle (IdVenta, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdVenta5, @IdProd10, 12, 950, 18, 2052.00, 11400.00)

INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd10, 'SALIDA', 12, 'VENTA', @IdVenta5, 'V-2026-005', '2026-07-28 11:00:00', @IdUsr1, 'JRoa')

INSERT INTO dbo.CM_VentasProductos (IdCompania, NumVenta, Cliente, FecVenta, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa, FechaUdt)
VALUES (@IdCompania, 'V-2026-006', 'Ferreteria El Progreso', '2026-08-02', NULL, 3270.00, 588.60, 3858.60, 'FACTURADA', 'JRoa', 'CM_VentasProductos', '2026-08-02 11:00:00')
SET @IdVenta6 = SCOPE_IDENTITY()

INSERT INTO dbo.CM_VentasProductosDetalle (IdVenta, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal) VALUES
    (@IdVenta6, @IdProd1, 2, 375, 18, 135.00, 750.00),
    (@IdVenta6, @IdProd3, 4, 270, 18, 194.40, 1080.00),
    (@IdVenta6, @IdProd4, 3, 480, 18, 259.20, 1440.00)

INSERT INTO dbo.CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, IdUsuario, Usuario) VALUES
    (@IdCompania, @IdProd1, 'SALIDA', 2, 'VENTA', @IdVenta6, 'V-2026-006', '2026-08-02 11:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd3, 'SALIDA', 4, 'VENTA', @IdVenta6, 'V-2026-006', '2026-08-02 11:00:00', @IdUsr1, 'JRoa'),
    (@IdCompania, @IdProd4, 'SALIDA', 3, 'VENTA', @IdVenta6, 'V-2026-006', '2026-08-02 11:00:00', @IdUsr1, 'JRoa')

GO

-- ============================================================
-- Calculo de CM_Productos.StockActual usado arriba (partiendo de 0):
--   COD-001 Martillo:        +20 (R1) -3 (V1) -2 (V6)                = 15
--   COD-002 Destornillador:  +30 (R1) +20 (R5) -5 (V1)                = 45
--   COD-003 Cinta Metrica:   +15 (R1) -1 (ajuste) -4 (V6)             = 10
--   COD-004 Llave Inglesa:   +12 (R4) -3 (V6)                         = 9
--   COD-005 Tubo PVC:        +40 (R2) -10 (V2) -8 (V3)                = 22
--   COD-006 Codo PVC:        +100 (R2) -20 (V2) +5 (ajuste)           = 85
--   COD-007 Llave de Paso:   +25 (R2) -5 (V2) -4 (V3)                 = 16
--   COD-008 Cable THHN:      +10 (R3) -4 (V4)                         = 6
--   COD-009 Breaker 20A:     +40 (R3) +15 (R5) -10 (V4)               = 45
--   COD-010 Pintura Latex:   +30 (R4) -12 (V5)                        = 18
-- ============================================================
