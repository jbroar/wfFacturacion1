/*
  Un email no puede repetirse entre usuarios (regla tambien validada en amd_Usuarios.aspx).
  Indice unico sobre EmailNormalizado (nvarchar(512) = 1024 bytes, dentro del limite de 1700 de un indice no agrupado).
  Falla si ya existen emails duplicados: en ese caso corregirlos antes de ejecutar.
  Ejecutar con sqlcmd -I en la base que use el Web.config.
*/
IF EXISTS (SELECT 1 FROM dbo.Usuarios GROUP BY EmailNormalizado HAVING COUNT(*) > 1)
BEGIN
    RAISERROR('Existen emails duplicados en Usuarios; corrijalos antes de crear el indice unico.', 16, 1);
    RETURN;
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.Usuarios') AND name = 'UX_Usuarios_EmailNormalizado')
    CREATE UNIQUE NONCLUSTERED INDEX UX_Usuarios_EmailNormalizado ON dbo.Usuarios (EmailNormalizado);
GO
