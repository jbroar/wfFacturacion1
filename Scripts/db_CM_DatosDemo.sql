/*
  Datos ficticios para demostracion del modulo de Compras/Inventario (CM).
  Empresa de transporte de pasajeros: aceites, gomas, filtros, baterias, correas, liquidos.

  Carga: 2 suplidores, 6 categorias, 9 marcas, 20 productos, 4 ordenes de compra
  (2 RECIBIDA, 1 APROBADA, 1 BORRADOR), 2 recepciones, 7 ventas (6 FACTURADA, 1 BORRADOR)
  y los movimientos de stock correspondientes. StockActual se calcula desde los movimientos.

  Uso: sqlcmd -S DESKTOP-UVDLFBO -d AsodumihaPro -I -i db_CM_DatosDemo.sql
  Se detiene si ya hay ordenes de compra o suplidores cargados (no duplica datos).
  Elimina el producto de prueba ZZ-TEST (y sus movimientos) si existe.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

BEGIN TRAN;

DECLARE @Cia INT = 1, @Usr VARCHAR(50) = 'admin', @Prg VARCHAR(50) = 'DatosDemo';

IF EXISTS (SELECT 1 FROM Suplidores) OR EXISTS (SELECT 1 FROM CM_OrdenesCompra)
BEGIN
    RAISERROR('Ya existen suplidores u ordenes de compra: no se cargan los datos demo.', 16, 1);
    ROLLBACK; RETURN;
END

-- Limpiar producto de prueba
DELETE FROM CM_MovimientosStock WHERE IdProducto IN (SELECT IdProducto FROM CM_Productos WHERE Codigo = 'ZZ-TEST');
DELETE FROM CM_Productos WHERE Codigo = 'ZZ-TEST';

-- Suplidores
INSERT INTO Suplidores (nombreCompania, direccion, Telefono, Celular, Contacto, Estado, RNC) VALUES
 ('Repuestos Dominicana SRL',        'Av. Winston Churchill 45, Santo Domingo', '809-555-1001', '829-555-1001', 'Carlos Mendez',  'A', '130123456'),
 ('Distribuidora Rodaje Express SRL','Av. 27 de Febrero 200, Santo Domingo',    '809-555-1003', '849-555-1003', 'Luis Ramirez',   'A', '131987654');

DECLARE @S1 INT = (SELECT Id FROM Suplidores WHERE nombreCompania LIKE 'Repuestos Dominicana%');
DECLARE @S2 INT = (SELECT Id FROM Suplidores WHERE nombreCompania LIKE 'Distribuidora Rodaje%');

-- Categorias y marcas
INSERT INTO CM_CategoriasProductos (IdCompania, Descripcion, Estado) VALUES
 (@Cia,'Aceites y Lubricantes','A'),(@Cia,'Gomas','A'),(@Cia,'Filtros','A'),
 (@Cia,'Baterias','A'),(@Cia,'Correas','A'),(@Cia,'Liquidos y Fluidos','A');

INSERT INTO CM_MarcasProductos (IdCompania, Descripcion, Estado) VALUES
 (@Cia,'Mobil','A'),(@Cia,'Shell','A'),(@Cia,'Michelin','A'),(@Cia,'Bridgestone','A'),(@Cia,'Bosch','A'),
 (@Cia,'Fram','A'),(@Cia,'Gates','A'),(@Cia,'Prestone','A'),(@Cia,'LTH','A');

-- Productos (stock en 0; se calcula al final desde los movimientos)
CREATE TABLE #P (Codigo VARCHAR(30), Descripcion VARCHAR(150), Cat VARCHAR(100), Marca VARCHAR(100),
                 Med VARCHAR(10), Compra DECIMAL(18,2), Venta DECIMAL(18,2), Minimo DECIMAL(18,2), Reorden DECIMAL(18,2));
INSERT INTO #P VALUES
 ('ACE-001','Aceite Motor Diesel 15W-40 (Galon)',        'Aceites y Lubricantes','Mobil',      'GAL',1450,1950,10,20),
 ('ACE-002','Aceite Motor Diesel 15W-40 (Cubeta 5 Gal)', 'Aceites y Lubricantes','Mobil',      'CUB',6900,8900, 4, 8),
 ('ACE-003','Aceite Hidraulico ATF Dexron (Galon)',      'Aceites y Lubricantes','Shell',      'GAL',1300,1750, 5,10),
 ('ACE-004','Aceite de Transmision 80W-90 (Galon)',      'Aceites y Lubricantes','Shell',      'GAL',1550,2100, 5,10),
 ('GOM-001','Goma 295/80R22.5 Direccional',              'Gomas','Michelin',    'UND',21500,27800,4, 8),
 ('GOM-002','Goma 11R22.5 Traccion',                     'Gomas','Bridgestone', 'UND',19800,25500,4, 8),
 ('GOM-003','Goma 215/75R17.5 Minibus',                  'Gomas','Bridgestone', 'UND',12800,16900,4, 8),
 ('GOM-004','Goma 315/80R22.5 Autobus',                  'Gomas','Michelin',    'UND',24500,31500,4, 8),
 ('FIL-001','Filtro de Aceite Motor Diesel',             'Filtros','Fram',      'UND', 480, 750,10,20),
 ('FIL-002','Filtro de Combustible Separador',           'Filtros','Bosch',     'UND', 620, 950,10,20),
 ('FIL-003','Filtro de Aire Autobus',                    'Filtros','Bosch',     'UND', 890,1350, 8,16),
 ('BAT-001','Bateria 12V 31H 950 CCA',                   'Baterias','Bosch',    'UND',7200,9800, 3, 6),
 ('BAT-002','Bateria 12V 27H 750 CCA',                   'Baterias','LTH',      'UND',5900,7900, 3, 6),
 ('COR-001','Correa Serpentina 8PK 2100',                'Correas','Gates',     'UND', 950,1450, 5,10),
 ('COR-002','Correa de Ventilador A-52',                 'Correas','Gates',     'UND', 420, 690, 5,10),
 ('COR-003','Correa de Alternador B-60',                 'Correas','Gates',     'UND', 510, 790, 5,10),
 ('LIQ-001','Liquido de Frenos DOT 4 (Galon)',           'Liquidos y Fluidos','Prestone','GAL', 980,1450,6,12),
 ('LIQ-002','Liquido de Frenos DOT 3 (Botella 12 oz)',   'Liquidos y Fluidos','Prestone','UND', 190, 320,10,20),
 ('LIQ-003','Agua de Bateria Destilada (Galon)',         'Liquidos y Fluidos','Prestone','GAL',  95, 175,10,20),
 ('LIQ-004','Refrigerante Concentrado (Galon)',          'Liquidos y Fluidos','Prestone','GAL', 640, 980, 8,16);

INSERT INTO CM_Productos (IdCompania, Codigo, Descripcion, IdCategoria, IdMarca, TipMedida, PrecioCompra, PrecioVenta,
                          ITBIS, StockMinimo, StockReorden, StockActual, Estado, Usuario, Programa)
SELECT @Cia, p.Codigo, p.Descripcion, c.IdCategoria, m.IdMarca, p.Med, p.Compra, p.Venta, 18, p.Minimo, p.Reorden, 0, 'A', @Usr, @Prg
FROM #P p
JOIN CM_CategoriasProductos c ON c.Descripcion = p.Cat AND c.IdCompania = @Cia
JOIN CM_MarcasProductos m ON m.Descripcion = p.Marca AND m.IdCompania = @Cia;

-- Ordenes de compra: (NumOrden, suplidor, fecha, estado, observacion)
CREATE TABLE #OC (Num VARCHAR(20), Sup INT, Fec DATE, Est VARCHAR(20), Obs VARCHAR(500));
INSERT INTO #OC VALUES
 ('OC-2026-001',@S1,'2026-10-05','RECIBIDA','Reposicion mensual de aceites, filtros y correas'),
 ('OC-2026-002',@S2,'2026-10-12','RECIBIDA','Gomas, baterias y liquidos para la flotilla'),
 ('OC-2026-003',@S1,'2026-11-10','APROBADA','Pedido urgente de aceite y filtros'),
 ('OC-2026-004',@S2,'2026-11-13','BORRADOR','Gomas y baterias - pendiente de aprobacion');

CREATE TABLE #OCD (Num VARCHAR(20), Codigo VARCHAR(30), Cant DECIMAL(18,2));
INSERT INTO #OCD VALUES
 ('OC-2026-001','ACE-001',60),('OC-2026-001','ACE-002',20),('OC-2026-001','FIL-001',40),('OC-2026-001','FIL-002',30),
 ('OC-2026-001','FIL-003',30),('OC-2026-001','COR-001',15),('OC-2026-001','COR-002',15),('OC-2026-001','COR-003',12),
 ('OC-2026-002','GOM-001',16),('OC-2026-002','GOM-002',12),('OC-2026-002','GOM-003',8),('OC-2026-002','GOM-004',8),
 ('OC-2026-002','BAT-001',10),('OC-2026-002','BAT-002',8),('OC-2026-002','LIQ-001',24),('OC-2026-002','LIQ-002',30),
 ('OC-2026-002','LIQ-003',40),('OC-2026-002','LIQ-004',20),('OC-2026-002','ACE-003',20),('OC-2026-002','ACE-004',15),
 ('OC-2026-003','ACE-001',40),('OC-2026-003','FIL-001',30),('OC-2026-003','COR-001',10),
 ('OC-2026-004','GOM-001',8),('OC-2026-004','BAT-001',6);

INSERT INTO CM_OrdenesCompra (IdCompania, NumOrden, IdSuplidor, FecOrden, FecVencimiento, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa)
SELECT @Cia, Num, Sup, Fec, DATEADD(DAY,30,Fec), Obs, 0, 0, 0, Est, @Usr, @Prg FROM #OC;

INSERT INTO CM_OrdenesCompraDetalle (IdOrden, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal)
SELECT o.IdOrden, p.IdProducto, d.Cant, p.PrecioCompra, 18,
       ROUND(d.Cant*p.PrecioCompra*0.18,2), ROUND(d.Cant*p.PrecioCompra,2)
FROM #OCD d
JOIN CM_OrdenesCompra o ON o.NumOrden = d.Num AND o.IdCompania = @Cia
JOIN CM_Productos p ON p.Codigo = d.Codigo AND p.IdCompania = @Cia;

UPDATE o SET SubTotal = x.S, TotalITBIS = x.I, Total = x.S + x.I
FROM CM_OrdenesCompra o
JOIN (SELECT IdOrden, SUM(Subtotal) S, SUM(MontoITBIS) I FROM CM_OrdenesCompraDetalle GROUP BY IdOrden) x ON x.IdOrden = o.IdOrden;

-- Recepciones completas de las ordenes 001 y 002
INSERT INTO CM_Recepciones (IdCompania, NumRecepcion, IdOrden, IdSuplidor, FecRecepcion, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa)
SELECT @Cia, 'REC-2026-00' + RIGHT(o.NumOrden,1), o.IdOrden, o.IdSuplidor,
       CASE o.NumOrden WHEN 'OC-2026-001' THEN '2026-10-08' ELSE '2026-10-16' END,
       'Recepcion completa de ' + o.NumOrden, o.SubTotal, o.TotalITBIS, o.Total, 'COMPLETA', @Usr, @Prg
FROM CM_OrdenesCompra o WHERE o.NumOrden IN ('OC-2026-001','OC-2026-002') AND o.IdCompania = @Cia;

INSERT INTO CM_RecepcionesDetalle (IdRecepcion, IdProducto, CantOrdenada, CantRecibida, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal)
SELECT r.IdRecepcion, d.IdProducto, d.Cantidad, d.Cantidad, d.PrecioUnit, d.PorcITBIS, d.MontoITBIS, d.Subtotal
FROM CM_Recepciones r JOIN CM_OrdenesCompraDetalle d ON d.IdOrden = r.IdOrden WHERE r.IdCompania = @Cia;

INSERT INTO CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, Usuario)
SELECT @Cia, d.IdProducto, 'ENTRADA', d.CantRecibida, 'RECEPCION', r.IdRecepcion, r.NumRecepcion, r.FecRecepcion, @Usr
FROM CM_Recepciones r JOIN CM_RecepcionesDetalle d ON d.IdRecepcion = r.IdRecepcion WHERE r.IdCompania = @Cia;

-- Ventas
CREATE TABLE #V (Num VARCHAR(20), Cliente VARCHAR(150), Fec DATE, Est VARCHAR(20), Obs VARCHAR(500));
INSERT INTO #V VALUES
 ('V-2026-001','Ficha 07 - Pedro Martinez','2026-10-20','FACTURADA','Mantenimiento preventivo'),
 ('V-2026-002','Ficha 15 - Luis Gomez','2026-10-24','FACTURADA','Cambio de gomas direccionales'),
 ('V-2026-003','Ficha 21 - Rafael Santos','2026-10-29','FACTURADA','Cambio de bateria'),
 ('V-2026-004','Ficha 03 - Jose Almonte','2026-11-03','FACTURADA','Correas y aceite'),
 ('V-2026-005','Ficha 18 - Miguel Rosario','2026-11-07','FACTURADA','Gomas y aceite de motor'),
 ('V-2026-006','Ficha 09 - Carlos Reyes','2026-11-12','FACTURADA','Revision general de unidad'),
 ('V-2026-007','Ficha 12 - Juan Perez','2026-11-14','BORRADOR','Pendiente de confirmar');

CREATE TABLE #VD (Num VARCHAR(20), Codigo VARCHAR(30), Cant DECIMAL(18,2));
INSERT INTO #VD VALUES
 ('V-2026-001','ACE-001',4),('V-2026-001','FIL-001',2),('V-2026-001','FIL-002',1),
 ('V-2026-002','GOM-001',4),('V-2026-002','GOM-002',2),
 ('V-2026-003','BAT-001',2),('V-2026-003','LIQ-003',3),('V-2026-003','LIQ-001',2),
 ('V-2026-004','COR-001',3),('V-2026-004','COR-002',2),('V-2026-004','ACE-002',2),
 ('V-2026-005','GOM-001',6),('V-2026-005','GOM-003',4),('V-2026-005','ACE-001',12),
 ('V-2026-006','GOM-001',4),('V-2026-006','BAT-002',6),('V-2026-006','LIQ-004',5),('V-2026-006','ACE-001',20),
 ('V-2026-007','ACE-001',5),('V-2026-007','FIL-003',2);

INSERT INTO CM_VentasProductos (IdCompania, NumVenta, Cliente, FecVenta, Observacion, SubTotal, TotalITBIS, Total, Estado, Usuario, Programa)
SELECT @Cia, Num, Cliente, Fec, Obs, 0, 0, 0, Est, @Usr, @Prg FROM #V;

INSERT INTO CM_VentasProductosDetalle (IdVenta, IdProducto, Cantidad, PrecioUnit, PorcITBIS, MontoITBIS, Subtotal)
SELECT v.IdVenta, p.IdProducto, d.Cant, p.PrecioVenta, 18,
       ROUND(d.Cant*p.PrecioVenta*0.18,2), ROUND(d.Cant*p.PrecioVenta,2)
FROM #VD d
JOIN CM_VentasProductos v ON v.NumVenta = d.Num AND v.IdCompania = @Cia
JOIN CM_Productos p ON p.Codigo = d.Codigo AND p.IdCompania = @Cia;

UPDATE v SET SubTotal = x.S, TotalITBIS = x.I, Total = x.S + x.I
FROM CM_VentasProductos v
JOIN (SELECT IdVenta, SUM(Subtotal) S, SUM(MontoITBIS) I FROM CM_VentasProductosDetalle GROUP BY IdVenta) x ON x.IdVenta = v.IdVenta;

-- Solo las ventas facturadas descuentan inventario
INSERT INTO CM_MovimientosStock (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, Usuario)
SELECT @Cia, d.IdProducto, 'SALIDA', d.Cantidad, 'VENTA', v.IdVenta, v.NumVenta, v.FecVenta, @Usr
FROM CM_VentasProductos v JOIN CM_VentasProductosDetalle d ON d.IdVenta = v.IdVenta
WHERE v.IdCompania = @Cia AND v.Estado = 'FACTURADA';

-- Stock actual = entradas - salidas
UPDATE p SET StockActual = ISNULL((SELECT SUM(CASE m.Tipo WHEN 'ENTRADA' THEN m.Cantidad ELSE -m.Cantidad END)
                                   FROM CM_MovimientosStock m WHERE m.IdProducto = p.IdProducto), 0)
FROM CM_Productos p WHERE p.IdCompania = @Cia;

COMMIT;
GO

-- Resumen
SELECT 'Suplidores' T, COUNT(*) N FROM Suplidores UNION ALL
SELECT 'Productos', COUNT(*) FROM CM_Productos UNION ALL
SELECT 'OrdenesCompra', COUNT(*) FROM CM_OrdenesCompra UNION ALL
SELECT 'Recepciones', COUNT(*) FROM CM_Recepciones UNION ALL
SELECT 'Ventas', COUNT(*) FROM CM_VentasProductos UNION ALL
SELECT 'Movimientos', COUNT(*) FROM CM_MovimientosStock;
GO
