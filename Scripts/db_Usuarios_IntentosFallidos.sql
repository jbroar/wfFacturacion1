/*
  Bloqueo de usuarios por intentos fallidos de login (Main.aspx).
  - Usuarios.IntentosFallidos: cuenta los intentos fallidos consecutivos; al llegar a 3
    el login pasa Estado a 'S' (Suspendido). Se reinicia en un login correcto.
  - sp_Usuarios_est: al reactivar un usuario ('A') tambien reinicia el contador.
  Ejecutar con sqlcmd -I en la base que use el Web.config.
*/
IF COL_LENGTH('dbo.Usuarios', 'IntentosFallidos') IS NULL
    ALTER TABLE dbo.Usuarios ADD IntentosFallidos int NOT NULL CONSTRAINT DF_Usuarios_IntentosFallidos DEFAULT (0);
GO

ALTER PROCEDURE [dbo].[sp_Usuarios_est]
(
        @IdUsuario      int,
        @Estado         nchar(1)
)
AS
BEGIN
  BEGIN TRY
    BEGIN TRANSACTION
          UPDATE dbo.Usuarios
             SET Estado = @Estado
               , IntentosFallidos = CASE WHEN @Estado = 'A' THEN 0 ELSE IntentosFallidos END
           WHERE IdUsuario = @IdUsuario
     COMMIT TRANSACTION;
     RETURN 0;
   END TRY
   BEGIN CATCH
        IF @@TRANCOUNT > 0
           ROLLBACK TRANSACTION;
        INSERT INTO [dbo].[Mensajes]
        VALUES (USER, GETDATE(), 'sp_Usuarios_est', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')
        RETURN @@Error
   END CATCH
   RETURN 0
END
GO
