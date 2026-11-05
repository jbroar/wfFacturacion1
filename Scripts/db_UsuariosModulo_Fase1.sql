-- ============================================================
-- MODULO DE USUARIOS - Fase 1: Cambios en Base de Datos
-- Ejecutar en la base de datos de la aplicacion wfFacturacion
-- Requiere que el schema [posversion] y sus tablas AspNet*
-- ya existan (creadas por ASP.NET Identity).
-- ============================================================


-- ============================================================
-- PASO 1: Columna IdAspNetUser en tabla Recibos
-- Almacena el Id del cajero que realizó el cobro
-- ============================================================
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Recibos')
      AND name = 'IdAspNetUser'
)
BEGIN
    ALTER TABLE dbo.Recibos
        ADD IdAspNetUser NVARCHAR(450) NULL;
    PRINT 'OK: Columna IdAspNetUser agregada a dbo.Recibos.';
END
ELSE
    PRINT 'INFO: Columna IdAspNetUser ya existe en dbo.Recibos.';
GO


-- ============================================================
-- PASO 2: Roles de la aplicacion
-- Administrador : acceso total
-- Cajero        : solo programas de cobros
-- ============================================================

-- Detectar si el schema de Identity es v2 (sin NormalizedName)
-- o v3 (con NormalizedName y ConcurrencyStamp)
DECLARE @tieneNormalized BIT = 0;
IF EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('[posversion].[AspNetRoles]')
      AND name = 'NormalizedName'
)
    SET @tieneNormalized = 1;

-- Rol Administrador
IF NOT EXISTS (SELECT 1 FROM [posversion].[AspNetRoles] WHERE Name = 'Administrador')
BEGIN
    IF @tieneNormalized = 1
        INSERT INTO [posversion].[AspNetRoles] (Id, Name, NormalizedName, ConcurrencyStamp)
        VALUES (LOWER(NEWID()), 'Administrador', 'ADMINISTRADOR', LOWER(NEWID()));
    ELSE
        INSERT INTO [posversion].[AspNetRoles] (Id, Name)
        VALUES (LOWER(NEWID()), 'Administrador');
    PRINT 'OK: Rol Administrador creado.';
END
ELSE
    PRINT 'INFO: Rol Administrador ya existe.';

-- Rol Cajero
IF NOT EXISTS (SELECT 1 FROM [posversion].[AspNetRoles] WHERE Name = 'Cajero')
BEGIN
    IF @tieneNormalized = 1
        INSERT INTO [posversion].[AspNetRoles] (Id, Name, NormalizedName, ConcurrencyStamp)
        VALUES (LOWER(NEWID()), 'Cajero', 'CAJERO', LOWER(NEWID()));
    ELSE
        INSERT INTO [posversion].[AspNetRoles] (Id, Name)
        VALUES (LOWER(NEWID()), 'Cajero');
    PRINT 'OK: Rol Cajero creado.';
END
ELSE
    PRINT 'INFO: Rol Cajero ya existe.';
GO


-- ============================================================
-- PASO 3: Stored Procedure sp_Recibos_Mant
-- Agregar el parametro @IdAspNetUser al SP existente.
--
-- INSTRUCCIONES PARA EL DBA:
--   1. Abrir el SP existente sp_Recibos_Mant
--   2. Agregar al final de la lista de parametros:
--        @IdAspNetUser NVARCHAR(450) = NULL
--   3. En el INSERT de la tabla Recibos agregar:
--        columna:  IdAspNetUser
--        valor:    @IdAspNetUser
--   4. En el UPDATE de la tabla Recibos agregar:
--        IdAspNetUser = @IdAspNetUser
--
-- Plantilla de referencia (adaptar al cuerpo real del SP):
-- ============================================================

-- ALTER PROCEDURE [dbo].[sp_Recibos_Mant]
--     @pAccion      VARCHAR(10),
--     @pPrograma    VARCHAR(50),
--     @pFecha       DATE,
--     @IdCompania   INT,
--     @IdRecibo     INT,
--     @FecRecibo    VARCHAR(20),
--     @IdFicha      VARCHAR(20),
--     @Importe      DECIMAL(18,2),
--     @Comentario   VARCHAR(200),
--     @TipPago      INT,
--     @Estado       CHAR(1),
--     @IdAgencia    INT,
--     @IdUsuario    INT,
--     @IdAspNetUser NVARCHAR(450) = NULL    -- << NUEVO PARAMETRO
-- AS
-- BEGIN
--     ...
--     -- En el INSERT:
--     INSERT INTO Recibos (..., IdAspNetUser)
--     VALUES (..., @IdAspNetUser)
--     ...
-- END
-- GO


