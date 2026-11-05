/*
  MODULO INGRESOS Y GASTOS (IG) - Fase 6: Integridad y normalizacion de las tablas base

  Tablas: IgTiposEstados, IgTiposOperaciones, IgTiposCuentas, igTiposDocumentos, IgGrupos, IgConceptos,
          IgCuentas, IgOperaciones.

  PROBLEMAS ENCONTRADOS
   1. Ninguna tabla tenia claves foraneas, UNIQUE ni CHECK: nada impedia huerfanos ni duplicados.
   2. Estados con 4 tipos distintos (nchar(1), nchar(2), int, NULL permitido) y sin catalogo enlazado,
      pese a existir IgTiposEstados.
   3. Dependencia transitiva en IgOperaciones: Origen y CategoriaId se derivan de IdConcepto
      (IgConceptos.Origen / IgConceptos.IdGrupo) y quedaban libres de contradecirlo.
   4. IgConceptos.CuentaIng guardaba un NUMERO de cuenta como texto (nchar) en vez de apuntar a IgCuentas.
   5. IgCuentas.TipoCuenta era texto libre (CORRIENTE/AHORROS) aunque existe IgTiposCuentas.
   6. IgGrupos.idCliente es en realidad la compania (se renombra a IdCompania).
   7. Columnas obligatorias en la practica pero NULL (Descripcion, IdGrupo, Origen, IdConcepto, Balance...).
   8. IgOperaciones sin compania propia (necesaria para numeracion y filtros) ni Beneficiario (usado por cheques).
   9. IgTiposCuentas.UsuarioId NOT NULL en un catalogo global.

  CAMBIOS
   - Estado de todas las tablas = int NOT NULL FK a IgTiposEstados (1 Activo, 2 Inactivo, 3 Anulado).
     En IgCuentas se llama IdEstado y se conserva Estado como columna CALCULADA ('A','I','X') para que el
     codigo de las fases 1-5 siga leyendolo sin cambios.
   - IgOperaciones: integridad referencial completa. Origen y CategoriaId se conservan pero ligados al
     concepto con claves compuestas (IdConcepto, Origen) y (IdConcepto, CategoriaId): no pueden contradecirlo.
     La compania se protege con claves compuestas (IdCompania, CuentaId) y (CategoriaId, IdCompania).
   - Conceptos pertenecen a un grupo (IdGrupo NOT NULL) y el grupo a una compania.

  Ejecutar con sqlcmd -I. Seguro de re-ejecutar.
*/

-- ============================================================
-- 1. Catalogos simples: IgTiposEstados, IgTiposOperaciones
-- ============================================================
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_IgTiposEstados_Descripcion')
    ALTER TABLE dbo.IgTiposEstados ADD CONSTRAINT UQ_IgTiposEstados_Descripcion UNIQUE (Descripcion);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_IgTiposOperaciones_Descripcion')
    ALTER TABLE dbo.IgTiposOperaciones ADD CONSTRAINT UQ_IgTiposOperaciones_Descripcion UNIQUE (Descripcion);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposEstados WHERE Id = 1)
    INSERT INTO dbo.IgTiposEstados (Id, Descripcion) VALUES (1, N'Activo');
IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposEstados WHERE Id = 2)
    INSERT INTO dbo.IgTiposEstados (Id, Descripcion) VALUES (2, N'Inactivo');
IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposEstados WHERE Id = 3)
    INSERT INTO dbo.IgTiposEstados (Id, Descripcion) VALUES (3, N'Anulado');
GO

-- 1 = Ingresos, 2 = Gastos (mismos codigos que el antiguo viC_Origenes)
IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposOperaciones)
BEGIN
    SET IDENTITY_INSERT dbo.IgTiposOperaciones ON;
    INSERT INTO dbo.IgTiposOperaciones (Id, Descripcion) VALUES (1, N'Ingresos'), (2, N'Gastos');
    SET IDENTITY_INSERT dbo.IgTiposOperaciones OFF;
END
GO

