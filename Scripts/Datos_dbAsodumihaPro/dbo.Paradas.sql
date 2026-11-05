-- Datos de [dbo].[Paradas] de dbAsodumihaPro (2 filas), generado 2026-10-11
-- Multiples filas por INSERT (lotes de 1000). Ejecutar en una tabla vacia: duplicados fallan por llave.
SET IDENTITY_INSERT [dbo].[Paradas] ON;
GO
INSERT INTO [dbo].[Paradas] ([IdParada], [Nombre], [IdCompania], [Estado]) VALUES
    (1, N'NIGUA', 1, N'A'),
    (2, N'PARQUE ENRIQUILLO', 1, N'A');
GO
SET IDENTITY_INSERT [dbo].[Paradas] OFF;
GO
