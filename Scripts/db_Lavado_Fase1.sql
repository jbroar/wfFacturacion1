-- ============================================================================
-- Modulo de lavado de vehiculos (WebForms, Pages\LV)
-- Reutiliza las tablas Serv* existentes. Agrega:
--   * ServClientesServicio      precio de cada servicio por cliente
--   * sp_ServClientes_Asodumiha_asegurar
--   * sp_ServClientesServicio_list / _mant
--   * sp_ServFacturas_Lavado_Crear   (factura + detalle + NCF en una transaccion)
--   * sp_ServFacturas_PendContado_list
--   * ServReciboDetalleType + sp_ServRecibos_Crear
-- Ejecutar con: sqlcmd -I -b -i db_Lavado_Fase1.sql   (idempotente)
--
-- NOTA: sp_ServFacturas_POS_FinalizarVenta hace  EXEC @NumFactura = sp_FacturaSecuenciaMensual_next
-- pero _next devuelve el numero en un result set (no con RETURN), asi que @NumFactura queda en 0.
-- Los procedimientos nuevos capturan el result set con INSERT ... EXEC.
-- ============================================================================

-- 1) Tabla de precios por cliente y servicio ---------------------------------
IF OBJECT_ID(N'dbo.ServClientesServicio', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ServClientesServicio
    (
        Id         int IDENTITY(1,1) NOT NULL CONSTRAINT PK_ServClientesServicio PRIMARY KEY,
        IdCliente  int NOT NULL CONSTRAINT FK_ServClientesServicio_Cliente  REFERENCES dbo.ServClientes (IdCliente),
        IdServicio int NOT NULL CONSTRAINT FK_ServClientesServicio_Servicio REFERENCES dbo.ServServicios (IdServicio),
        Precio     numeric(18, 2) NOT NULL CONSTRAINT DF_ServClientesServicio_Precio DEFAULT (0),
        CONSTRAINT UQ_ServClientesServicio UNIQUE (IdCliente, IdServicio)
    );
END;
GO

-- 2) Cliente base: Asodumiha (vehiculos que no pertenecen a una compania) ------
CREATE OR ALTER PROCEDURE dbo.sp_ServClientes_Asodumiha_asegurar
(
    @IdCompania int
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @IdCliente int;

    SELECT TOP (1) @IdCliente = IdCliente
      FROM dbo.ServClientes
     WHERE IdCompania = @IdCompania
       AND NombreComp = N'ASODUMIHA';

    IF @IdCliente IS NULL
    BEGIN
        INSERT INTO dbo.ServClientes (IdCompania, Documento, NombreComp, Direccion, Contacto, Telefono, Celular, Correo, Estado)
        SELECT @IdCompania, ISNULL(c.Rnc, N''), N'ASODUMIHA', ISNULL(c.Direccion, N''), N'', ISNULL(c.Telefono, N''), N'', N'', N'A'
          FROM (SELECT 1 AS x) d
          LEFT JOIN dbo.Companias c ON c.IdCompania = @IdCompania;

        SET @IdCliente = SCOPE_IDENTITY();
    END;

    SELECT @IdCliente AS IdCliente;
END;
GO

-- 3) Precios por cliente ------------------------------------------------------
-- Todos los servicios activos; los que no tienen precio asignado salen con 0.
CREATE OR ALTER PROCEDURE dbo.sp_ServClientesServicio_list
(
    @IdCliente int
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT s.IdServicio,
           s.Descripcion,
           ISNULL(p.Precio, 0) AS Precio
      FROM dbo.ServServicios s
      LEFT JOIN dbo.ServClientesServicio p
             ON p.IdServicio = s.IdServicio
            AND p.IdCliente = @IdCliente
     WHERE s.Estado = N'A'
     ORDER BY s.Descripcion;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ServClientesServicio_mant
(
    @IdCliente  int,
    @IdServicio int,
    @Precio     numeric(18, 2)
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @Precio < 0
    BEGIN
        RAISERROR('El precio no puede ser negativo.', 16, 1);
        RETURN -1;
    END;

    UPDATE dbo.ServClientesServicio
       SET Precio = @Precio
     WHERE IdCliente = @IdCliente
       AND IdServicio = @IdServicio;

    IF @@ROWCOUNT = 0
    BEGIN
        INSERT INTO dbo.ServClientesServicio (IdCliente, IdServicio, Precio)
        VALUES (@IdCliente, @IdServicio, @Precio);
    END;
END;
GO

-- 4) Factura de lavado --------------------------------------------------------
-- Las facturas al contado quedan pendientes de cobro (Cobrado = 0) hasta que se
-- les aplica un recibo en servRecibos.aspx.
CREATE OR ALTER PROCEDURE dbo.sp_ServFacturas_Lavado_Crear
(
    @IdCompania          int,
    @FecFactura          date,
    @IdCliente           int,
    @IdVehiculo          int,
    @Chofer              nvarchar(80),
    @Condicion           int,
    @Comentario          nvarchar(256),
    @SolicitaNcf         bit,
    @IdTipoComprobante   int = NULL,
    @FiscalDocumento     nvarchar(20) = NULL,
    @FiscalDocumentoTipo nvarchar(10) = NULL,
    @FiscalNombre        nvarchar(200) = NULL,
    @Usuario             nvarchar(256),
    @Detalles            dbo.ServFacturaPosDetalleType READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @InicioTran int = @@TRANCOUNT,
            @NumFactura int,
            @IdFactura int,
            @IdComprobanteSecuencia int = NULL,
            @NCF nvarchar(20) = NULL,
            @FechaVencimiento datetime = NULL,
            @Importe numeric(18, 2),
            @TipoComprobanteCodigo nvarchar(3);

    IF @IdCliente <= 0 OR @IdVehiculo <= 0 OR ISNULL(LTRIM(RTRIM(@Chofer)), '') = ''
    BEGIN
        RAISERROR('Datos basicos incompletos: cliente, vehiculo y chofer son obligatorios.', 16, 1);
        RETURN -1;
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.ServClientes WHERE IdCliente = @IdCliente AND IdCompania = @IdCompania)
    BEGIN
        RAISERROR('El cliente no pertenece a la compania.', 16, 1);
        RETURN -1;
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.ServVehiculos WHERE IdVehiculo = @IdVehiculo AND IdCliente = @IdCliente)
    BEGIN
        RAISERROR('El vehiculo no pertenece al cliente.', 16, 1);
        RETURN -1;
    END;

    IF NOT EXISTS (SELECT 1 FROM @Detalles)
    BEGIN
        RAISERROR('Debe seleccionar al menos un servicio.', 16, 1);
        RETURN -2;
    END;

    IF EXISTS (SELECT 1 FROM @Detalles WHERE IdServicio <= 0 OR Precio <= 0)
    BEGIN
        RAISERROR('Todos los servicios deben tener precio mayor que cero.', 16, 1);
        RETURN -3;
    END;

    IF @SolicitaNcf = 1 AND ISNULL(@IdTipoComprobante, 0) <= 0
    BEGIN
        RAISERROR('Debe seleccionar un tipo de comprobante.', 16, 1);
        RETURN -4;
    END;

    IF @SolicitaNcf = 1
    BEGIN
        SELECT @TipoComprobanteCodigo = Codigo
          FROM dbo.ServComprobanteTipos
         WHERE IdTipoComprobante = @IdTipoComprobante;
    END;

    IF @SolicitaNcf = 1
       AND @TipoComprobanteCodigo = N'B01'
       AND (   ISNULL(LTRIM(RTRIM(@FiscalDocumento)), '') = ''
            OR ISNULL(LTRIM(RTRIM(@FiscalDocumentoTipo)), '') = ''
            OR ISNULL(LTRIM(RTRIM(@FiscalNombre)), '') = '')
    BEGIN
        RAISERROR('Debe indicar documento y nombre fiscal para comprobante B01.', 16, 1);
        RETURN -5;
    END;

    SELECT @Importe = SUM(Precio) FROM @Detalles;

    BEGIN TRY
        IF @InicioTran = 0
            BEGIN TRANSACTION;

        DECLARE @Sec TABLE (Numero int, Secuencia int);

        INSERT INTO @Sec (Numero, Secuencia)
        EXEC dbo.sp_FacturaSecuenciaMensual_next
             @IdCompania = @IdCompania,
             @Modulo = 'SERVICIO',
             @FechaFactura = @FecFactura,
             @Usuario = @Usuario;

        SELECT @NumFactura = Numero FROM @Sec;

        IF @SolicitaNcf = 1
        BEGIN
            EXEC dbo.sp_ServComprobanteConsumir
                 @IdTipoComprobante = @IdTipoComprobante,
                 @Usuario = @Usuario,
                 @IdComprobanteSecuencia = @IdComprobanteSecuencia OUTPUT,
                 @NCF = @NCF OUTPUT,
                 @FechaVencimiento = @FechaVencimiento OUTPUT;
        END;

        INSERT INTO dbo.ServFacturas
               (NumFactura, FecFactura, IdCliente, IdVehiculo, Chofer, TipFactura, FecPago, Condicion,
                Importe, Cobrado, Comentario, Estado, UsuarioCrea, FechaCrea, UsuarioModifica, FechaModifica,
                IdTipoComprobante, IdComprobanteSecuencia, NCF,
                FiscalDocumento, FiscalDocumentoTipo, FiscalNombre)
        VALUES (@NumFactura, @FecFactura, @IdCliente, @IdVehiculo, LTRIM(RTRIM(@Chofer)), 9, '29991231', @Condicion,
                @Importe, 0, @Comentario, N'A', @Usuario, GETDATE(), @Usuario, GETDATE(),
                CASE WHEN @SolicitaNcf = 1 THEN @IdTipoComprobante END,
                @IdComprobanteSecuencia, @NCF,
                CASE WHEN @TipoComprobanteCodigo = N'B01' THEN @FiscalDocumento END,
                CASE WHEN @TipoComprobanteCodigo = N'B01' THEN @FiscalDocumentoTipo END,
                CASE WHEN @TipoComprobanteCodigo = N'B01' THEN @FiscalNombre END);

        SET @IdFactura = SCOPE_IDENTITY();

        INSERT INTO dbo.ServFacturasDetalle (IdFactura, IdServivio, Precio, Importe, Estado)
        SELECT @IdFactura, IdServicio, Precio, Precio, N'A'
          FROM @Detalles;

        IF @InicioTran = 0
            COMMIT TRANSACTION;

        SELECT @IdFactura AS IdFactura,
               @NumFactura AS NumFactura,
               @NCF AS NCF;
    END TRY
    BEGIN CATCH
        IF @InicioTran = 0 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), 'sp_ServFacturas_Lavado_Crear', ERROR_PROCEDURE(), ERROR_PROCEDURE(),
                ERROR_NUMBER(), ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');

        THROW;
    END CATCH
