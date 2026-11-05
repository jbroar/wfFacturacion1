-- Datos de [dbo].[IgGrupos] de dbAsodumihaPro (2 filas), generado 2026-10-11
-- Multiples filas por INSERT (lotes de 1000). Ejecutar en una tabla vacia: duplicados fallan por llave.
SET IDENTITY_INSERT [dbo].[IgGrupos] ON;
GO
INSERT INTO [dbo].[IgGrupos] ([Id], [Descripcion], [IdCompania], [Estado]) VALUES
    (1, N'INGRESOS', 1, 1),
    (2, N'GASTOS', 1, 1);
GO
SET IDENTITY_INSERT [dbo].[IgGrupos] OFF;
GO
