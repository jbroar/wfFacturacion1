/* =====================================================================
   PARTE 2 de mejoras_servicios.sql (ejecutar DESPUES de la parte 1:
   usa sp_Mensajes_registrar y el nuevo sp_ServComprobanteConsumir).
   Sin ejecutar contra la BD: probar primero en un ambiente de prueba.
   ===================================================================== */

-- 9) sp_ServFacturas_insert / _update: mismo error de precision (numeric = numeric(18,0))
CREATE OR ALTER PROCEDURE dbo.sp_ServFacturas_insert
(
      @IdFactura     int,
      @NumFactura    int,
      @FecFactura    date,
      @IdCliente     int,
      @IdVehiculo    int,
      @Chofer        nvarchar(80),
      @TipFactura    int,
      @FecPago       datetime,
      @Condicion     int,
      @Importe       numeric(18, 2),
      @Cobrado       numeric(18, 2),
      @Comentario    nvarchar(256),
      @Estado        nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Un solo INSERT ya es atomico: no hace falta transaccion propia
        INSERT INTO dbo.ServFacturas
               (NumFactura, FecFactura, IdCliente, IdVehiculo, Chofer, TipFactura, FecPago, Condicion, Importe, Cobrado, Comentario, Estado)
        VALUES (@NumFactura, @FecFactura, @IdCliente, @IdVehiculo, @Chofer, @TipFactura, @FecPago, @Condicion, @Importe, @Cobrado, @Comentario, @Estado);

        RETURN SCOPE_IDENTITY();
    END TRY
    BEGIN CATCH
        EXEC dbo.sp_Mensajes_registrar N'sp_ServFacturas_insert';
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ServFacturas_update
(
      @IdFactura     int,
      @NumFactura    int,
      @FecFactura    date,
      @IdCliente     int,
      @IdVehiculo    int,
      @Chofer        nvarchar(80),
      @TipFactura    int,
      @FecPago       datetime,
      @Condicion     int,
      @Importe       numeric(18, 2),
      @Cobrado       numeric(18, 2),
      @Comentario    nvarchar(256),
      @Estado        nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        UPDATE dbo.ServFacturas
           SET NumFactura = @NumFactura, FecFactura = @FecFactura, IdCliente = @IdCliente,
               IdVehiculo = @IdVehiculo, Chofer = @Chofer, TipFactura = @TipFactura, FecPago = @FecPago,
               Condicion = @Condicion, Importe = @Importe, Cobrado = @Cobrado,
               Comentario = @Comentario, Estado = @Estado
         WHERE IdFactura = @IdFactura;

        RETURN 0;
    END TRY
    BEGIN CATCH
        EXEC dbo.sp_Mensajes_registrar N'sp_ServFacturas_update';
        THROW;
    END CATCH
END;
GO

-- 10) Lavado_Crear: numero por RETURN (@SinResultado), valida tipo activo, @IdCompania a Consumir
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

    DECLARE @Ini int = @@TRANCOUNT,
            @NumFactura int, @IdFactura int,
            @IdComprobanteSecuencia int = NULL, @NCF nvarchar(20) = NULL, @FechaVencimiento datetime = NULL,
            @Importe numeric(18, 2), @TipoComprobanteCodigo nvarchar(3);

    SET @Chofer = LTRIM(RTRIM(ISNULL(@Chofer, N'')));

    IF @IdCliente <= 0 OR @IdVehiculo <= 0 OR @Chofer = N''
        THROW 50170, N'Datos básicos incompletos: cliente, vehículo y chofer son obligatorios.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.ServClientes WHERE IdCliente = @IdCliente AND IdCompania = @IdCompania)
        THROW 50171, N'El cliente no pertenece a la compañía.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.ServVehiculos WHERE IdVehiculo = @IdVehiculo AND IdCliente = @IdCliente)
        THROW 50172, N'El vehículo no pertenece al cliente.', 1;

    IF NOT EXISTS (SELECT 1 FROM @Detalles)
        THROW 50173, N'Debe seleccionar al menos un servicio.', 1;

    IF EXISTS (SELECT 1 FROM @Detalles WHERE IdServicio <= 0 OR Precio <= 0)
        THROW 50174, N'Todos los servicios deben tener precio mayor que cero.', 1;

    IF @SolicitaNcf = 1
    BEGIN
        IF ISNULL(@IdTipoComprobante, 0) <= 0
            THROW 50175, N'Debe seleccionar un tipo de comprobante.', 1;

        SELECT @TipoComprobanteCodigo = Codigo
          FROM dbo.ServComprobanteTipos
         WHERE IdTipoComprobante = @IdTipoComprobante AND Estado = 'A';

        IF @TipoComprobanteCodigo IS NULL
            THROW 50176, N'El tipo de comprobante no existe o está inactivo.', 1;

        IF @TipoComprobanteCodigo = N'B01'
           AND (   ISNULL(LTRIM(RTRIM(@FiscalDocumento)), '') = ''
                OR ISNULL(LTRIM(RTRIM(@FiscalDocumentoTipo)), '') = ''
                OR ISNULL(LTRIM(RTRIM(@FiscalNombre)), '') = '')
            THROW 50177, N'Debe indicar documento y nombre fiscal para comprobante B01.', 1;
    END;

    SELECT @Importe = SUM(Precio) FROM @Detalles;

    BEGIN TRY
        IF @Ini = 0 BEGIN TRANSACTION;

        EXEC @NumFactura = dbo.sp_FacturaSecuenciaMensual_next
             @IdCompania = @IdCompania, @Modulo = 'SERVICIO', @SinResultado = 1,
             @FechaFactura = @FecFactura, @Usuario = @Usuario;

        IF ISNULL(@NumFactura, 0) <= 0
            THROW 50178, N'No se pudo obtener el número de factura.', 1;

        IF @SolicitaNcf = 1
            EXEC dbo.sp_ServComprobanteConsumir
                 @IdTipoComprobante = @IdTipoComprobante, @Usuario = @Usuario,
                 @IdComprobanteSecuencia = @IdComprobanteSecuencia OUTPUT,
                 @NCF = @NCF OUTPUT, @FechaVencimiento = @FechaVencimiento OUTPUT,
                 @IdCompania = @IdCompania;

        INSERT INTO dbo.ServFacturas
               (NumFactura, FecFactura, IdCliente, IdVehiculo, Chofer, TipFactura, FecPago, Condicion,
                Importe, Cobrado, Comentario, Estado, UsuarioCrea, FechaCrea, UsuarioModifica, FechaModifica,
                IdTipoComprobante, IdComprobanteSecuencia, NCF,
                FiscalDocumento, FiscalDocumentoTipo, FiscalNombre)
        VALUES (@NumFactura, @FecFactura, @IdCliente, @IdVehiculo, @Chofer, 9, '29991231', @Condicion,
                @Importe, 0, @Comentario, N'A', @Usuario, GETDATE(), @Usuario, GETDATE(),
                CASE WHEN @SolicitaNcf = 1 THEN @IdTipoComprobante END,
                @IdComprobanteSecuencia, @NCF,
                CASE WHEN @TipoComprobanteCodigo = N'B01' THEN @FiscalDocumento END,
                CASE WHEN @TipoComprobanteCodigo = N'B01' THEN @FiscalDocumentoTipo END,
                CASE WHEN @TipoComprobanteCodigo = N'B01' THEN @FiscalNombre END);

        SET @IdFactura = SCOPE_IDENTITY();

        INSERT INTO dbo.ServFacturasDetalle (IdFactura, IdServivio, Precio, Importe, Estado)
        SELECT @IdFactura, IdServicio, Precio, Precio, N'A' FROM @Detalles;

        IF @Ini = 0 COMMIT TRANSACTION;

        SELECT @IdFactura AS IdFactura, @NumFactura AS NumFactura, @NCF AS NCF;
    END TRY
    BEGIN CATCH
        IF @Ini = 0 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_Mensajes_registrar N'sp_ServFacturas_Lavado_Crear';
        THROW;
    END CATCH
END;
GO

-- 11) Consolidacion mensual: version final (applock, sin cursor, @IdCompania a Consumir)
CREATE OR ALTER PROCEDURE dbo.sp_ServFacturasConsolidacion_Generar
(
    @IdCompania int,
    @IdCliente  int,
    @Anio       smallint,
    @Mes        tinyint,
    @Usuario    nvarchar(256),
    @Facturas   dbo.ServFacturaConsolidacionIdType READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Mes NOT BETWEEN 1 AND 12 OR @Anio NOT BETWEEN 2000 AND 2999
        THROW 50180, N'Año o mes inválido.', 1;

    DECLARE @Ini int = @@TRANCOUNT,
            @Desde date = DATEFROMPARTS(@Anio, @Mes, 1),
            @Hasta date = DATEADD(MONTH, 1, DATEFROMPARTS(@Anio, @Mes, 1)),
            @Solicitadas int, @Disponibles int, @Importe numeric(18, 2), @IdVehiculo int,
            @NumFactura int, @IdFactura int, @IdTipoComprobante int, @IdComprobanteSecuencia int,
            @NCF nvarchar(20), @FechaVencimiento datetime, @Comentario nvarchar(256), @Lock int,
            @Recurso nvarchar(255) = CONCAT(N'ServConsolidacion:', @IdCompania, N':', @IdCliente, N':', @Anio, N':', @Mes);

    SELECT @Solicitadas = COUNT(DISTINCT IdFactura) FROM @Facturas;
    IF ISNULL(@Solicitadas, 0) = 0
        THROW 50181, N'Debe seleccionar al menos un conduce para consolidar.', 1;

    CREATE TABLE #Pendientes
    (
        IdFactura int NOT NULL PRIMARY KEY, NumFactura int NOT NULL, FecFactura date NOT NULL,
        IdVehiculo int NOT NULL, Importe numeric(18, 2) NOT NULL
    );

    BEGIN TRY
        IF @Ini = 0 BEGIN TRANSACTION;

        EXEC @Lock = sp_getapplock @Resource = @Recurso, @LockMode = 'Exclusive',
                                   @LockOwner = 'Transaction', @LockTimeout = 15000;
        IF @Lock < 0
            THROW 50182, N'Hay otra consolidación en proceso para este cliente y mes. Intente de nuevo.', 1;

        INSERT INTO #Pendientes (IdFactura, NumFactura, FecFactura, IdVehiculo, Importe)
        SELECT t.IdFactura, t.NumFactura, t.FecFactura, t.IdVehiculo, ISNULL(t.Importe, 0)
          FROM (SELECT DISTINCT IdFactura FROM @Facturas) f
          JOIN dbo.ServFacturas t WITH (UPDLOCK, HOLDLOCK) ON t.IdFactura = f.IdFactura
          JOIN dbo.ServClientes c ON c.IdCliente = t.IdCliente
         WHERE c.IdCompania = @IdCompania AND t.IdCliente = @IdCliente
           AND t.FecFactura >= @Desde AND t.FecFactura < @Hasta
           AND t.Condicion = 2 AND ISNULL(t.NCF, '') = '' AND t.Estado = 'A'
           AND NOT EXISTS (SELECT 1 FROM dbo.ServFacturasConsolidacion fc
                            WHERE fc.IdFacturaOrigen = t.IdFactura AND fc.Estado = 'A');

        SELECT @Disponibles = COUNT(1), @Importe = ISNULL(SUM(Importe), 0), @IdVehiculo = MIN(IdVehiculo)
          FROM #Pendientes;

        IF @Disponibles <> @Solicitadas
            THROW 50183, N'Uno o más conduces ya no están disponibles para consolidar.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.ServFacturasDetalle d JOIN #Pendientes p ON p.IdFactura = d.IdFactura WHERE d.Estado = 'A')
            THROW 50184, N'Los conduces seleccionados no tienen servicios activos.', 1;

        SELECT TOP (1) @IdTipoComprobante = IdTipoComprobante
          FROM dbo.ServComprobanteTipos WHERE Codigo = N'B01' AND Estado = 'A'
         ORDER BY IdTipoComprobante;
        IF ISNULL(@IdTipoComprobante, 0) <= 0
            THROW 50185, N'No existe un tipo de comprobante B01 activo.', 1;

        EXEC @NumFactura = dbo.sp_FacturaSecuenciaMensual_next
            @IdCompania = @IdCompania, @Modulo = 'SERVICIO', @SinResultado = 1,
            @FechaFactura = @Hasta, @Usuario = @Usuario;
        IF ISNULL(@NumFactura, 0) <= 0
            THROW 50186, N'No se pudo obtener el número de factura.', 1;

        EXEC dbo.sp_ServComprobanteConsumir
            @IdTipoComprobante = @IdTipoComprobante, @Usuario = @Usuario,
            @IdComprobanteSecuencia = @IdComprobanteSecuencia OUTPUT,
            @NCF = @NCF OUTPUT, @FechaVencimiento = @FechaVencimiento OUTPUT,
            @IdCompania = @IdCompania;

        SET @Comentario = CONCAT(N'Consolidacion mensual ', RIGHT('00' + CONVERT(varchar(2), @Mes), 2), N'/', @Anio);

        EXEC @IdFactura = dbo.sp_ServFacturas_mant
            @IdFactura = 0, @NumFactura = @NumFactura, @FecFactura = @Hasta,
            @IdCliente = @IdCliente, @IdVehiculo = @IdVehiculo, @Chofer = N'CONSOLIDADO',
            @TipFactura = 9, @FecPago = '29991231', @Condicion = 2,
            @Importe = @Importe, @Cobrado = 0, @Comentario = @Comentario,
            @Estado = 'A', @Usuario = @Usuario,
            @IdTipoComprobante = @IdTipoComprobante,
            @IdComprobanteSecuencia = @IdComprobanteSecuencia, @NCF = @NCF;
        IF ISNULL(@IdFactura, 0) <= 0
            THROW 50187, N'No se pudo crear la factura consolidada.', 1;

        INSERT INTO dbo.ServFacturasDetalle (IdFactura, IdServivio, Precio, Importe, Estado)
        SELECT @IdFactura, d.IdServivio, ISNULL(d.Precio, d.Importe), ISNULL(d.Precio, d.Importe), N'A'
          FROM dbo.ServFacturasDetalle d
          JOIN #Pendientes p ON p.IdFactura = d.IdFactura
         WHERE d.Estado = 'A'
         ORDER BY p.FecFactura, p.NumFactura, d.IdFacturaD;

        INSERT INTO dbo.ServFacturasConsolidacion
            (IdCompania, IdCliente, Anio, Mes, IdFacturaOrigen, IdFacturaConsolidada, Estado, UsuarioCrea)
        SELECT @IdCompania, @IdCliente, @Anio, @Mes, IdFactura, @IdFactura, 'A', @Usuario FROM #Pendientes;

        IF @Ini = 0 COMMIT TRANSACTION;

        SELECT @IdFactura AS IdFactura, @NumFactura AS NumFactura, @NCF AS NCF,
               @IdComprobanteSecuencia AS IdComprobanteSecuencia, @Importe AS Total,
               @Disponibles AS CantidadConduces;

        RETURN @IdFactura;
    END TRY
    BEGIN CATCH
        IF @Ini = 0 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_Mensajes_registrar N'sp_ServFacturasConsolidacion_Generar';
        THROW;
    END CATCH
END;
GO

-- 12) Vehiculos: codigo F8#### correcto y sin carrera
CREATE OR ALTER PROCEDURE dbo.sp_ServVehiculos_Placa
(
    @IdCliente int,
    @Placa     nvarchar(10)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Codigo nvarchar(10);

    SELECT @Codigo = CodVehiculo FROM dbo.ServVehiculos WHERE IdCliente = @IdCliente AND Placa = @Placa;

    -- Antes siempre devolvia F80001 para placas nuevas; ahora el siguiente real
    IF @Codigo IS NULL
        SELECT @Codigo = N'F8' + FORMAT(ISNULL(MAX(TRY_CONVERT(int, SUBSTRING(CodVehiculo, 3, 10))), 0) + 1, '0000')
          FROM dbo.ServVehiculos
         WHERE CodVehiculo LIKE N'F8%';

    SELECT @Codigo AS codigo;
END;
GO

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
    SET XACT_ABORT ON;

    DECLARE @Ini int = @@TRANCOUNT, @Lock int;

    SET @Placa = UPPER(LTRIM(RTRIM(ISNULL(@Placa, N''))));
    SET @CodVehiculo = UPPER(LTRIM(RTRIM(ISNULL(@CodVehiculo, N''))));

    IF @Placa = N''
        THROW 50190, N'Debe indicar la placa del vehículo.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.ServClientes WHERE IdCliente = @IdCliente AND IdCompania = @IdCompania)
        THROW 50191, N'El cliente no pertenece a la compañía.', 1;

    BEGIN TRY
        IF @Ini = 0 BEGIN TRANSACTION;

        -- Serializa la validacion de placa y la generacion del codigo
        EXEC @Lock = sp_getapplock @Resource = N'ServVehiculos:Codigo', @LockMode = 'Exclusive',
                                   @LockOwner = 'Transaction', @LockTimeout = 15000;
        IF @Lock < 0
            THROW 50192, N'No se pudo reservar el código de vehículo. Intente de nuevo.', 1;

        IF EXISTS (SELECT 1
                     FROM dbo.ServVehiculos v
                     JOIN dbo.ServClientes c ON c.IdCliente = v.IdCliente
                    WHERE c.IdCompania = @IdCompania AND v.Placa = @Placa AND v.IdVehiculo <> @IdVehiculo)
            THROW 50193, N'Ya existe un vehículo registrado con esa placa.', 1;

        IF @CodVehiculo = N''
            SELECT @CodVehiculo = N'F8' + FORMAT(ISNULL(MAX(TRY_CONVERT(int, SUBSTRING(CodVehiculo, 3, 10))), 0) + 1, '0000')
              FROM dbo.ServVehiculos
             WHERE CodVehiculo LIKE N'F8%';

        IF @IdVehiculo > 0
        BEGIN
            -- Antes, un IdVehiculo de otro cliente caia al INSERT en silencio
            IF NOT EXISTS (SELECT 1 FROM dbo.ServVehiculos WHERE IdVehiculo = @IdVehiculo AND IdCliente = @IdCliente)
                THROW 50194, N'El vehículo no existe o pertenece a otro cliente.', 1;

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

        IF @Ini = 0 COMMIT TRANSACTION;

        SELECT @IdVehiculo AS IdVehiculo, @CodVehiculo AS CodVehiculo;
    END TRY
    BEGIN CATCH
        IF @Ini = 0 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_Mensajes_registrar N'sp_ServVehiculos_Lavado_mant';
        THROW;
    END CATCH
END;
GO