END;
GO

-- 5) Facturas pendientes al contado (para servRecibos) -------------------------
CREATE OR ALTER PROCEDURE dbo.sp_ServFacturas_PendContado_list
(
    @pCompania int
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT t.IdFactura,
           t.NumFactura,
           t.FecFactura,
           t.IdCliente,
           c.NombreComp,
           t.IdVehiculo,
           v.Placa,
           t.Chofer,
           t.Importe,
           ISNULL(t.Cobrado, 0) AS Cobrado,
           t.Importe - ISNULL(t.Cobrado, 0) AS Pendiente
      FROM dbo.ServFacturas t
      JOIN dbo.ServClientes c ON c.IdCliente = t.IdCliente
      JOIN dbo.ServVehiculos v ON v.IdVehiculo = t.IdVehiculo
     WHERE c.IdCompania = @pCompania
       AND t.Condicion = 1
       AND t.Estado = N'A'
       AND t.Importe > ISNULL(t.Cobrado, 0)
     ORDER BY t.FecFactura, t.NumFactura;
END;
GO

-- 6) Recibo de cobro ----------------------------------------------------------
IF TYPE_ID(N'dbo.ServReciboDetalleType') IS NULL
BEGIN
    CREATE TYPE dbo.ServReciboDetalleType AS TABLE
    (
        IdFactura int NOT NULL,
        Cobrado   numeric(18, 2) NOT NULL
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ServRecibos_Crear
(
    @IdCompania int,
    @FecRecibo  date,
    @IdCliente  int,
    @Comentario nvarchar(256),
    @Usuario    nvarchar(256),
    @Detalles   dbo.ServReciboDetalleType READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @InicioTran int = @@TRANCOUNT,
            @NumRecibo int,
            @IdRecibo int,
            @Importe numeric(18, 2);

    IF NOT EXISTS (SELECT 1 FROM @Detalles)
    BEGIN
        RAISERROR('Debe seleccionar al menos una factura.', 16, 1);
        RETURN -1;
    END;

    IF EXISTS (SELECT 1 FROM @Detalles WHERE Cobrado <= 0)
    BEGIN
        RAISERROR('El monto cobrado de cada factura debe ser mayor que cero.', 16, 1);
        RETURN -2;
    END;

    -- Cada factura debe ser del cliente, de la compania, estar activa y no cobrarse de mas.
    IF EXISTS (SELECT 1
                 FROM @Detalles d
                 LEFT JOIN dbo.ServFacturas f ON f.IdFactura = d.IdFactura
                 LEFT JOIN dbo.ServClientes c ON c.IdCliente = f.IdCliente
                WHERE f.IdFactura IS NULL
                   OR f.IdCliente <> @IdCliente
                   OR c.IdCompania <> @IdCompania
                   OR f.Estado <> N'A'
                   OR d.Cobrado > f.Importe - ISNULL(f.Cobrado, 0))
    BEGIN
        RAISERROR('Alguna factura no es valida o el cobro excede el pendiente.', 16, 1);
        RETURN -3;
    END;

    SELECT @Importe = SUM(Cobrado) FROM @Detalles;

    BEGIN TRY
        IF @InicioTran = 0
            BEGIN TRANSACTION;

        DECLARE @Sec TABLE (Numero int, Secuencia int);

        INSERT INTO @Sec (Numero, Secuencia)
        EXEC dbo.sp_FacturaSecuenciaMensual_next
             @IdCompania = @IdCompania,
             @Modulo = 'SERVRECIBO',
             @FechaFactura = @FecRecibo,
             @Usuario = @Usuario;

        SELECT @NumRecibo = Numero FROM @Sec;

        INSERT INTO dbo.ServRecibos (NumRecibo, FecRecibo, IdCliente, IdVehiculo, Importe, Comentario, Estado)
        VALUES (@NumRecibo, @FecRecibo, @IdCliente, NULL, @Importe, @Comentario, N'A');

        SET @IdRecibo = SCOPE_IDENTITY();

        INSERT INTO dbo.ServRecibosDetalle (IdRecibo, IdFactura, Cobrado, Estado)
        SELECT @IdRecibo, IdFactura, Cobrado, N'A'
          FROM @Detalles;

        UPDATE f
           SET Cobrado = ISNULL(x.Total, 0),
               UsuarioModifica = @Usuario,
               FechaModifica = GETDATE()
          FROM dbo.ServFacturas f
          JOIN (SELECT d.IdFactura, SUM(d.Cobrado) AS Total
                  FROM dbo.ServRecibosDetalle d
                  JOIN dbo.ServRecibos r ON r.IdRecibo = d.IdRecibo AND r.Estado = N'A'
                 WHERE d.Estado = N'A'
                 GROUP BY d.IdFactura) x ON x.IdFactura = f.IdFactura
         WHERE f.IdFactura IN (SELECT IdFactura FROM @Detalles);

        IF @InicioTran = 0
            COMMIT TRANSACTION;

        SELECT @IdRecibo AS IdRecibo, @NumRecibo AS NumRecibo;
    END TRY
    BEGIN CATCH
        IF @InicioTran = 0 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), 'sp_ServRecibos_Crear', ERROR_PROCEDURE(), ERROR_PROCEDURE(),
                ERROR_NUMBER(), ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');

        THROW;
    END CATCH
END;
GO

-- 7) Servicios: lista completa (con EsLavado) y mantenimiento ------------------
CREATE OR ALTER PROCEDURE dbo.sp_ServServicios_Lavado_list
AS
BEGIN
    SET NOCOUNT ON;

    SELECT t.IdServicio,
           t.Descripcion,
           t.EsLavado,
           t.Estado,
           e.DescEstado
      FROM dbo.ServServicios t
      JOIN dbo.viE_Estados e ON e.IdEstado = t.Estado
     ORDER BY t.Descripcion;