-- ============================================================
-- 2. IgTiposCuentas
-- ============================================================
ALTER TABLE dbo.IgTiposCuentas ALTER COLUMN UsuarioId INT NULL;   -- catalogo global: el usuario es solo auditoria
IF COL_LENGTH('dbo.IgTiposCuentas', 'Estado') IS NULL
    ALTER TABLE dbo.IgTiposCuentas ADD Estado INT NOT NULL CONSTRAINT DF_IgTiposCuentas_Estado DEFAULT 1;
GO
IF OBJECT_ID('dbo.DF_IgTiposCuentas_Orden', 'D') IS NULL
    ALTER TABLE dbo.IgTiposCuentas ADD CONSTRAINT DF_IgTiposCuentas_Orden DEFAULT 0 FOR Orden;
IF OBJECT_ID('dbo.CK_IgTiposCuentas_Orden', 'C') IS NULL
    ALTER TABLE dbo.IgTiposCuentas ADD CONSTRAINT CK_IgTiposCuentas_Orden CHECK (Orden >= 0);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_IgTiposCuentas_Nombre')
    ALTER TABLE dbo.IgTiposCuentas ADD CONSTRAINT UQ_IgTiposCuentas_Nombre UNIQUE (Nombre);
IF OBJECT_ID('dbo.FK_IgTiposCuentas_Estado', 'F') IS NULL
    ALTER TABLE dbo.IgTiposCuentas ADD CONSTRAINT FK_IgTiposCuentas_Estado FOREIGN KEY (Estado) REFERENCES dbo.IgTiposEstados (Id);
IF OBJECT_ID('dbo.FK_IgTiposCuentas_Usuario', 'F') IS NULL
    ALTER TABLE dbo.IgTiposCuentas ADD CONSTRAINT FK_IgTiposCuentas_Usuario FOREIGN KEY (UsuarioId) REFERENCES dbo.Usuarios (IdUsuario);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.IgTiposCuentas)
BEGIN
    SET IDENTITY_INSERT dbo.IgTiposCuentas ON;
    INSERT INTO dbo.IgTiposCuentas (Id, Nombre, UsuarioId, Orden, Estado) VALUES (1, N'Corriente', NULL, 1, 1), (2, N'Ahorros', NULL, 2, 1);
    SET IDENTITY_INSERT dbo.IgTiposCuentas OFF;
END
GO

-- ============================================================
-- 3. igTiposDocumentos
-- ============================================================
-- Estado nchar -> int (A=1, I=2, otro=3)
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.igTiposDocumentos') AND name = 'Estado'
              AND system_type_id IN (239, 175))   -- nchar / char
BEGIN
    ALTER TABLE dbo.igTiposDocumentos ADD EstadoNuevo INT NULL;
    EXEC('UPDATE dbo.igTiposDocumentos SET EstadoNuevo = CASE RTRIM(Estado) WHEN ''A'' THEN 1 WHEN ''I'' THEN 2 ELSE 3 END');
    ALTER TABLE dbo.igTiposDocumentos DROP COLUMN Estado;
    EXEC sp_rename 'dbo.igTiposDocumentos.EstadoNuevo', 'Estado', 'COLUMN';
END
GO
UPDATE dbo.igTiposDocumentos SET Estado = 1 WHERE Estado IS NULL;
UPDATE dbo.igTiposDocumentos SET Descripcion = IdTipDoc WHERE Descripcion IS NULL;
ALTER TABLE dbo.igTiposDocumentos ALTER COLUMN Estado INT NOT NULL;
ALTER TABLE dbo.igTiposDocumentos ALTER COLUMN Descripcion NVARCHAR(40) NOT NULL;
GO
IF OBJECT_ID('dbo.DF_igTiposDocumentos_Estado', 'D') IS NULL
    ALTER TABLE dbo.igTiposDocumentos ADD CONSTRAINT DF_igTiposDocumentos_Estado DEFAULT 1 FOR Estado;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_igTiposDocumentos_IdTipDoc')
    ALTER TABLE dbo.igTiposDocumentos ADD CONSTRAINT UQ_igTiposDocumentos_IdTipDoc UNIQUE (IdTipDoc);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_igTiposDocumentos_Descripcion')
    ALTER TABLE dbo.igTiposDocumentos ADD CONSTRAINT UQ_igTiposDocumentos_Descripcion UNIQUE (Descripcion);
