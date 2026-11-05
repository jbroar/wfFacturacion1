-- Datos de [dbo].[igTiposDocumentos] de dbAsodumihaPro (4 filas), generado 2026-10-11
-- Multiples filas por INSERT (lotes de 1000). Ejecutar en una tabla vacia: duplicados fallan por llave.
SET IDENTITY_INSERT [dbo].[igTiposDocumentos] ON;
GO
INSERT INTO [dbo].[igTiposDocumentos] ([Id], [IdTipDoc], [Descripcion], [Estado]) VALUES
    (1, N'DP', N'Depositos', 1),
    (2, N'CK', N'Cheque', 1),
    (3, N'NC', N'Nota de Credito', 1),
    (4, N'ND', N'Nota de Debito', 1);
GO
SET IDENTITY_INSERT [dbo].[igTiposDocumentos] OFF;
GO
