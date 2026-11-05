-- Datos de [dbo].[IgBancos] de dbAsodumihaPro (2 filas), generado 2026-10-11
-- Multiples filas por INSERT (lotes de 1000). Ejecutar en una tabla vacia: duplicados fallan por llave.
SET IDENTITY_INSERT [dbo].[IgBancos] ON;
GO
INSERT INTO [dbo].[IgBancos] ([IdBanco], [Codigo], [Nombre], [Estado]) VALUES
    (1, N'1', N'Banco Popular', N'A'),
    (2, N'2', N'BanReservas', N'A');
GO
SET IDENTITY_INSERT [dbo].[IgBancos] OFF;
GO