IF OBJECT_ID('dbo.FK_igTiposDocumentos_Estado', 'F') IS NULL
    ALTER TABLE dbo.igTiposDocumentos ADD CONSTRAINT FK_igTiposDocumentos_Estado FOREIGN KEY (Estado) REFERENCES dbo.IgTiposEstados (Id);
GO

-- DP = Deposito (ingresos), CK = Cheque (gastos): codigos que usa el sistema desde siempre
IF NOT EXISTS (SELECT 1 FROM dbo.igTiposDocumentos WHERE IdTipDoc = N'DP')
    INSERT INTO dbo.igTiposDocumentos (IdTipDoc, Descripcion) VALUES (N'DP', N'Deposito');
IF NOT EXISTS (SELECT 1 FROM dbo.igTiposDocumentos WHERE IdTipDoc = N'CK')
    INSERT INTO dbo.igTiposDocumentos (IdTipDoc, Descripcion) VALUES (N'CK', N'Cheque');
GO

-- ============================================================
-- 4. IgGrupos
-- ============================================================
IF COL_LENGTH('dbo.IgGrupos', 'idCliente') IS NOT NULL AND COL_LENGTH('dbo.IgGrupos', 'IdCompania') IS NULL
    EXEC sp_rename 'dbo.IgGrupos.idCliente', 'IdCompania', 'COLUMN';
GO
UPDATE dbo.IgGrupos SET Estado = 1 WHERE Estado IS NULL;
UPDATE dbo.IgGrupos SET Descripcion = N'Grupo ' + CAST(Id AS NVARCHAR(10)) WHERE Descripcion IS NULL;
ALTER TABLE dbo.IgGrupos ALTER COLUMN Estado INT NOT NULL;
ALTER TABLE dbo.IgGrupos ALTER COLUMN Descripcion NVARCHAR(40) NOT NULL;
GO
IF OBJECT_ID('dbo.DF_IgGrupos_Estado', 'D') IS NULL
    ALTER TABLE dbo.IgGrupos ADD CONSTRAINT DF_IgGrupos_Estado DEFAULT 1 FOR Estado;
IF OBJECT_ID('dbo.FK_IgGrupos_Compania', 'F') IS NULL
    ALTER TABLE dbo.IgGrupos ADD CONSTRAINT FK_IgGrupos_Compania FOREIGN KEY (IdCompania) REFERENCES dbo.Companias (IdCompania);