-- ============================================================
-- PASO 4: Vista para consultar usuarios con sus roles
-- Facilita la administracion desde la interfaz web
-- ============================================================
IF OBJECT_ID('[posversion].[vw_UsuariosRoles]', 'V') IS NOT NULL
    DROP VIEW [posversion].[vw_UsuariosRoles];
GO

CREATE VIEW [posversion].[vw_UsuariosRoles] AS
SELECT
    u.Id,
    u.UserName,
    u.Email,
    u.LockoutEnabled,
    r.Name    AS Rol,
    r.Id      AS RolId
FROM [posversion].[AspNetUsers]    u
LEFT JOIN [posversion].[AspNetUserRoles] ur ON ur.UserId = u.Id
LEFT JOIN [posversion].[AspNetRoles]     r  ON r.Id      = ur.RoleId;
GO
PRINT 'OK: Vista vw_UsuariosRoles creada.';


-- ============================================================
-- PASO 5: Stored Procedure sp_UsuariosIdentity_List
-- Para el modulo de administracion de usuarios
-- ============================================================
IF OBJECT_ID('[dbo].[sp_UsuariosIdentity_List]', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_UsuariosIdentity_List];
GO

CREATE PROCEDURE [dbo].[sp_UsuariosIdentity_List]
AS
BEGIN
    SELECT
        Id,
        UserName,
        Email,
        ISNULL(LockoutEnabled, 0) AS LockoutEnabled,
        Rol,
        RolId
    FROM [posversion].[vw_UsuariosRoles]
    ORDER BY UserName;
END
GO
PRINT 'OK: sp_UsuariosIdentity_List creado.';


-- ============================================================
-- PASO 6: Stored Procedure sp_UsuariosIdentity_Edit
-- Retorna un usuario por su Id
-- ============================================================
IF OBJECT_ID('[dbo].[sp_UsuariosIdentity_Edit]', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_UsuariosIdentity_Edit];
GO

CREATE PROCEDURE [dbo].[sp_UsuariosIdentity_Edit]
    @Id NVARCHAR(450)
AS
BEGIN
    SELECT
        Id,
        UserName,
        Email,
        ISNULL(LockoutEnabled, 0) AS LockoutEnabled,
        Rol,
        RolId
    FROM [posversion].[vw_UsuariosRoles]
    WHERE Id = @Id;
END
GO
PRINT 'OK: sp_UsuariosIdentity_Edit creado.';


-- ============================================================
-- PASO 7: Stored Procedure sp_UsuariosIdentity_LockToggle
-- Activa o inactiva el bloqueo de un usuario
-- ============================================================
IF OBJECT_ID('[dbo].[sp_UsuariosIdentity_LockToggle]', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_UsuariosIdentity_LockToggle];
GO

CREATE PROCEDURE [dbo].[sp_UsuariosIdentity_LockToggle]
    @Id     NVARCHAR(450),
    @Bloquear BIT          -- 1 = bloquear, 0 = desbloquear
AS
BEGIN
    IF @Bloquear = 1
    BEGIN
        -- Bloquear indefinidamente
        UPDATE [posversion].[AspNetUsers]
        SET LockoutEnabled     = 1,
            LockoutEnd         = '9999-12-31'
        WHERE Id = @Id;
    END
    ELSE
    BEGIN
        -- Desbloquear
        UPDATE [posversion].[AspNetUsers]
        SET LockoutEnabled     = 0,
            LockoutEnd         = NULL
        WHERE Id = @Id;
    END
    SELECT @@ROWCOUNT AS FilasAfectadas;
END
GO
PRINT 'OK: sp_UsuariosIdentity_LockToggle creado.';


-- ============================================================
-- RESUMEN DE CAMBIOS REALIZADOS
-- ============================================================
PRINT '=================================================';
PRINT 'Fase 1 - Modulo de Usuarios completada.';
PRINT 'Pendiente manual del DBA:';
PRINT '  - Modificar sp_Recibos_Mant (ver PASO 3).';
PRINT '  - Crear usuarios iniciales desde la interfaz web';
PRINT '    (adm_Usuarios.aspx) una vez desplegada la Fase 7.';
PRINT '=================================================';
GO