END;
GO

-- Devuelve el IdServicio (nuevo o existente).
CREATE OR ALTER PROCEDURE dbo.sp_ServServicios_Lavado_mant
(
    @IdServicio  int,
    @Descripcion nvarchar(160),
    @EsLavado    nchar(1),
    @Estado      nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @Descripcion = LTRIM(RTRIM(@Descripcion));

    IF @Descripcion = N''
    BEGIN
        RAISERROR('Debe indicar la descripcion del servicio.', 16, 1);
        RETURN -1;
    END;

    IF EXISTS (SELECT 1 FROM dbo.ServServicios WHERE Descripcion = @Descripcion AND IdServicio <> @IdServicio)
    BEGIN
        RAISERROR('Ya existe un servicio con esa descripcion.', 16, 1);
        RETURN -2;
    END;

    IF @IdServicio > 0 AND EXISTS (SELECT 1 FROM dbo.ServServicios WHERE IdServicio = @IdServicio)
    BEGIN
        UPDATE dbo.ServServicios
           SET Descripcion = @Descripcion, EsLavado = @EsLavado, Estado = @Estado
         WHERE IdServicio = @IdServicio;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.ServServicios (Descripcion, Estado, EsLavado)
        VALUES (@Descripcion, @Estado, @EsLavado);

        SET @IdServicio = SCOPE_IDENTITY();
    END;

    SELECT @IdServicio AS IdServicio;
END;
GO

-- 8) Vehiculos de un cliente ----------------------------------------------------
-- Placa unica dentro de la compania; el codigo (F8####) se genera si viene vacio.
CREATE OR ALTER PROCEDURE dbo.sp_ServVehiculos_Lavado_mant
(
    @IdCompania  int,
    @IdVehiculo  int,
    @IdCliente   int,
    @CodVehiculo nvarchar(20),
    @Placa       nvarchar(20),
    @Marca       nvarchar(60),
    @Modelo      nvarchar(60),
    @Ano         nvarchar(8),
    @Estado      nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @Placa = UPPER(LTRIM(RTRIM(ISNULL(@Placa, N''))));
    SET @CodVehiculo = UPPER(LTRIM(RTRIM(ISNULL(@CodVehiculo, N''))));

    IF @Placa = N''
    BEGIN
        RAISERROR('Debe indicar la placa del vehiculo.', 16, 1);
        RETURN -1;
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.ServClientes WHERE IdCliente = @IdCliente AND IdCompania = @IdCompania)
    BEGIN
        RAISERROR('El cliente no pertenece a la compania.', 16, 1);
        RETURN -2;
    END;

    IF EXISTS (SELECT 1
                 FROM dbo.ServVehiculos v
                 JOIN dbo.ServClientes c ON c.IdCliente = v.IdCliente
                WHERE c.IdCompania = @IdCompania
                  AND v.Placa = @Placa
                  AND v.IdVehiculo <> @IdVehiculo)
    BEGIN
        RAISERROR('Ya existe un vehiculo registrado con esa placa.', 16, 1);
        RETURN -3;
    END;

    IF @CodVehiculo = N''
    BEGIN
        SELECT @CodVehiculo = N'F8' + FORMAT(ISNULL(MAX(TRY_CONVERT(int, SUBSTRING(CodVehiculo, 3, 10))), 0) + 1, '0000')
          FROM dbo.ServVehiculos
         WHERE CodVehiculo LIKE N'F8%';
    END;

    IF @IdVehiculo > 0 AND EXISTS (SELECT 1 FROM dbo.ServVehiculos WHERE IdVehiculo = @IdVehiculo AND IdCliente = @IdCliente)
    BEGIN
        UPDATE dbo.ServVehiculos
           SET CodVehiculo = @CodVehiculo, Placa = @Placa, Marca = @Marca, Modelo = @Modelo, Ano = @Ano, Estado = @Estado
         WHERE IdVehiculo = @IdVehiculo;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.ServVehiculos (IdCliente, CodVehiculo, Placa, Marca, Modelo, Ano, Estado)
        VALUES (@IdCliente, @CodVehiculo, @Placa, @Marca, @Modelo, @Ano, @Estado);

        SET @IdVehiculo = SCOPE_IDENTITY();
    END;

    SELECT @IdVehiculo AS IdVehiculo, @CodVehiculo AS CodVehiculo;
END;
GO
