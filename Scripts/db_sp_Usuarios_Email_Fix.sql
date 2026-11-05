/*
  Fix: la tabla dbo.Usuarios cambio las columnas
         Correo           -> Email
         CoreoNormalizado -> EmailNormalizado   (ambas NOT NULL)
       y NombreUsr paso a nvarchar(60).
  Los SP sp_Usuarios_* seguian usando los nombres viejos y fallaban.
  Los parametros tambien se renombran a @Email / @EmailNormalizado
  (el .vb ya llamaba a @CorreoNormalizado, que nunca coincidio con @CoreoNormalizado).
  Los llamadores .vb se actualizaron en el mismo cambio (amd_Usuarios.aspx.vb).
*/

CREATE OR ALTER PROCEDURE [dbo].[sp_Usuarios_list]
(
    @IdUsuario int
)
AS
BEGIN
    SELECT t.IdUsuario,
           t.IdAgencia,
           t.NombreUsr,
           t.Password,
           t.Email,
           t.EmailNormalizado,
           t.Estado,
           e.DescEstado
      FROM dbo.Usuarios t INNER JOIN viE_Estados e ON t.Estado = e.IdEstado
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Usuarios_edit]
(
    @IdUsuario int
)
AS
BEGIN
    SELECT t.IdUsuario,
           t.IdAgencia,
           t.NombreUsr,
           t.Password,
           t.Email,
           t.EmailNormalizado,
           t.Estado,
           e.DescEstado
      FROM dbo.Usuarios t INNER JOIN viE_Estados e ON t.Estado = e.IdEstado
     WHERE t.IdUsuario = @IdUsuario
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Usuarios_mant]
(
    @IdUsuario        int,
    @IdAgencia        int,
    @NombreUsr        nvarchar(60),
    @Password         nvarchar(Max),
    @Email            nvarchar(512),
    @EmailNormalizado nvarchar(512),
    @Estado           nchar(1)
)
AS
BEGIN
  BEGIN TRY
    BEGIN TRANSACTION

     IF (SELECT COUNT(1) FROM [dbo].[Usuarios] WHERE IdUsuario = @IdUsuario) = 0 BEGIN
        INSERT INTO dbo.Usuarios
               (IdAgencia, NombreUsr, Password, Email, EmailNormalizado, Estado)
        VALUES (@IdAgencia, @NombreUsr, @Password, @Email, @EmailNormalizado, @Estado)
     END
     ELSE BEGIN
        UPDATE dbo.Usuarios
           SET IdAgencia = @IdAgencia
             , NombreUsr = @NombreUsr
             , Password = @Password
             , Email = @Email
             , EmailNormalizado = @EmailNormalizado
             , Estado = @Estado
         WHERE IdUsuario = @IdUsuario
     END

     COMMIT TRANSACTION;
     RETURN 0;

   END TRY
   BEGIN CATCH
        IF @@TRANCOUNT > 0
           ROLLBACK TRANSACTION;

        INSERT INTO [dbo].[Mensajes]
        VALUES (USER, GETDATE(), 'sp_Usuarios_mant', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

        RETURN @@Error
   END CATCH
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Usuarios_insert]
(
    @IdUsuario        int,
    @IdAgencia        int,
    @NombreUsr        nvarchar(60),
    @Password         nvarchar(Max),
    @Email            nvarchar(512),
    @EmailNormalizado nvarchar(512),
    @Estado           nchar(1)
)
AS
BEGIN
  BEGIN TRY
    BEGIN TRANSACTION
        INSERT INTO dbo.Usuarios
               (IdAgencia, NombreUsr, Password, Email, EmailNormalizado, Estado)
        VALUES (@IdAgencia, @NombreUsr, @Password, @Email, @EmailNormalizado, @Estado)
    COMMIT TRANSACTION;
    RETURN 0;
   END TRY
   BEGIN CATCH
        IF @@TRANCOUNT > 0
           ROLLBACK TRANSACTION;

        INSERT INTO [dbo].[Mensajes]
        VALUES (USER, GETDATE(), 'sp_Usuarios_insert', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

        RETURN @@Error
   END CATCH
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Usuarios_update]
(
    @IdUsuario        int,
    @IdAgencia        int,
    @NombreUsr        nvarchar(60),
    @Password         nvarchar(Max),
    @Email            nvarchar(512),
    @EmailNormalizado nvarchar(512),
    @Estado           nchar(1)
)
AS
BEGIN
  BEGIN TRY
    BEGIN TRANSACTION
        UPDATE dbo.Usuarios
           SET IdAgencia = @IdAgencia
             , NombreUsr = @NombreUsr
             , Password = @Password
             , Email = @Email
             , EmailNormalizado = @EmailNormalizado
             , Estado = @Estado
         WHERE IdUsuario = @IdUsuario
    COMMIT TRANSACTION;
    RETURN 0;
   END TRY
   BEGIN CATCH
        IF @@TRANCOUNT > 0
           ROLLBACK TRANSACTION;

        INSERT INTO [dbo].[Mensajes]
        VALUES (USER, GETDATE(), 'sp_Usuarios_update', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

        RETURN @@Error
   END CATCH
END
GO
