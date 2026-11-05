-- Datos de [dbo].[Agencias] de dbAsodumihaPro (2 filas), generado 2026-10-11
-- Multiples filas por INSERT (lotes de 1000). Ejecutar en una tabla vacia: duplicados fallan por llave.
SET IDENTITY_INSERT [dbo].[Agencias] ON;
GO
INSERT INTO [dbo].[Agencias] ([IdAgencia], [IdCompania], [Nombre], [Direccion], [Telefono], [Estado]) VALUES
    (1, 1, N'MUNICIPIO DE NIGUA', N'CALLE NIGUA 1', N'8095550101', N'A'),
    (2, 1, N'PARQUE ENRIQUILLO', N'SANTO DOMINGO', N'8095550202', N'A');
GO
SET IDENTITY_INSERT [dbo].[Agencias] OFF;
GO