IF OBJECT_ID('dbo.FK_IgGrupos_Estado', 'F') IS NULL
    ALTER TABLE dbo.IgGrupos ADD CONSTRAINT FK_IgGrupos_Estado FOREIGN KEY (Estado) REFERENCES dbo.IgTiposEstados (Id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_IgGrupos_Compania_Descripcion')
    ALTER TABLE dbo.IgGrupos ADD CONSTRAINT UQ_IgGrupos_Compania_Descripcion UNIQUE (IdCompania, Descripcion);
-- Objetivo de la clave compuesta de IgOperaciones (categoria + compania)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_IgGrupos_Id_Compania')
    ALTER TABLE dbo.IgGrupos ADD CONSTRAINT UQ_IgGrupos_Id_Compania UNIQUE (Id, IdCompania);
GO

-- ============================================================
-- 5. IgCuentas: tipo de cuenta por FK y estado normalizado
-- ============================================================
IF COL_LENGTH('dbo.IgCuentas', 'IdTipoCuenta') IS NULL
    ALTER TABLE dbo.IgCuentas ADD IdTipoCuenta INT NULL;
GO
IF COL_LENGTH('dbo.IgCuentas', 'TipoCuenta') IS NOT NULL
    EXEC('UPDATE c SET IdTipoCuenta = ISNULL((SELECT TOP 1 t.Id FROM dbo.IgTiposCuentas t WHERE UPPER(t.Nombre) = UPPER(c.TipoCuenta)), 1)
            FROM dbo.IgCuentas c WHERE c.IdTipoCuenta IS NULL');
UPDATE dbo.IgCuentas SET IdTipoCuenta = 1 WHERE IdTipoCuenta IS NULL;
GO
ALTER TABLE dbo.IgCuentas ALTER COLUMN IdTipoCuenta INT NOT NULL;
GO
IF OBJECT_ID('dbo.CK_IgCuentas_TipoCuenta', 'C') IS NOT NULL ALTER TABLE dbo.IgCuentas DROP CONSTRAINT CK_IgCuentas_TipoCuenta;
IF OBJECT_ID('dbo.DF_IgCuentas_TipoCuenta', 'D') IS NOT NULL ALTER TABLE dbo.IgCuentas DROP CONSTRAINT DF_IgCuentas_TipoCuenta;
IF COL_LENGTH('dbo.IgCuentas', 'TipoCuenta') IS NOT NULL ALTER TABLE dbo.IgCuentas DROP COLUMN TipoCuenta;
GO
IF OBJECT_ID('dbo.FK_IgCuentas_TipoCuenta', 'F') IS NULL
    ALTER TABLE dbo.IgCuentas ADD CONSTRAINT FK_IgCuentas_TipoCuenta FOREIGN KEY (IdTipoCuenta) REFERENCES dbo.IgTiposCuentas (Id);
GO

-- Estado nchar(1) -> IdEstado int FK; Estado queda como columna calculada de compatibilidad
IF COL_LENGTH('dbo.IgCuentas', 'IdEstado') IS NULL
BEGIN
    ALTER TABLE dbo.IgCuentas ADD IdEstado INT NOT NULL CONSTRAINT DF_IgCuentas_IdEstado DEFAULT 1;
END
GO
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.IgCuentas') AND name = 'Estado' AND is_computed = 0)
BEGIN
    EXEC('UPDATE dbo.IgCuentas SET IdEstado = CASE RTRIM(Estado) WHEN ''A'' THEN 1 WHEN ''I'' THEN 2 ELSE 3 END');
    ALTER TABLE dbo.IgCuentas DROP COLUMN Estado;
END
GO
IF COL_LENGTH('dbo.IgCuentas', 'Estado') IS NULL
    ALTER TABLE dbo.IgCuentas ADD Estado AS (CASE IdEstado WHEN 1 THEN N'A' WHEN 2 THEN N'I' ELSE N'X' END);
GO
IF OBJECT_ID('dbo.FK_IgCuentas_Estado', 'F') IS NULL
    ALTER TABLE dbo.IgCuentas ADD CONSTRAINT FK_IgCuentas_Estado FOREIGN KEY (IdEstado) REFERENCES dbo.IgTiposEstados (Id);
IF OBJECT_ID('dbo.FK_IgCuentas_Compania', 'F') IS NULL
    ALTER TABLE dbo.IgCuentas ADD CONSTRAINT FK_IgCuentas_Compania FOREIGN KEY (IdCompania) REFERENCES dbo.Companias (IdCompania);
GO

UPDATE dbo.IgCuentas SET DescCuenta = NumCuenta WHERE DescCuenta IS NULL;
UPDATE dbo.IgCuentas SET Balance = SaldoInicial WHERE Balance IS NULL;
ALTER TABLE dbo.IgCuentas ALTER COLUMN DescCuenta NVARCHAR(80) NOT NULL;
ALTER TABLE dbo.IgCuentas ALTER COLUMN Balance DECIMAL(18,2) NOT NULL;
GO
IF OBJECT_ID('dbo.DF_IgCuentas_Balance', 'D') IS NULL
    ALTER TABLE dbo.IgCuentas ADD CONSTRAINT DF_IgCuentas_Balance DEFAULT 0 FOR Balance;
-- Objetivo de la clave compuesta de IgOperaciones (cuenta + compania)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_IgCuentas_Id_Compania')
    ALTER TABLE dbo.IgCuentas ADD CONSTRAINT UQ_IgCuentas_Id_Compania UNIQUE (IdCuenta, IdCompania);
GO

-- ============================================================
-- 6. IgConceptos
-- ============================================================
-- CuentaIng (numero de cuenta como texto) -> IdCuentaIng (FK a IgCuentas)
IF COL_LENGTH('dbo.IgConceptos', 'IdCuentaIng') IS NULL
    ALTER TABLE dbo.IgConceptos ADD IdCuentaIng INT NULL;
GO
IF COL_LENGTH('dbo.IgConceptos', 'CuentaIng') IS NOT NULL
BEGIN
    EXEC('UPDATE k SET IdCuentaIng = (SELECT TOP 1 c.IdCuenta FROM dbo.IgCuentas c WHERE RTRIM(c.NumCuenta) = RTRIM(k.CuentaIng) ORDER BY c.IdCuenta)
            FROM dbo.IgConceptos k WHERE k.IdCuentaIng IS NULL AND k.CuentaIng IS NOT NULL');
    ALTER TABLE dbo.IgConceptos DROP COLUMN CuentaIng;
END
GO

-- Enlace EXPLICITO con el tipo de factura que alimenta el concepto en la carga automatica de ingresos.
-- Antes se enlazaban por coincidencia de numeros (IdConcepto = TipFactura): fragil con IDENTITY.
IF COL_LENGTH('dbo.IgConceptos', 'IdTipFactura') IS NULL
    ALTER TABLE dbo.IgConceptos ADD IdTipFactura INT NULL;
GO
IF OBJECT_ID('dbo.CK_IgConceptos_TipFactura', 'C') IS NULL
    ALTER TABLE dbo.IgConceptos ADD CONSTRAINT CK_IgConceptos_TipFactura CHECK (IdTipFactura IS NULL OR IdTipFactura > 0);
GO

-- Estado nchar(1) -> int
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.IgConceptos') AND name = 'Estado' AND system_type_id IN (239, 175))
BEGIN
    ALTER TABLE dbo.IgConceptos ADD EstadoNuevo INT NULL;
    EXEC('UPDATE dbo.IgConceptos SET EstadoNuevo = CASE RTRIM(Estado) WHEN ''A'' THEN 1 WHEN ''I'' THEN 2 ELSE 3 END');
    ALTER TABLE dbo.IgConceptos DROP COLUMN Estado;
    EXEC sp_rename 'dbo.IgConceptos.EstadoNuevo', 'Estado', 'COLUMN';
END
GO
UPDATE dbo.IgConceptos SET Estado = 1 WHERE Estado IS NULL;
-- Filas incompletas del modelo anterior (si las hubiera) se rechazan en vez de inventar datos
IF EXISTS (SELECT 1 FROM dbo.IgConceptos WHERE Descripcion IS NULL OR IdGrupo IS NULL OR Origen IS NULL)
    THROW 50000, 'IgConceptos tiene filas sin Descripcion, Grupo u Origen: corrijalas antes de normalizar.', 1;
GO
ALTER TABLE dbo.IgConceptos ALTER COLUMN Descripcion NVARCHAR(40) NOT NULL;
ALTER TABLE dbo.IgConceptos ALTER COLUMN IdGrupo INT NOT NULL;
ALTER TABLE dbo.IgConceptos ALTER COLUMN Origen INT NOT NULL;
ALTER TABLE dbo.IgConceptos ALTER COLUMN Estado INT NOT NULL;
GO
IF OBJECT_ID('dbo.DF_IgConceptos_Estado', 'D') IS NULL
    ALTER TABLE dbo.IgConceptos ADD CONSTRAINT DF_IgConceptos_Estado DEFAULT 1 FOR Estado;
IF OBJECT_ID('dbo.FK_IgConceptos_Grupo', 'F') IS NULL
    ALTER TABLE dbo.IgConceptos ADD CONSTRAINT FK_IgConceptos_Grupo FOREIGN KEY (IdGrupo) REFERENCES dbo.IgGrupos (Id);
IF OBJECT_ID('dbo.FK_IgConceptos_TipoOperacion', 'F') IS NULL
    ALTER TABLE dbo.IgConceptos ADD CONSTRAINT FK_IgConceptos_TipoOperacion FOREIGN KEY (Origen) REFERENCES dbo.IgTiposOperaciones (Id);
IF OBJECT_ID('dbo.FK_IgConceptos_Estado', 'F') IS NULL
    ALTER TABLE dbo.IgConceptos ADD CONSTRAINT FK_IgConceptos_Estado FOREIGN KEY (Estado) REFERENCES dbo.IgTiposEstados (Id);
IF OBJECT_ID('dbo.FK_IgConceptos_CuentaIng', 'F') IS NULL
    ALTER TABLE dbo.IgConceptos ADD CONSTRAINT FK_IgConceptos_CuentaIng FOREIGN KEY (IdCuentaIng) REFERENCES dbo.IgCuentas (IdCuenta);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_IgConceptos_Grupo_Descripcion')
    ALTER TABLE dbo.IgConceptos ADD CONSTRAINT UQ_IgConceptos_Grupo_Descripcion UNIQUE (IdGrupo, Descripcion);
-- Objetivos de las claves compuestas de IgOperaciones (concepto + origen / concepto + grupo)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_IgConceptos_Id_Origen')
    ALTER TABLE dbo.IgConceptos ADD CONSTRAINT UQ_IgConceptos_Id_Origen UNIQUE (IdConcepto, Origen);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_IgConceptos_Id_Grupo')
    ALTER TABLE dbo.IgConceptos ADD CONSTRAINT UQ_IgConceptos_Id_Grupo UNIQUE (IdConcepto, IdGrupo);
GO

-- ============================================================
-- 7. IgOperaciones
-- ============================================================
IF COL_LENGTH('dbo.IgOperaciones', 'IdCompania') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD IdCompania INT NULL;
IF COL_LENGTH('dbo.IgOperaciones', 'Beneficiario') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD Beneficiario NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.IgOperaciones', 'FechaRegistro') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD FechaRegistro DATETIME2(0) NOT NULL CONSTRAINT DF_IgOperaciones_FechaRegistro DEFAULT SYSDATETIME();
-- Distingue lo generado por la carga automatica de ingresos de lo digitado: la recarga solo
-- reemplaza lo automatico (antes borraba tambien los depositos manuales del mes)
IF COL_LENGTH('dbo.IgOperaciones', 'EsAutomatica') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD EsAutomatica BIT NOT NULL CONSTRAINT DF_IgOperaciones_EsAutomatica DEFAULT 0;
GO
-- La compania se toma de la cuenta; Origen y categoria, del concepto
UPDATE o SET IdCompania = c.IdCompania FROM dbo.IgOperaciones o INNER JOIN dbo.IgCuentas c ON c.IdCuenta = o.CuentaId WHERE o.IdCompania IS NULL;
UPDATE o SET Origen = k.Origen FROM dbo.IgOperaciones o INNER JOIN dbo.IgConceptos k ON k.IdConcepto = o.IdConcepto WHERE o.Origen IS NULL;
IF EXISTS (SELECT 1 FROM dbo.IgOperaciones WHERE IdCompania IS NULL OR IdConcepto IS NULL OR Origen IS NULL)
    THROW 50000, 'IgOperaciones tiene filas sin cuenta, concepto u origen resolvibles: corrijalas antes de normalizar.', 1;
GO
ALTER TABLE dbo.IgOperaciones ALTER COLUMN IdCompania INT NOT NULL;
ALTER TABLE dbo.IgOperaciones ALTER COLUMN Origen INT NOT NULL;
ALTER TABLE dbo.IgOperaciones ALTER COLUMN IdConcepto INT NOT NULL;
GO
IF OBJECT_ID('dbo.DF_IgOperaciones_Estado', 'D') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT DF_IgOperaciones_Estado DEFAULT 1 FOR Estado;

IF OBJECT_ID('dbo.FK_IgOperaciones_Usuario', 'F') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT FK_IgOperaciones_Usuario FOREIGN KEY (UsuarioId) REFERENCES dbo.Usuarios (IdUsuario);
IF OBJECT_ID('dbo.FK_IgOperaciones_TipoDocumento', 'F') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT FK_IgOperaciones_TipoDocumento FOREIGN KEY (IdTipoDocumento) REFERENCES dbo.igTiposDocumentos (Id);
IF OBJECT_ID('dbo.FK_IgOperaciones_TipoOperacion', 'F') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT FK_IgOperaciones_TipoOperacion FOREIGN KEY (Origen) REFERENCES dbo.IgTiposOperaciones (Id);
IF OBJECT_ID('dbo.FK_IgOperaciones_Estado', 'F') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT FK_IgOperaciones_Estado FOREIGN KEY (Estado) REFERENCES dbo.IgTiposEstados (Id);
IF OBJECT_ID('dbo.FK_IgOperaciones_Compania', 'F') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT FK_IgOperaciones_Compania FOREIGN KEY (IdCompania) REFERENCES dbo.Companias (IdCompania);
-- La cuenta debe ser de la misma compania que la operacion
IF OBJECT_ID('dbo.FK_IgOperaciones_Cuenta', 'F') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT FK_IgOperaciones_Cuenta FOREIGN KEY (CuentaId, IdCompania) REFERENCES dbo.IgCuentas (IdCuenta, IdCompania);
-- Origen y categoria no pueden contradecir al concepto (dependencia transitiva protegida)
IF OBJECT_ID('dbo.FK_IgOperaciones_Concepto_Origen', 'F') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT FK_IgOperaciones_Concepto_Origen FOREIGN KEY (IdConcepto, Origen) REFERENCES dbo.IgConceptos (IdConcepto, Origen);
IF OBJECT_ID('dbo.FK_IgOperaciones_Concepto_Grupo', 'F') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT FK_IgOperaciones_Concepto_Grupo FOREIGN KEY (IdConcepto, CategoriaId) REFERENCES dbo.IgConceptos (IdConcepto, IdGrupo);
-- La categoria (grupo) debe ser de la misma compania
IF OBJECT_ID('dbo.FK_IgOperaciones_Categoria', 'F') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT FK_IgOperaciones_Categoria FOREIGN KEY (CategoriaId, IdCompania) REFERENCES dbo.IgGrupos (Id, IdCompania);

IF OBJECT_ID('dbo.CK_IgOperaciones_Importe', 'C') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT CK_IgOperaciones_Importe CHECK (Importe > 0);
IF OBJECT_ID('dbo.CK_IgOperaciones_Numero', 'C') IS NULL
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT CK_IgOperaciones_Numero CHECK (Numero > 0);
-- Un numero de documento no se repite por cuenta y tipo (las anuladas conservan su numero)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_IgOperaciones_Cuenta_Tipo_Numero')
    ALTER TABLE dbo.IgOperaciones ADD CONSTRAINT UQ_IgOperaciones_Cuenta_Tipo_Numero UNIQUE (CuentaId, IdTipoDocumento, Numero);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_IgOperaciones_Compania_Fecha')
    CREATE INDEX IX_IgOperaciones_Compania_Fecha ON dbo.IgOperaciones (IdCompania, Fecha) INCLUDE (Importe, Origen, Estado);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_IgOperaciones_Concepto')
    CREATE INDEX IX_IgOperaciones_Concepto ON dbo.IgOperaciones (IdConcepto);
GO

PRINT 'Fase 6 IG (normalizacion de tablas base) completada.';
GO
