-- Datos de [dbo].[FacturaSecuenciasMensuales] de dbAsodumihaPro (4 filas), generado 2026-10-11
-- Multiples filas por INSERT (lotes de 1000). Ejecutar en una tabla vacia: duplicados fallan por llave.
SET IDENTITY_INSERT [dbo].[FacturaSecuenciasMensuales] ON;
GO
INSERT INTO [dbo].[FacturaSecuenciasMensuales] ([IdFacturaSecuenciaMensual], [IdCompania], [Modulo], [Anio], [Mes], [UltimaSecuencia], [FechaCrea], [FechaModifica], [UsuarioModifica]) VALUES
    (3, 1, N'ENVIOFAC', 26, 10, 22, '2026-10-04T14:19:05.287', '2026-10-04T16:23:15.437', N'daniel'),
    (4, 1, N'ENVIOREC', 26, 10, 17, '2026-10-04T14:30:25.763', '2026-10-04T16:25:19.613', N'Estephany'),
    (5, 1, N'ENVIO', 26, 10, 4, '2026-10-04T15:40:25.870', '2026-10-04T16:22:56.450', N'daniel'),
    (6, 1, N'COMBUSTIBLE', 26, 10, 1, '2026-10-11T14:55:07.463', '2026-10-11T14:55:07.463', N'admin');
GO
SET IDENTITY_INSERT [dbo].[FacturaSecuenciasMensuales] OFF;
GO
