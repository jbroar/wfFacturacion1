/*
  MODULO INGRESOS Y GASTOS (IG) - Fase 6: Procedimientos sobre el modelo normalizado

  Catalogos : spIgTiposEstados_*, spIgTiposOperaciones_*, spIgTiposCuentas_*, spIgTiposDocumentos_*,
              spIgGrupos_*, spIgConceptos_*
  Cuentas   : spIgCuentas_List/Edit/Mant/Est (IdTipoCuenta e IdEstado en lugar de texto)
  Operaciones: spIgOperaciones_List/Edit/Mant/Est

  Reglas de negocio con THROW 50001 (dato invalido), 50002 (duplicado), 50003 (no existe),
  50004 (regla de negocio). Estados: 1 Activo, 2 Inactivo, 3 Anulado (IgTiposEstados).
  Ejecutar con sqlcmd -I.
*/

-- ============================================================
-- 1. IgTiposEstados  (Id manual: es un catalogo de codigos)
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgTiposEstados_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Descripcion FROM dbo.IgTiposEstados ORDER BY Id;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgTiposEstados_Edit
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Descripcion FROM dbo.IgTiposEstados WHERE Id = @Id;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgTiposEstados_Mant
    @Id          INT,
    @Descripcion NVARCHAR(50),
    @EsNuevo     BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Descripcion = LTRIM(RTRIM(ISNULL(@Descripcion, N'')));
    IF @Id IS NULL OR @Id <= 0 THROW 50001, 'El codigo del estado debe ser mayor que cero.', 1;
    IF @Descripcion = N'' THROW 50001, 'La descripcion del estado es obligatoria.', 1;
    IF EXISTS (SELECT 1 FROM dbo.IgTiposEstados WHERE Descripcion = @Descripcion AND Id <> @Id)
        THROW 50002, 'Ya existe un estado con esa descripcion.', 1;

    IF @EsNuevo = 1
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.IgTiposEstados WHERE Id = @Id) THROW 50002, 'Ya existe un estado con ese codigo.', 1;
        INSERT INTO dbo.IgTiposEstados (Id, Descripcion) VALUES (@Id, @Descripcion);
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposEstados WHERE Id = @Id) THROW 50003, 'El estado no existe.', 1;
        UPDATE dbo.IgTiposEstados SET Descripcion = @Descripcion WHERE Id = @Id;
    END
    SELECT @Id AS Id;
END
GO

-- ============================================================
-- 2. IgTiposOperaciones
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgTiposOperaciones_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Descripcion FROM dbo.IgTiposOperaciones ORDER BY Id;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgTiposOperaciones_Edit
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Descripcion FROM dbo.IgTiposOperaciones WHERE Id = @Id;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgTiposOperaciones_Mant
    @Id          INT,   -- 0 = nuevo
    @Descripcion NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Descripcion = LTRIM(RTRIM(ISNULL(@Descripcion, N'')));
    IF @Descripcion = N'' THROW 50001, 'La descripcion del tipo de operacion es obligatoria.', 1;
    IF EXISTS (SELECT 1 FROM dbo.IgTiposOperaciones WHERE Descripcion = @Descripcion AND Id <> @Id)
        THROW 50002, 'Ya existe un tipo de operacion con esa descripcion.', 1;

    IF @Id = 0
    BEGIN
        INSERT INTO dbo.IgTiposOperaciones (Descripcion) VALUES (@Descripcion);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposOperaciones WHERE Id = @Id) THROW 50003, 'El tipo de operacion no existe.', 1;
        UPDATE dbo.IgTiposOperaciones SET Descripcion = @Descripcion WHERE Id = @Id;
        SELECT @Id AS Id;
    END
END
GO

-- ============================================================
-- 3. IgTiposCuentas
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgTiposCuentas_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.Id, t.Nombre, t.Orden, t.Estado, DescEstado = e.Descripcion
      FROM dbo.IgTiposCuentas t INNER JOIN dbo.IgTiposEstados e ON e.Id = t.Estado
     ORDER BY t.Orden, t.Nombre;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgTiposCuentas_Edit
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.Id, t.Nombre, t.Orden, t.Estado, DescEstado = e.Descripcion
      FROM dbo.IgTiposCuentas t INNER JOIN dbo.IgTiposEstados e ON e.Id = t.Estado
     WHERE t.Id = @Id;
END
GO

-- Combo: activos + el actual aunque este inactivo
CREATE OR ALTER PROCEDURE dbo.spIgTiposCuentas_Combo
    @IdActual INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Descripcion = CASE WHEN Estado = 1 THEN Nombre ELSE Nombre + N' (inactivo)' END
      FROM dbo.IgTiposCuentas WHERE Estado = 1 OR Id = @IdActual ORDER BY Orden, Nombre;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgTiposCuentas_Mant
    @Id        INT,   -- 0 = nuevo
    @Nombre    NVARCHAR(50),
    @Orden     INT = 0,
    @UsuarioId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Nombre = LTRIM(RTRIM(ISNULL(@Nombre, N'')));
    SET @UsuarioId = NULLIF(@UsuarioId, 0);
    IF @Nombre = N'' THROW 50001, 'El nombre del tipo de cuenta es obligatorio.', 1;
    IF @Orden < 0 THROW 50001, 'El orden no puede ser negativo.', 1;
    IF EXISTS (SELECT 1 FROM dbo.IgTiposCuentas WHERE Nombre = @Nombre AND Id <> @Id)
        THROW 50002, 'Ya existe un tipo de cuenta con ese nombre.', 1;
    IF @UsuarioId IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE IdUsuario = @UsuarioId)
        THROW 50003, 'El usuario no existe.', 1;

    IF @Id = 0
    BEGIN
        INSERT INTO dbo.IgTiposCuentas (Nombre, UsuarioId, Orden) VALUES (@Nombre, @UsuarioId, @Orden);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposCuentas WHERE Id = @Id) THROW 50003, 'El tipo de cuenta no existe.', 1;
        UPDATE dbo.IgTiposCuentas SET Nombre = @Nombre, Orden = @Orden WHERE Id = @Id;
        SELECT @Id AS Id;
    END
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgTiposCuentas_Est
    @Id INT, @Estado INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @Estado NOT IN (1, 2) THROW 50001, 'Estado invalido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposCuentas WHERE Id = @Id) THROW 50003, 'El tipo de cuenta no existe.', 1;
    IF @Estado = 2 AND EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdTipoCuenta = @Id AND IdEstado = 1)
        THROW 50004, 'No se puede inactivar: hay cuentas activas de este tipo.', 1;
    UPDATE dbo.IgTiposCuentas SET Estado = @Estado WHERE Id = @Id;
