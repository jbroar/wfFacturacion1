-- Datos de [dbo].[IgTiposCuentas] de dbAsodumihaPro (4 filas), generado 2026-10-11
-- Multiples filas por INSERT (lotes de 1000). Ejecutar en una tabla vacia: duplicados fallan por llave.
SET IDENTITY_INSERT [dbo].[IgTiposCuentas] ON;
GO
INSERT INTO [dbo].[IgTiposCuentas] ([Id], [Nombre], [UsuarioId], [Orden], [Estado]) VALUES
    (1, N'Efectiivo', 1, 1, 1),
    (2, N'Cuenta Banco', 1, 1, 1),
    (3, N'Prestamo', 1, 2, 1),
    (4, N'Tarjeta', 1, 2, 1);
GO
SET IDENTITY_INSERT [dbo].[IgTiposCuentas] OFF;
GO
