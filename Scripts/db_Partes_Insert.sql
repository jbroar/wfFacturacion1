-- Datos de dbo.Partes de dbAsodumihaPro (generado 2026-10-11, 14 filas)
-- Idempotente: no inserta filas cuya (IdCompania, IdParte) ya exista

IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'1001')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'1001', N'GASOIL', 1, 160.00, 192.00, 10000.0, 15000.0, 44352.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'1002')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'1002', N'GASOIL CREDITO', 1, 160.00, 192.00, 10.0, 15.0, 100.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'2001')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'2001', N'GOMAS', 4, 8500.00, 9250.00, 10.0, 15.0, 54.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'2002')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'2002', N'GOMAS 2002', 4, 9000.00, 10500.00, 10.0, 15.0, 18.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'2003')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'2003', N'GOMAS 2003', 4, 9500.00, 11000.00, 10.0, 15.0, 18.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'4001')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'4001', N'ACEITES', 1, 140.00, 155.00, 10.0, 15.0, 58.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'4002')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'4002', N'ACEITE 4002', 1, 150.00, 160.00, 10.0, 15.0, 11.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'4003')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'4003', N'ACEITE 4003', 1, 160.00, 180.00, 10.0, 15.0, 39.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'5001')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'5001', N'BATERIAS', 4, 11500.00, 12000.00, 10.0, 15.0, 12.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'6001')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'6001', N'FILTROS', 4, 300.00, 340.00, 10.0, 15.0, 13.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'6002')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'6002', N'FILTROS 6002', 4, 310.00, 350.00, 10.0, 15.0, 18.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'6003')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'6003', N'FILTROS 6003', 4, 350.00, 400.00, 10.0, 15.0, -5.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'9991')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'9991', N'CONTROL', 3, 1.00, 0.00, 10.0, 15.0, 100.0, N'A');
IF NOT EXISTS (SELECT 1 FROM [dbo].[Partes] WHERE IdCompania = 1 AND IdParte = N'9999')
    INSERT INTO [dbo].[Partes] (IdCompania, IdParte, Descripcion, TipMedida, PrecioCompra, PrecioVenta, CantMinima, CantReorden, CantExistente, Estado) VALUES (1, N'9999', N'RODAJE', 1, 0.00, 0.00, 10.0, 15.0, 100.0, N'A');