END
GO

-- ============================================================
-- 4. igTiposDocumentos  (DP y CK son tipos del sistema)
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgTiposDocumentos_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.Id, t.IdTipDoc, t.Descripcion, t.Estado, DescEstado = e.Descripcion
      FROM dbo.igTiposDocumentos t INNER JOIN dbo.IgTiposEstados e ON e.Id = t.Estado
     ORDER BY t.IdTipDoc;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgTiposDocumentos_Edit
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.Id, t.IdTipDoc, t.Descripcion, t.Estado, DescEstado = e.Descripcion
      FROM dbo.igTiposDocumentos t INNER JOIN dbo.IgTiposEstados e ON e.Id = t.Estado
     WHERE t.Id = @Id;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgTiposDocumentos_Combo
    @IdActual INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, IdTipDoc, Descripcion = CASE WHEN Estado = 1 THEN Descripcion ELSE Descripcion + N' (inactivo)' END
      FROM dbo.igTiposDocumentos WHERE Estado = 1 OR Id = @IdActual ORDER BY IdTipDoc;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgTiposDocumentos_Mant
    @Id          INT,   -- 0 = nuevo
    @IdTipDoc    NCHAR(2),
    @Descripcion NVARCHAR(40)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @IdTipDoc = UPPER(LTRIM(RTRIM(ISNULL(@IdTipDoc, N''))));
    SET @Descripcion = LTRIM(RTRIM(ISNULL(@Descripcion, N'')));
    IF @IdTipDoc = N'' THROW 50001, 'El codigo del tipo de documento es obligatorio (1 o 2 caracteres).', 1;
    IF @Descripcion = N'' THROW 50001, 'La descripcion del tipo de documento es obligatoria.', 1;
    IF EXISTS (SELECT 1 FROM dbo.igTiposDocumentos WHERE IdTipDoc = @IdTipDoc AND Id <> @Id)
        THROW 50002, 'Ya existe un tipo de documento con ese codigo.', 1;
    IF EXISTS (SELECT 1 FROM dbo.igTiposDocumentos WHERE Descripcion = @Descripcion AND Id <> @Id)
        THROW 50002, 'Ya existe un tipo de documento con esa descripcion.', 1;

    IF @Id = 0
    BEGIN
        INSERT INTO dbo.igTiposDocumentos (IdTipDoc, Descripcion) VALUES (@IdTipDoc, @Descripcion);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
    END
    ELSE
    BEGIN
        DECLARE @CodigoActual NCHAR(2);
        SELECT @CodigoActual = IdTipDoc FROM dbo.igTiposDocumentos WHERE Id = @Id;
        IF @CodigoActual IS NULL THROW 50003, 'El tipo de documento no existe.', 1;
        -- DP y CK estan fijos en el codigo de los programas (depositos y cheques)
        IF @CodigoActual IN (N'DP', N'CK') AND @IdTipDoc <> @CodigoActual
            THROW 50004, 'Los codigos DP (deposito) y CK (cheque) son del sistema y no se pueden cambiar.', 1;
        UPDATE dbo.igTiposDocumentos SET IdTipDoc = @IdTipDoc, Descripcion = @Descripcion WHERE Id = @Id;
        SELECT @Id AS Id;
    END
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgTiposDocumentos_Est
    @Id INT, @Estado INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @Estado NOT IN (1, 2) THROW 50001, 'Estado invalido.', 1;
    DECLARE @Codigo NCHAR(2);
    SELECT @Codigo = IdTipDoc FROM dbo.igTiposDocumentos WHERE Id = @Id;
    IF @Codigo IS NULL THROW 50003, 'El tipo de documento no existe.', 1;
    IF @Estado = 2 AND @Codigo IN (N'DP', N'CK') THROW 50004, 'Los tipos DP y CK son del sistema y no se pueden inactivar.', 1;
    UPDATE dbo.igTiposDocumentos SET Estado = @Estado WHERE Id = @Id;
END
GO

-- ============================================================
-- 5. IgGrupos
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgGrupos_list
    @IdCompania INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT g.IdCompania, IdGrupo = g.Id, g.Descripcion, g.Estado, DescEstado = e.Descripcion
      FROM dbo.IgGrupos g INNER JOIN dbo.IgTiposEstados e ON e.Id = g.Estado
     WHERE g.IdCompania = @IdCompania ORDER BY g.Descripcion;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgGrupos_Edit
    @IdCompania INT, @IdGrupo INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT g.IdCompania, IdGrupo = g.Id, g.Descripcion, g.Estado, DescEstado = e.Descripcion
      FROM dbo.IgGrupos g INNER JOIN dbo.IgTiposEstados e ON e.Id = g.Estado
     WHERE g.IdCompania = @IdCompania AND g.Id = @IdGrupo;
END
GO

