
INSERT INTO [dbo].[Usuarios] VALUES ('admin', 'jroa1961@gmail.com', 'JROA1961@GMAIL.COM', 'admin', 1, 'A')
INSERT INTO [dbo].[Usuarios] VALUES ('daniel', 'daniel@asodumiha.com', 'DANIEL@ASODUMIHA.COM', '123', 1, 'A')
INSERT INTO [dbo].[Usuarios] VALUES ('nancy', 'nancy@asodumiha.com', 'NANCY@ASODUMIHA.COM', '456', 1, 'A')
INSERT INTO [dbo].[Usuarios] VALUES ('Estephany', 'Enriquillo@aodumiha.com', 'ENRIQUILLO@ASODUMIHA.COM', '789', 2, 'A')
GO

INSERT INTO [dbo].[UsuariosApp] ([IdUsuario], [IdAplicacion], [Estado]) VALUES
    (1, 1, N'A'),
    (1, 2, N'A'),
    (1, 4, N'A'),
    (1, 6, N'A'),
    (2, 1, N'A'),
    (2, 2, N'A'),
    (2, 4, N'A'),
    (2, 6, N'A'),
    (3, 5, N'A'),
    (3, 6, N'A'),
    (4, 1, N'A'),
    (4, 2, N'A'),
    (4, 3, N'A'),
    (4, 4, N'A'),
    (4, 5, N'A'),
    (4, 6, N'A');
GO