-- Combo para conceptos: activos + el grupo actual aunque este inactivo
CREATE OR ALTER PROCEDURE dbo.spIgGrupos_Combo
    @IdCompania INT, @IdGrupoActual INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdGrupo = g.Id, Descripcion = CASE WHEN g.Estado = 1 THEN g.Descripcion ELSE g.Descripcion + N' (inactivo)' END
      FROM dbo.IgGrupos g
     WHERE g.IdCompania = @IdCompania AND (g.Estado = 1 OR g.Id = @IdGrupoActual)
     ORDER BY g.Descripcion;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgGrupos_Mant
    @IdGrupo     INT,   -- 0 = nuevo
    @IdCompania  INT,
    @Descripcion NVARCHAR(40)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Descripcion = LTRIM(RTRIM(ISNULL(@Descripcion, N'')));
    IF @Descripcion = N'' THROW 50001, 'La descripcion del grupo es obligatoria.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Companias WHERE IdCompania = @IdCompania) THROW 50003, 'La compania no existe.', 1;
    IF EXISTS (SELECT 1 FROM dbo.IgGrupos WHERE IdCompania = @IdCompania AND Descripcion = @Descripcion AND Id <> @IdGrupo)
        THROW 50002, 'Ya existe un grupo con esa descripcion.', 1;

    IF @IdGrupo = 0
    BEGIN
        INSERT INTO dbo.IgGrupos (IdCompania, Descripcion) VALUES (@IdCompania, @Descripcion);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdGrupo;
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.IgGrupos WHERE Id = @IdGrupo AND IdCompania = @IdCompania) THROW 50003, 'El grupo no existe.', 1;
        UPDATE dbo.IgGrupos SET Descripcion = @Descripcion WHERE Id = @IdGrupo AND IdCompania = @IdCompania;
        SELECT @IdGrupo AS IdGrupo;
    END
END
GO

-- Antes devolvia 3 si tenia conceptos activos; ahora la regla se informa con THROW
CREATE OR ALTER PROCEDURE dbo.spIgGrupos_est
    @IdCompania INT, @IdGrupo INT, @Estado INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @Estado NOT IN (1, 2) THROW 50001, 'Estado invalido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgGrupos WHERE Id = @IdGrupo AND IdCompania = @IdCompania) THROW 50003, 'El grupo no existe.', 1;
    IF @Estado = 2 AND EXISTS (SELECT 1 FROM dbo.IgConceptos WHERE IdGrupo = @IdGrupo AND Estado = 1)
        THROW 50004, 'No se puede inactivar: el grupo tiene conceptos activos.', 1;
    UPDATE dbo.IgGrupos SET Estado = @Estado WHERE Id = @IdGrupo AND IdCompania = @IdCompania;
END
GO

-- ============================================================
-- 6. IgConceptos
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgConceptos_list
    @IdCompania INT, @Origen INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.IdConcepto, g.IdCompania, c.Descripcion, c.Origen, DescOrigen = o.Descripcion,
           c.IdGrupo, DescGrupo = g.Descripcion,
           c.IdCuentaIng, DescCuentaIng = CASE WHEN cu.IdCuenta IS NULL THEN NULL ELSE b.Nombre + N' - ' + cu.DescCuenta + N' (' + cu.NumCuenta + N')' END,
           c.IdTipFactura, DescTipFactura = tf.DescCodigo,
           c.Estado, DescEstado = e.Descripcion
      FROM dbo.IgConceptos c
           INNER JOIN dbo.IgGrupos g ON g.Id = c.IdGrupo
           INNER JOIN dbo.IgTiposOperaciones o ON o.Id = c.Origen
           INNER JOIN dbo.IgTiposEstados e ON e.Id = c.Estado
           LEFT JOIN dbo.IgCuentas cu ON cu.IdCuenta = c.IdCuentaIng
           LEFT JOIN dbo.IgBancos b ON b.IdBanco = cu.IdBanco
           LEFT JOIN dbo.Codigos tf ON tf.IdMCodigo = 2 AND tf.IdCodigo = c.IdTipFactura
     WHERE g.IdCompania = @IdCompania AND (@Origen = 0 OR c.Origen = @Origen)
     ORDER BY c.Origen, g.Descripcion, c.Descripcion;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgConceptos_Edit
    @IdCompania INT, @IdConcepto INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.IdConcepto, g.IdCompania, c.Descripcion, c.Origen, DescOrigen = o.Descripcion,
           c.IdGrupo, DescGrupo = g.Descripcion, c.IdCuentaIng, DescCuentaIng = CAST(NULL AS NVARCHAR(200)),
           c.IdTipFactura, DescTipFactura = CAST(NULL AS NVARCHAR(100)),
           c.Estado, DescEstado = e.Descripcion
      FROM dbo.IgConceptos c
           INNER JOIN dbo.IgGrupos g ON g.Id = c.IdGrupo
           INNER JOIN dbo.IgTiposOperaciones o ON o.Id = c.Origen
           INNER JOIN dbo.IgTiposEstados e ON e.Id = c.Estado
     WHERE g.IdCompania = @IdCompania AND c.IdConcepto = @IdConcepto;
END
GO

-- Combo de conceptos para operaciones: activos de un origen (+ el actual aunque este inactivo)
CREATE OR ALTER PROCEDURE dbo.spIgConceptos_Combo
    @IdCompania INT, @Origen INT = 0, @IdActual INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.IdConcepto, c.Origen, c.IdGrupo,
           Descripcion = CASE WHEN c.Estado = 1 THEN c.Descripcion ELSE c.Descripcion + N' (inactivo)' END
      FROM dbo.IgConceptos c INNER JOIN dbo.IgGrupos g ON g.Id = c.IdGrupo
     WHERE g.IdCompania = @IdCompania AND (@Origen = 0 OR c.Origen = @Origen) AND (c.Estado = 1 OR c.IdConcepto = @IdActual)
     ORDER BY c.Descripcion;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgConceptos_Mant
    @IdConcepto  INT,   -- 0 = nuevo
    @IdCompania  INT,
    @IdGrupo     INT,
    @Descripcion NVARCHAR(40),
    @Origen      INT,
    @IdCuentaIng INT = NULL,
    @IdTipFactura INT = NULL   -- tipo de factura que alimenta el concepto en la carga automatica (solo Ingresos)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Descripcion = LTRIM(RTRIM(ISNULL(@Descripcion, N'')));
    SET @IdCuentaIng = NULLIF(@IdCuentaIng, 0);
    SET @IdTipFactura = NULLIF(@IdTipFactura, 0);
    IF @IdTipFactura IS NOT NULL AND @Origen <> 1 THROW 50001, 'El tipo de factura solo aplica a conceptos de Ingresos.', 1;
    IF @IdTipFactura IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Codigos WHERE IdMCodigo = 2 AND IdCodigo = @IdTipFactura)
        THROW 50003, 'El tipo de factura no existe.', 1;
    -- Un tipo de factura alimenta un solo concepto por compania
    IF @IdTipFactura IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.IgConceptos k INNER JOIN dbo.IgGrupos g ON g.Id = k.IdGrupo
                                              WHERE g.IdCompania = @IdCompania AND k.IdTipFactura = @IdTipFactura AND k.IdConcepto <> @IdConcepto)
        THROW 50002, 'Ese tipo de factura ya alimenta a otro concepto.', 1;
    IF @Descripcion = N'' THROW 50001, 'La descripcion del concepto es obligatoria.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposOperaciones WHERE Id = @Origen) THROW 50001, 'El origen (tipo de operacion) no existe.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgGrupos WHERE Id = @IdGrupo AND IdCompania = @IdCompania) THROW 50003, 'El grupo no existe en esta compania.', 1;
    IF @IdConcepto = 0 AND NOT EXISTS (SELECT 1 FROM dbo.IgGrupos WHERE Id = @IdGrupo AND Estado = 1)
        THROW 50004, 'El grupo seleccionado esta inactivo.', 1;
    IF @IdCuentaIng IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuentaIng AND IdCompania = @IdCompania AND IdEstado = 1)
        THROW 50004, 'La cuenta de ingreso debe existir, estar activa y ser de esta compania.', 1;
    IF EXISTS (SELECT 1 FROM dbo.IgConceptos WHERE IdGrupo = @IdGrupo AND Descripcion = @Descripcion AND IdConcepto <> @IdConcepto)
        THROW 50002, 'Ya existe un concepto con esa descripcion en el grupo.', 1;

    IF @IdConcepto = 0
    BEGIN
        INSERT INTO dbo.IgConceptos (Descripcion, IdGrupo, Origen, IdCuentaIng, IdTipFactura) VALUES (@Descripcion, @IdGrupo, @Origen, @IdCuentaIng, @IdTipFactura);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdConcepto;
    END
    ELSE
    BEGIN
        DECLARE @GrupoActual INT, @OrigenActual INT;
        SELECT @GrupoActual = c.IdGrupo, @OrigenActual = c.Origen
          FROM dbo.IgConceptos c INNER JOIN dbo.IgGrupos g ON g.Id = c.IdGrupo
         WHERE c.IdConcepto = @IdConcepto AND g.IdCompania = @IdCompania;
        IF @GrupoActual IS NULL THROW 50003, 'El concepto no existe.', 1;
        -- Con operaciones registradas no se cambia el grupo ni el origen (las operaciones guardan ambos)
        IF (@IdGrupo <> @GrupoActual OR @Origen <> @OrigenActual) AND EXISTS (SELECT 1 FROM dbo.IgOperaciones WHERE IdConcepto = @IdConcepto)
            THROW 50004, 'No se puede cambiar el grupo ni el origen: el concepto tiene operaciones.', 1;
        UPDATE dbo.IgConceptos
           SET Descripcion = @Descripcion, IdGrupo = @IdGrupo, Origen = @Origen, IdCuentaIng = @IdCuentaIng, IdTipFactura = @IdTipFactura
         WHERE IdConcepto = @IdConcepto;
        SELECT @IdConcepto AS IdConcepto;
    END
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgConceptos_est
    @IdCompania INT, @IdConcepto INT, @Estado INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @Estado NOT IN (1, 2) THROW 50001, 'Estado invalido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgConceptos c INNER JOIN dbo.IgGrupos g ON g.Id = c.IdGrupo
                    WHERE c.IdConcepto = @IdConcepto AND g.IdCompania = @IdCompania) THROW 50003, 'El concepto no existe.', 1;
    IF @Estado = 1 AND NOT EXISTS (SELECT 1 FROM dbo.IgConceptos c INNER JOIN dbo.IgGrupos g ON g.Id = c.IdGrupo
                                    WHERE c.IdConcepto = @IdConcepto AND g.Estado = 1)
        THROW 50004, 'No se puede activar: el grupo del concepto esta inactivo.', 1;
    UPDATE dbo.IgConceptos SET Estado = @Estado WHERE IdConcepto = @IdConcepto;
END
GO

-- Procedimientos legados que ya no aplican (usaban columnas que no existen)
IF OBJECT_ID('dbo.spIgConceptos', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgConceptos;
IF OBJECT_ID('dbo.spIgConceptos_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgConceptos_Insert;
IF OBJECT_ID('dbo.spIgConceptos_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgConceptos_Update;
IF OBJECT_ID('dbo.spIgGrupos_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgGrupos_Insert;
IF OBJECT_ID('dbo.spIgGrupos_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgGrupos_Update;
IF OBJECT_ID('dbo.spIgCuentas_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgCuentas_Insert;
IF OBJECT_ID('dbo.spIgCuentas_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.spIgCuentas_Update;
GO

-- ============================================================
-- 7. IgCuentas (tipo por FK, estado normalizado)
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgCuentas_List
    @IdCompania INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.IdCompania, c.IdCuenta, c.NumCuenta, c.DescCuenta, c.Estado,
           NombreBanco = b.Nombre, c.IdTipoCuenta, TipoCuenta = t.Nombre, c.Moneda, c.SaldoInicial, c.Balance,
           DescEstado = e.Descripcion
      FROM dbo.IgCuentas c
           INNER JOIN dbo.IgBancos b ON b.IdBanco = c.IdBanco
           INNER JOIN dbo.IgTiposCuentas t ON t.Id = c.IdTipoCuenta
           INNER JOIN dbo.IgTiposEstados e ON e.Id = c.IdEstado
     WHERE c.IdCompania = @IdCompania
     ORDER BY b.Nombre, c.NumCuenta;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCuentas_Edit
    @IdCompania INT, @IdCuenta INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.IdCompania, c.IdCuenta, c.NumCuenta, c.DescCuenta, c.IdBanco, c.Balance, c.Estado,
           c.IdTipoCuenta, c.Moneda, c.SaldoInicial, c.IdCuentaContable,
           DescEstado = e.Descripcion
      FROM dbo.IgCuentas c INNER JOIN dbo.IgTiposEstados e ON e.Id = c.IdEstado
     WHERE c.IdCompania = @IdCompania AND c.IdCuenta = @IdCuenta;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCuentas_Mant
    @IdCuenta         INT,   -- 0 = nueva
    @IdCompania       INT,
    @NumCuenta        NVARCHAR(20),
    @DescCuenta       NVARCHAR(80),
    @IdBanco          INT,
    @IdTipoCuenta     INT,
    @Moneda           CHAR(3)       = 'DOP',
    @SaldoInicial     DECIMAL(18,2) = 0,
    @IdCuentaContable INT           = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @NumCuenta  = LTRIM(RTRIM(ISNULL(@NumCuenta, '')));
    SET @DescCuenta = LTRIM(RTRIM(ISNULL(@DescCuenta, '')));
    SET @Moneda     = UPPER(LTRIM(RTRIM(ISNULL(@Moneda, ''))));
    SET @IdCuentaContable = NULLIF(@IdCuentaContable, 0);

    IF @NumCuenta = ''  THROW 50001, 'El numero de cuenta es obligatorio.', 1;
    IF @DescCuenta = '' THROW 50001, 'La descripcion de la cuenta es obligatoria.', 1;
    IF @Moneda NOT IN ('DOP', 'USD', 'EUR') THROW 50001, 'Moneda invalida.', 1;
    IF @IdCuenta = 0 AND @SaldoInicial < 0 THROW 50001, 'El saldo inicial no puede ser negativo.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposCuentas WHERE Id = @IdTipoCuenta) THROW 50003, 'El tipo de cuenta no existe.', 1;
    IF @IdCuenta = 0 AND NOT EXISTS (SELECT 1 FROM dbo.IgTiposCuentas WHERE Id = @IdTipoCuenta AND Estado = 1)
        THROW 50004, 'El tipo de cuenta esta inactivo.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgBancos WHERE IdBanco = @IdBanco) THROW 50003, 'El banco seleccionado no existe.', 1;
    IF @IdCuenta = 0 AND NOT EXISTS (SELECT 1 FROM dbo.IgBancos WHERE IdBanco = @IdBanco AND Estado = 'A')
        THROW 50004, 'El banco seleccionado esta inactivo.', 1;
    IF @IdCuentaContable IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM dbo.IgCuentasContables WHERE IdCuentaContable = @IdCuentaContable AND IdCompania = @IdCompania
               AND Estado = 'A' AND AceptaMovimiento = 1 AND TipoCuenta = 'ACTIVO')
        THROW 50004, 'La cuenta contable del banco debe ser de tipo ACTIVO, estar activa y aceptar movimientos.', 1;
    IF EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCompania = @IdCompania AND IdBanco = @IdBanco AND NumCuenta = @NumCuenta AND IdCuenta <> @IdCuenta)
        THROW 50002, 'Ya existe esa cuenta en el banco seleccionado.', 1;

    IF @IdCuenta = 0
    BEGIN
        INSERT INTO dbo.IgCuentas (IdCompania, NumCuenta, DescCuenta, Balance, IdEstado, IdBanco, IdTipoCuenta, Moneda, SaldoInicial, IdCuentaContable)
        VALUES (@IdCompania, @NumCuenta, @DescCuenta, @SaldoInicial, 1, @IdBanco, @IdTipoCuenta, @Moneda, @SaldoInicial, @IdCuentaContable);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdCuenta;
    END
    ELSE
    BEGIN
        DECLARE @MonedaActual CHAR(3), @BancoActual INT;
        SELECT @MonedaActual = Moneda, @BancoActual = IdBanco FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;
        IF @MonedaActual IS NULL THROW 50003, 'La cuenta no existe.', 1;
        IF (@Moneda <> @MonedaActual OR @IdBanco <> @BancoActual)
           AND (EXISTS (SELECT 1 FROM dbo.IgDepositos WHERE IdCuenta = @IdCuenta AND Estado <> 'X')
                OR EXISTS (SELECT 1 FROM dbo.IgMovimientosBancarios WHERE IdCuenta = @IdCuenta AND Estado = 'A')
                OR EXISTS (SELECT 1 FROM dbo.IgOperaciones WHERE CuentaId = @IdCuenta AND Estado = 1))
            THROW 50004, 'No se puede cambiar la moneda ni el banco: la cuenta tiene depositos, movimientos u operaciones.', 1;

        UPDATE dbo.IgCuentas
           SET NumCuenta = @NumCuenta, DescCuenta = @DescCuenta, IdBanco = @IdBanco, IdTipoCuenta = @IdTipoCuenta,
               Moneda = @Moneda, IdCuentaContable = @IdCuentaContable
         WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania;
        SELECT @IdCuenta AS IdCuenta;
    END
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgCuentas_Est
    @IdCuenta INT, @Estado INT   -- 1 activa, 2 inactiva
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Estado NOT IN (1, 2) THROW 50001, 'Estado invalido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta) THROW 50003, 'La cuenta no existe.', 1;
    IF @Estado = 2 AND EXISTS (SELECT 1 FROM dbo.IgDepositos WHERE IdCuenta = @IdCuenta AND Estado = 'P')
        THROW 50004, 'No se puede inactivar: la cuenta tiene depositos pendientes.', 1;
    IF @Estado = 2 AND EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND Balance <> 0)
        THROW 50004, 'No se puede inactivar: la cuenta tiene balance distinto de cero.', 1;
    IF @Estado = 2 AND EXISTS (SELECT 1 FROM dbo.IgConceptos WHERE IdCuentaIng = @IdCuenta AND Estado = 1)
        THROW 50004, 'No se puede inactivar: es la cuenta de ingreso de conceptos activos.', 1;
    IF @Estado = 1 AND NOT EXISTS (SELECT 1 FROM dbo.IgCuentas c INNER JOIN dbo.IgBancos b ON b.IdBanco = c.IdBanco
                                    WHERE c.IdCuenta = @IdCuenta AND b.Estado = 'A')
        THROW 50004, 'No se puede activar: el banco de la cuenta esta inactivo.', 1;

    UPDATE dbo.IgCuentas SET IdEstado = @Estado WHERE IdCuenta = @IdCuenta;
END
GO

-- ============================================================
-- 8. IgOperaciones
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgOperaciones_List
    @IdCompania INT,
    @Desde      DATE,
    @Hasta      DATE,
    @IdTipDoc   NCHAR(2) = N'',   -- '' = todos
    @Origen     INT = 0,          -- 0 = ambos
    @IdCuenta   INT = 0,          -- 0 = todas
    @Estado     INT = 0,          -- 0 = todos
    @EsAutomatica INT = -1        -- -1 = todas, 0 = solo digitadas, 1 = solo de la carga automatica
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.IdOperacion, o.IdCompania, o.Numero, Fecha = CONVERT(VARCHAR(10), o.Fecha, 103),
           o.IdTipoDocumento, t.IdTipDoc, DescTipDoc = t.Descripcion,
           o.Origen, DescOrigen = op.Descripcion,
           o.IdConcepto, DescConcepto = k.Descripcion, o.CategoriaId, DescGrupo = g.Descripcion,
           o.CuentaId, DescCuenta = b.Nombre + N' - ' + c.DescCuenta + N' (' + c.NumCuenta + N')',
           o.Beneficiario, o.Nota, o.Importe, o.EsAutomatica,
           Ingresos = CASE WHEN o.Origen = 1 THEN o.Importe ELSE CAST(0 AS DECIMAL(18,2)) END,
           Gastos   = CASE WHEN o.Origen = 2 THEN o.Importe ELSE CAST(0 AS DECIMAL(18,2)) END,
           o.Estado, DescEstado = e.Descripcion
      FROM dbo.IgOperaciones o
           INNER JOIN dbo.igTiposDocumentos t ON t.Id = o.IdTipoDocumento
           INNER JOIN dbo.IgTiposOperaciones op ON op.Id = o.Origen
           INNER JOIN dbo.IgConceptos k ON k.IdConcepto = o.IdConcepto
           INNER JOIN dbo.IgGrupos g ON g.Id = o.CategoriaId
           INNER JOIN dbo.IgCuentas c ON c.IdCuenta = o.CuentaId
           INNER JOIN dbo.IgBancos b ON b.IdBanco = c.IdBanco
           INNER JOIN dbo.IgTiposEstados e ON e.Id = o.Estado
     WHERE o.IdCompania = @IdCompania AND o.Fecha BETWEEN @Desde AND @Hasta
       AND (@IdTipDoc = N'' OR t.IdTipDoc = @IdTipDoc)
       AND (@Origen = 0 OR o.Origen = @Origen)
       AND (@IdCuenta = 0 OR o.CuentaId = @IdCuenta)
       AND (@Estado = 0 OR o.Estado = @Estado)
       AND (@EsAutomatica = -1 OR o.EsAutomatica = @EsAutomatica)
     ORDER BY o.Fecha DESC, o.Numero DESC, o.IdOperacion DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.spIgOperaciones_Edit
    @IdCompania INT, @IdOperacion INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.IdOperacion, o.IdCompania, o.Numero, Fecha = CONVERT(VARCHAR(10), o.Fecha, 120),
           o.IdTipoDocumento, t.IdTipDoc, DescTipDoc = t.Descripcion,
           o.Origen, DescOrigen = op.Descripcion, o.IdConcepto, DescConcepto = k.Descripcion,
           o.CategoriaId, o.CuentaId, o.Beneficiario, o.Nota, o.Importe, o.EsAutomatica, o.Estado, DescEstado = e.Descripcion
      FROM dbo.IgOperaciones o
           INNER JOIN dbo.igTiposDocumentos t ON t.Id = o.IdTipoDocumento
           INNER JOIN dbo.IgTiposOperaciones op ON op.Id = o.Origen
           INNER JOIN dbo.IgConceptos k ON k.IdConcepto = o.IdConcepto
           INNER JOIN dbo.IgTiposEstados e ON e.Id = o.Estado
     WHERE o.IdCompania = @IdCompania AND o.IdOperacion = @IdOperacion;
END
GO

-- Origen y categoria NO se reciben: se derivan del concepto (asi nunca lo contradicen)
CREATE OR ALTER PROCEDURE dbo.spIgOperaciones_Mant
    @IdOperacion INT,   -- 0 = nueva
    @IdCompania  INT,
    @UsuarioId   INT,
    @Numero      INT,   -- 0 = el siguiente de la cuenta y tipo de documento
    @Fecha       DATE,
    @IdTipDoc    NCHAR(2),
    @IdConcepto  INT,
    @IdCuenta    INT,
    @Importe     DECIMAL(18,2),
    @Beneficiario NVARCHAR(100) = NULL,
    @Nota        NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @IdTipDoc = UPPER(LTRIM(RTRIM(ISNULL(@IdTipDoc, N''))));
    SET @Beneficiario = NULLIF(LTRIM(RTRIM(@Beneficiario)), N'');
    SET @Nota = NULLIF(LTRIM(RTRIM(@Nota)), N'');

    IF @Fecha IS NULL THROW 50001, 'La fecha de la operacion es obligatoria.', 1;
    IF @Fecha > CAST(GETDATE() AS DATE) THROW 50001, 'La fecha de la operacion no puede ser futura.', 1;
    IF @Importe IS NULL OR @Importe <= 0 THROW 50001, 'El importe debe ser mayor que cero.', 1;
    IF @Numero < 0 THROW 50001, 'El numero no puede ser negativo.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE IdUsuario = @UsuarioId) THROW 50003, 'El usuario no existe.', 1;

    DECLARE @IdTipoDocumento INT;
    SELECT @IdTipoDocumento = Id FROM dbo.igTiposDocumentos WHERE IdTipDoc = @IdTipDoc AND Estado = 1;
    IF @IdTipoDocumento IS NULL THROW 50003, 'El tipo de documento no existe o esta inactivo.', 1;

    -- El concepto fija origen y categoria; debe ser de la compania y estar activo
    DECLARE @Origen INT, @Categoria INT, @EstadoConcepto INT;
    SELECT @Origen = k.Origen, @Categoria = k.IdGrupo, @EstadoConcepto = k.Estado
      FROM dbo.IgConceptos k INNER JOIN dbo.IgGrupos g ON g.Id = k.IdGrupo
     WHERE k.IdConcepto = @IdConcepto AND g.IdCompania = @IdCompania;
    IF @Origen IS NULL THROW 50003, 'El concepto no existe en esta compania.', 1;
    IF @IdOperacion = 0 AND @EstadoConcepto <> 1 THROW 50004, 'El concepto esta inactivo.', 1;

    -- Tipos del sistema: deposito = ingreso, cheque = gasto
    IF @IdTipDoc = N'DP' AND @Origen <> 1 THROW 50004, 'Un deposito (DP) solo admite conceptos de Ingresos.', 1;
    IF @IdTipDoc = N'CK' AND @Origen <> 2 THROW 50004, 'Un cheque (CK) solo admite conceptos de Gastos.', 1;
    IF @IdTipDoc = N'CK' AND @Beneficiario IS NULL THROW 50001, 'El beneficiario del cheque es obligatorio.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdCompania = @IdCompania) THROW 50003, 'La cuenta no existe en esta compania.', 1;
    IF @IdOperacion = 0 AND NOT EXISTS (SELECT 1 FROM dbo.IgCuentas WHERE IdCuenta = @IdCuenta AND IdEstado = 1)
        THROW 50004, 'La cuenta esta inactiva.', 1;

    IF @IdOperacion = 0
    BEGIN
        IF @Numero = 0
            SELECT @Numero = ISNULL(MAX(Numero), 0) + 1 FROM dbo.IgOperaciones WITH (UPDLOCK, HOLDLOCK)
             WHERE CuentaId = @IdCuenta AND IdTipoDocumento = @IdTipoDocumento;
        IF EXISTS (SELECT 1 FROM dbo.IgOperaciones WHERE CuentaId = @IdCuenta AND IdTipoDocumento = @IdTipoDocumento AND Numero = @Numero)
            THROW 50002, 'Ya existe una operacion con ese numero para la cuenta y el tipo de documento.', 1;

        INSERT INTO dbo.IgOperaciones (IdCompania, UsuarioId, Numero, Fecha, Importe, IdTipoDocumento, Origen, IdConcepto,
                                       Nota, CuentaId, CategoriaId, Estado, Beneficiario)
        VALUES (@IdCompania, @UsuarioId, @Numero, @Fecha, @Importe, @IdTipoDocumento, @Origen, @IdConcepto,
                @Nota, @IdCuenta, @Categoria, 1, @Beneficiario);
        SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdOperacion;
    END
    ELSE
    BEGIN
        DECLARE @EstadoActual INT;
        SELECT @EstadoActual = Estado FROM dbo.IgOperaciones WHERE IdOperacion = @IdOperacion AND IdCompania = @IdCompania;
        IF @EstadoActual IS NULL THROW 50003, 'La operacion no existe.', 1;
        IF @EstadoActual <> 1 THROW 50004, 'Solo se pueden modificar operaciones activas.', 1;
        IF @Numero = 0 THROW 50001, 'El numero es obligatorio al modificar.', 1;
        IF EXISTS (SELECT 1 FROM dbo.IgOperaciones WHERE CuentaId = @IdCuenta AND IdTipoDocumento = @IdTipoDocumento
                      AND Numero = @Numero AND IdOperacion <> @IdOperacion)
            THROW 50002, 'Ya existe una operacion con ese numero para la cuenta y el tipo de documento.', 1;

        UPDATE dbo.IgOperaciones
           SET Numero = @Numero, Fecha = @Fecha, Importe = @Importe, IdTipoDocumento = @IdTipoDocumento, Origen = @Origen,
               IdConcepto = @IdConcepto, Nota = @Nota, CuentaId = @IdCuenta, CategoriaId = @Categoria, Beneficiario = @Beneficiario
         WHERE IdOperacion = @IdOperacion AND IdCompania = @IdCompania;
        SELECT @IdOperacion AS IdOperacion;
    END
END
GO

-- Anular (3) o reactivar (1) con motivo obligatorio en Nota
CREATE OR ALTER PROCEDURE dbo.spIgOperaciones_Est
    @IdCompania INT, @IdOperacion INT, @Estado INT, @Nota NVARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Nota = NULLIF(LTRIM(RTRIM(@Nota)), N'');
    IF @Estado NOT IN (1, 3) THROW 50001, 'Estado invalido (1 = activa, 3 = anulada).', 1;
    IF @Nota IS NULL THROW 50001, 'Indique el motivo en la nota.', 1;

    DECLARE @EstadoActual INT;
    SELECT @EstadoActual = Estado FROM dbo.IgOperaciones WHERE IdOperacion = @IdOperacion AND IdCompania = @IdCompania;
    IF @EstadoActual IS NULL THROW 50003, 'La operacion no existe.', 1;
    IF @EstadoActual = @Estado THROW 50004, 'La operacion ya esta en ese estado.', 1;

    UPDATE dbo.IgOperaciones SET Estado = @Estado, Nota = @Nota WHERE IdOperacion = @IdOperacion AND IdCompania = @IdCompania;
END
GO

-- ============================================================
-- 9. Carga automatica de ingresos (depositos DP) desde RecibosDetalle
--    Reemplaza spIgIngresos / sp_IngresosDia, que:
--      - enlazaban concepto y tipo de factura por coincidencia de numeros,
--      - borraban TODOS los DP del periodo (tambien los manuales),
--      - fijaban la cuenta con un 'if fecha < 2023-10-01 then 481',
--      - leian tablas ct_* que ya no existen.
--    Ahora: concepto.IdTipFactura -> concepto, concepto.IdCuentaIng -> cuenta; solo se reemplazan las
--    operaciones automaticas ACTIVAS del periodo (las anuladas por el usuario se respetan).
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.spIgIngresosAuto
    @IdCompania INT,
    @Desde      DATE,
    @Hasta      DATE,
    @IdUsuario  INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Desde IS NULL OR @Hasta IS NULL OR @Desde > @Hasta THROW 50001, 'Rango de fechas invalido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE IdUsuario = @IdUsuario) THROW 50003, 'El usuario no existe.', 1;

    DECLARE @IdTipoDocumento INT;
    SELECT @IdTipoDocumento = Id FROM dbo.igTiposDocumentos WHERE IdTipDoc = N'DP' AND Estado = 1;
    IF @IdTipoDocumento IS NULL THROW 50003, 'El tipo de documento DP no existe o esta inactivo.', 1;

    BEGIN TRANSACTION;

    DELETE FROM dbo.IgOperaciones
     WHERE IdCompania = @IdCompania AND EsAutomatica = 1 AND Estado = 1 AND IdTipoDocumento = @IdTipoDocumento
       AND Fecha BETWEEN @Desde AND @Hasta;

    -- Cobros del periodo por dia y tipo de factura
    CREATE TABLE #Src (Fecha DATE, TipFactura INT, Importe DECIMAL(18,2), IdConcepto INT NULL, IdGrupo INT NULL, IdCuenta INT NULL, Orden INT NULL);
    INSERT INTO #Src (Fecha, TipFactura, Importe)
    SELECT r.FecRecibo, r.TipFactura, SUM(r.Importe)
      FROM dbo.RecibosDetalle r
     WHERE r.IdCompania = @IdCompania AND RTRIM(r.Estado) <> 'I' AND r.FecRecibo BETWEEN @Desde AND @Hasta
     GROUP BY r.FecRecibo, r.TipFactura
    HAVING SUM(r.Importe) > 0;

    UPDATE s SET IdConcepto = k.IdConcepto, IdGrupo = k.IdGrupo, IdCuenta = k.IdCuentaIng
      FROM #Src s
           INNER JOIN dbo.IgConceptos k ON k.IdTipFactura = s.TipFactura AND k.Origen = 1 AND k.Estado = 1
           INNER JOIN dbo.IgGrupos g ON g.Id = k.IdGrupo AND g.IdCompania = @IdCompania AND g.Estado = 1;
    UPDATE s SET IdCuenta = NULL
      FROM #Src s WHERE s.IdCuenta IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM dbo.IgCuentas c WHERE c.IdCuenta = s.IdCuenta AND c.IdCompania = @IdCompania AND c.IdEstado = 1);

    DECLARE @SinConcepto INT = (SELECT COUNT(*) FROM #Src WHERE IdConcepto IS NULL);
    DECLARE @SinCuenta INT = (SELECT COUNT(*) FROM #Src WHERE IdConcepto IS NOT NULL AND IdCuenta IS NULL);

    -- Una anulacion previa del usuario (misma fecha y concepto) se respeta: no se vuelve a generar
    DELETE s FROM #Src s
     WHERE EXISTS (SELECT 1 FROM dbo.IgOperaciones o WHERE o.IdCompania = @IdCompania AND o.EsAutomatica = 1
                      AND o.IdTipoDocumento = @IdTipoDocumento AND o.Fecha = s.Fecha AND o.IdConcepto = s.IdConcepto);

    -- Numeracion: continua la ultima de cada cuenta (DP)
    ;WITH n AS (
        SELECT s.*, Seq = ROW_NUMBER() OVER (PARTITION BY s.IdCuenta ORDER BY s.Fecha, s.TipFactura)
          FROM #Src s WHERE s.IdConcepto IS NOT NULL AND s.IdCuenta IS NOT NULL)
    UPDATE n SET Orden = Seq;

    INSERT INTO dbo.IgOperaciones (IdCompania, UsuarioId, Numero, Fecha, Importe, IdTipoDocumento, Origen, IdConcepto, Nota,
                                   CuentaId, CategoriaId, Estado, EsAutomatica)
    SELECT @IdCompania, @IdUsuario,
           s.Orden + ISNULL((SELECT MAX(o.Numero) FROM dbo.IgOperaciones o WHERE o.CuentaId = s.IdCuenta AND o.IdTipoDocumento = @IdTipoDocumento), 0),
           s.Fecha, s.Importe, @IdTipoDocumento, 1, s.IdConcepto, N'Carga automatica de ingresos', s.IdCuenta, s.IdGrupo, 1, 1
      FROM #Src s WHERE s.IdConcepto IS NOT NULL AND s.IdCuenta IS NOT NULL;
    DECLARE @Cargadas INT = @@ROWCOUNT;

    COMMIT TRANSACTION;
    SELECT Cargadas = @Cargadas, SinConcepto = @SinConcepto, SinCuenta = @SinCuenta;
END
GO

-- Compatibilidad con los llamadores historicos
CREATE OR ALTER PROCEDURE dbo.spIgIngresos
    @pCompania INT, @pFecha DATE, @IdUsuario INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @IdUsuario IS NULL SELECT @IdUsuario = MIN(IdUsuario) FROM dbo.Usuarios WHERE RTRIM(Estado) = 'A';
    DECLARE @Desde DATE = DATEFROMPARTS(YEAR(@pFecha), MONTH(@pFecha), 1);
    DECLARE @Hasta DATE = EOMONTH(@pFecha);
    EXEC dbo.spIgIngresosAuto @pCompania, @Desde, @Hasta, @IdUsuario;
END
GO

-- Se ejecuta al iniciar sesion (Main.aspx) con el dia anterior
CREATE OR ALTER PROCEDURE dbo.sp_IngresosDia
    @pCompania INT, @pFecha DATE, @IdUsuario INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @IdUsuario IS NULL SELECT @IdUsuario = MIN(IdUsuario) FROM dbo.Usuarios WHERE RTRIM(Estado) = 'A';
    IF @IdUsuario IS NULL RETURN;   -- sin usuarios no hay a quien atribuir la carga
    EXEC dbo.spIgIngresosAuto @pCompania, @pFecha, @pFecha, @IdUsuario;
END
GO

PRINT 'Fase 6 IG (procedimientos) completada.';
GO
