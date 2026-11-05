/* =====================================================================
   Mejoras a procedures de Servicios (clientes, facturas, recibos, NCF)
   Sin ejecutar contra la BD: revisar y probar en un ambiente de prueba.
   Convenciones: CREATE OR ALTER, THROW (no se traga errores), transaccion
   solo si no hay una externa (@Ini), log centralizado en sp_Mensajes_registrar.
   ===================================================================== */

-- 0) Log centralizado de errores -----------------------------------------------
-- Se llama desde un bloque CATCH; ERROR_*() sigue disponible dentro del SP llamado.
CREATE OR ALTER PROCEDURE dbo.sp_Mensajes_registrar
(
    @Proceso nvarchar(128)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Con la transaccion condenada no se puede escribir; el log no debe tapar el error original
    IF XACT_STATE() = -1 RETURN;

    BEGIN TRY
        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), @Proceso, ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');
    END TRY
    BEGIN CATCH
    END CATCH;
END;
GO

-- 1) Cobrado de la factura = suma de recibos ACTIVOS ----------------------------
-- Antes cada SP de detalle sumaba TODOS los renglones (incluso anulados) y devolvia
-- NULL si no habia ninguno; anular un recibo tampoco recalculaba nada.
CREATE OR ALTER PROCEDURE dbo.sp_ServFacturas_RecalcularCobrado
(
    @IdFactura int = NULL,
    @IdRecibo  int = NULL   -- recalcula todas las facturas de ese recibo
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @IdFactura IS NULL AND @IdRecibo IS NULL
        THROW 50100, N'Debe indicar una factura o un recibo.', 1;

    UPDATE f
       SET Cobrado = ISNULL(x.Total, 0)
      FROM dbo.ServFacturas f
      OUTER APPLY (SELECT SUM(d.Cobrado) AS Total
                     FROM dbo.ServRecibosDetalle d
                     JOIN dbo.ServRecibos r ON r.IdRecibo = d.IdRecibo AND r.Estado = N'A'
                    WHERE d.IdFactura = f.IdFactura
                      AND d.Estado = N'A') x
     WHERE f.IdFactura = @IdFactura
        OR f.IdFactura IN (SELECT IdFactura FROM dbo.ServRecibosDetalle WHERE IdRecibo = @IdRecibo);
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ServRecibos_est
(
    @IdCliente int,
    @IdRecibo  int,
    @Estado    nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Ini int = @@TRANCOUNT;

    BEGIN TRY
        IF @Ini = 0 BEGIN TRANSACTION;

        UPDATE dbo.ServRecibos
           SET Estado = @Estado
         WHERE IdRecibo = @IdRecibo
           AND IdCliente = @IdCliente;          -- antes no filtraba por cliente

        IF @@ROWCOUNT = 0
            THROW 50101, N'El recibo no existe para el cliente indicado.', 1;

        EXEC dbo.sp_ServFacturas_RecalcularCobrado @IdRecibo = @IdRecibo;

        IF @Ini = 0 COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @Ini = 0 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_Mensajes_registrar N'sp_ServRecibos_est';
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ServRecibosDetalle_est
(
    @IdReciboD int,
    @Estado    nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Ini int = @@TRANCOUNT, @IdFactura int;

    BEGIN TRY
        IF @Ini = 0 BEGIN TRANSACTION;

        UPDATE dbo.ServRecibosDetalle
           SET Estado = @Estado,
               @IdFactura = IdFactura
         WHERE IdReciboD = @IdReciboD;

        IF @@ROWCOUNT = 0
            THROW 50102, N'El detalle del recibo no existe.', 1;

        EXEC dbo.sp_ServFacturas_RecalcularCobrado @IdFactura = @IdFactura;

        IF @Ini = 0 COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @Ini = 0 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_Mensajes_registrar N'sp_ServRecibosDetalle_est';
        THROW;
    END CATCH
END;
GO

-- _mant es el unico que trabaja; insert/update/insert2 quedan como envoltorios
CREATE OR ALTER PROCEDURE dbo.sp_ServRecibosDetalle_mant
(
    @IdReciboD int,
    @IdRecibo  int,
    @IdFactura int,
    @Cobrado   numeric(18, 2),
    @Estado    nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Ini int = @@TRANCOUNT, @FacturaAnterior int;

    BEGIN TRY
        IF @Ini = 0 BEGIN TRANSACTION;

        -- Bloquea la factura para que dos cobros simultaneos no la sobrepasen
        IF NOT EXISTS (SELECT 1 FROM dbo.ServFacturas WITH (UPDLOCK, HOLDLOCK) WHERE IdFactura = @IdFactura)
            THROW 50103, N'La factura no existe.', 1;

        SELECT @FacturaAnterior = IdFactura FROM dbo.ServRecibosDetalle WHERE IdReciboD = @IdReciboD;

        IF @FacturaAnterior IS NULL
        BEGIN
            INSERT INTO dbo.ServRecibosDetalle (IdRecibo, IdFactura, Cobrado, Estado)
            VALUES (@IdRecibo, @IdFactura, @Cobrado, @Estado);

            SET @IdReciboD = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            UPDATE dbo.ServRecibosDetalle
               SET IdRecibo = @IdRecibo, IdFactura = @IdFactura, Cobrado = @Cobrado, Estado = @Estado
             WHERE IdReciboD = @IdReciboD;

            -- Si el renglon cambio de factura, la anterior tambien se recalcula
            IF @FacturaAnterior <> @IdFactura
                EXEC dbo.sp_ServFacturas_RecalcularCobrado @IdFactura = @FacturaAnterior;
        END;

        EXEC dbo.sp_ServFacturas_RecalcularCobrado @IdFactura = @IdFactura;

        IF EXISTS (SELECT 1 FROM dbo.ServFacturas WHERE IdFactura = @IdFactura AND Cobrado > Importe)
            THROW 50104, N'El cobro excede el importe de la factura.', 1;

        IF @Ini = 0 COMMIT TRANSACTION;
        RETURN @IdReciboD;
    END TRY
    BEGIN CATCH
        IF @Ini = 0 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_Mensajes_registrar N'sp_ServRecibosDetalle_mant';
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ServRecibosDetalle_insert
(
    @IdReciboD int, @IdRecibo int, @IdFactura int, @Cobrado numeric(18, 2), @Estado nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Id int;
    EXEC @Id = dbo.sp_ServRecibosDetalle_mant 0, @IdRecibo, @IdFactura, @Cobrado, @Estado;
    RETURN @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ServRecibosDetalle_update
(
    @IdReciboD int, @IdRecibo int, @IdFactura int, @Cobrado numeric(18, 2), @Estado nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.ServRecibosDetalle WHERE IdReciboD = @IdReciboD)
        EXEC dbo.sp_ServRecibosDetalle_mant @IdReciboD, @IdRecibo, @IdFactura, @Cobrado, @Estado;
    RETURN 0;
END;
GO

-- insert2 busca la factura por Numero + Fecha: no es unico entre companias ni filtra anuladas.
-- Se agrega @IdCompania opcional para desambiguar (los callers actuales siguen funcionando).
CREATE OR ALTER PROCEDURE dbo.sp_ServRecibosDetalle_insert2
(
    @IdReciboD int, @IdRecibo int, @NumFactura int, @FecFactura date,
    @Cobrado numeric(18, 2), @Estado nchar(1), @IdCompania int = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @IdFactura int, @Id int, @Cant int;

    SELECT @IdFactura = f.IdFactura
      FROM dbo.ServFacturas f
      JOIN dbo.ServClientes c ON c.IdCliente = f.IdCliente
     WHERE f.NumFactura = @NumFactura
       AND f.FecFactura = @FecFactura
       AND f.Estado = N'A'
       AND (@IdCompania IS NULL OR c.IdCompania = @IdCompania);

    SET @Cant = @@ROWCOUNT;
    IF @Cant <> 1
        THROW 50105, N'La factura no existe o hay mas de una con ese numero y fecha.', 1;

    EXEC @Id = dbo.sp_ServRecibosDetalle_mant 0, @IdRecibo, @IdFactura, @Cobrado, @Estado;
    RETURN @Id;
END;
GO

-- Tipo de tabla que usa sp_ServRecibos_Crear (lo crea db_Lavado_Fase1.sql; aqui por si falta)
IF TYPE_ID(N'dbo.ServReciboDetalleType') IS NULL
    CREATE TYPE dbo.ServReciboDetalleType AS TABLE
    (
        IdFactura int NOT NULL,
        Cobrado   numeric(18, 2) NOT NULL
    );
GO

-- Recibos: validar DENTRO de la transaccion y con la factura bloqueada ----------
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

    DECLARE @Ini int = @@TRANCOUNT, @NumRecibo int, @IdRecibo int, @Importe numeric(18, 2);

    IF NOT EXISTS (SELECT 1 FROM @Detalles)
        THROW 50110, N'Debe seleccionar al menos una factura.', 1;

    IF EXISTS (SELECT 1 FROM @Detalles WHERE Cobrado <= 0)
        THROW 50111, N'El monto cobrado de cada factura debe ser mayor que cero.', 1;

    -- Una factura repetida en el TVP se consolida en un solo cobro
    CREATE TABLE #D (IdFactura int NOT NULL PRIMARY KEY, Cobrado numeric(18, 2) NOT NULL);
    INSERT INTO #D SELECT IdFactura, SUM(Cobrado) FROM @Detalles GROUP BY IdFactura;

    BEGIN TRY
        IF @Ini = 0 BEGIN TRANSACTION;

        IF EXISTS (SELECT 1
                     FROM #D d
                     LEFT JOIN dbo.ServFacturas f WITH (UPDLOCK, HOLDLOCK) ON f.IdFactura = d.IdFactura
                     LEFT JOIN dbo.ServClientes c ON c.IdCliente = f.IdCliente
                    WHERE f.IdFactura IS NULL
                       OR f.IdCliente <> @IdCliente
                       OR c.IdCompania <> @IdCompania
                       OR f.Estado <> N'A'
                       OR d.Cobrado > f.Importe - ISNULL(f.Cobrado, 0))
            THROW 50112, N'Alguna factura no es valida o el cobro excede el pendiente.', 1;

        SELECT @Importe = SUM(Cobrado) FROM #D;

        DECLARE @Sec TABLE (Numero int, Secuencia int);
        INSERT INTO @Sec (Numero, Secuencia)
        EXEC dbo.sp_FacturaSecuenciaMensual_next
             @IdCompania = @IdCompania, @Modulo = 'SERVRECIBO',
             @FechaFactura = @FecRecibo, @Usuario = @Usuario;

        SELECT @NumRecibo = Numero FROM @Sec;
        IF ISNULL(@NumRecibo, 0) <= 0
            THROW 50113, N'No se pudo obtener el numero de recibo.', 1;

        INSERT INTO dbo.ServRecibos (NumRecibo, FecRecibo, IdCliente, IdVehiculo, Importe, Comentario, Estado)
        VALUES (@NumRecibo, @FecRecibo, @IdCliente, NULL, @Importe, @Comentario, N'A');

        SET @IdRecibo = SCOPE_IDENTITY();

        INSERT INTO dbo.ServRecibosDetalle (IdRecibo, IdFactura, Cobrado, Estado)
        SELECT @IdRecibo, IdFactura, Cobrado, N'A' FROM #D;

        UPDATE f
           SET UsuarioModifica = @Usuario, FechaModifica = GETDATE()
          FROM dbo.ServFacturas f
         WHERE f.IdFactura IN (SELECT IdFactura FROM #D);

        EXEC dbo.sp_ServFacturas_RecalcularCobrado @IdRecibo = @IdRecibo;

        IF @Ini = 0 COMMIT TRANSACTION;

        SELECT @IdRecibo AS IdRecibo, @NumRecibo AS NumRecibo;
    END TRY
    BEGIN CATCH
        IF @Ini = 0 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_Mensajes_registrar N'sp_ServRecibos_Crear';
        THROW;
    END CATCH
END;
GO

-- 2) Facturas: @Importe/@Cobrado eran "numeric" = numeric(18,0) -> redondeaba a enteros
CREATE OR ALTER PROCEDURE dbo.sp_ServFacturas_mant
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
      @Estado        nchar(1),
      @Usuario       nvarchar(256),
      @IdTipoComprobante int = NULL,
      @IdComprobanteSecuencia int = NULL,
      @NCF nvarchar(20) = NULL
)
AS
BEGIN
  SET NOCOUNT ON;

  BEGIN TRY
      IF NOT EXISTS (SELECT 1 FROM dbo.ServFacturas WHERE IdFactura = @IdFactura)
      BEGIN
         INSERT INTO dbo.ServFacturas
                (NumFactura, FecFactura, IdCliente, IdVehiculo, Chofer, TipFactura, FecPago, Condicion, Importe, Cobrado, Comentario, Estado,
                 UsuarioCrea, FechaCrea, IdTipoComprobante, IdComprobanteSecuencia, NCF)
         VALUES (@NumFactura, @FecFactura, @IdCliente, @IdVehiculo, @Chofer, @TipFactura, @FecPago, @Condicion, @Importe, @Cobrado, @Comentario, @Estado,
                 @Usuario, GETDATE(), @IdTipoComprobante, @IdComprobanteSecuencia, @NCF);

         RETURN SCOPE_IDENTITY();
      END;

      UPDATE dbo.ServFacturas
         SET NumFactura = @NumFactura, FecFactura = @FecFactura, IdCliente = @IdCliente,
             IdVehiculo = @IdVehiculo, Chofer = @Chofer, TipFactura = @TipFactura, FecPago = @FecPago,
             Condicion = @Condicion, Importe = @Importe, Cobrado = @Cobrado, Comentario = @Comentario,
             Estado = @Estado, UsuarioModifica = @Usuario, FechaModifica = GETDATE(),
             IdTipoComprobante = COALESCE(@IdTipoComprobante, IdTipoComprobante),
             IdComprobanteSecuencia = COALESCE(@IdComprobanteSecuencia, IdComprobanteSecuencia),
             NCF = COALESCE(@NCF, NCF)
       WHERE IdFactura = @IdFactura;

      RETURN @IdFactura;
  END TRY
  BEGIN CATCH
      EXEC dbo.sp_Mensajes_registrar N'sp_ServFacturas_mant';
      THROW;
  END CATCH
END;
GO
/* PENDIENTE: sp_ServFacturas_insert y sp_ServFacturas_update tienen el mismo
   @Importe/@Cobrado numeric -> cambiar a numeric(18, 2); mejor aun, dejar solo _mant. */

-- No se puede borrar una factura fiscal, cobrada o consolidada
CREATE OR ALTER PROCEDURE dbo.sp_ServFacturas_delete
(
    @IdFactura int,
    @Estado    nchar(1) = NULL   -- no se usa; se conserva por compatibilidad
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Ini int = @@TRANCOUNT;

    BEGIN TRY
        IF @Ini = 0 BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM dbo.ServFacturas WHERE IdFactura = @IdFactura AND ISNULL(NCF, '') <> '')
            THROW 50120, N'No se puede eliminar una factura con NCF; anulela.', 1;

        IF EXISTS (SELECT 1 FROM dbo.ServRecibosDetalle WHERE IdFactura = @IdFactura)
            THROW 50121, N'La factura tiene recibos aplicados.', 1;

        IF EXISTS (SELECT 1 FROM dbo.ServFacturasConsolidacion
                    WHERE IdFacturaOrigen = @IdFactura OR IdFacturaConsolidada = @IdFactura)
            THROW 50122, N'La factura participa en una consolidacion.', 1;

        DELETE dbo.ServFacturasDetalle WHERE IdFactura = @IdFactura;
        DELETE dbo.ServFacturas WHERE IdFactura = @IdFactura;

        IF @Ini = 0 COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @Ini = 0 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_Mensajes_registrar N'sp_ServFacturas_delete';
        THROW;
    END CATCH
END;
GO

-- 3) Detalle de factura: ya no hace ROLLBACK de la transaccion del llamador ----
-- Antes: BEGIN TRAN anidado + ROLLBACK en CATCH + RETURN @@Error (siempre 0 porque el
-- INSERT al log lo reinicia) => Generar/POS seguian como si nada y fallaba el COMMIT.
CREATE OR ALTER PROCEDURE dbo.sp_ServFacturasDetalle_insert
(
      @IdFacturaD    int,
      @IdFactura     int,
      @IdServivio    int,
      @Precio        numeric(18, 2),
      @Importe       numeric(18, 2),
      @Estado        nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Id int;

    BEGIN TRY
        INSERT INTO dbo.ServFacturasDetalle (IdFactura, IdServivio, Precio, Importe, Estado)
        VALUES (@IdFactura, @IdServivio, @Precio, @Importe, @Estado);

        SET @Id = SCOPE_IDENTITY();
        RETURN @Id;
    END TRY
    BEGIN CATCH
        EXEC dbo.sp_Mensajes_registrar N'sp_ServFacturasDetalle_insert';
        THROW;
    END CATCH
END;
GO

-- 4) NCF: consumo atomico y por compania ----------------------------------------
-- Antes: SELECT+UPDATE con HOLDLOCK (solo protege dentro de una transaccion) y sin filtrar
-- por compania (podia tomar la secuencia de otra). Ahora un solo UPDATE atomico.
-- @IdCompania es opcional al final para no romper callers; conviene pasarlo siempre.
CREATE OR ALTER PROCEDURE dbo.sp_ServComprobanteConsumir
(
    @IdTipoComprobante int,
    @Usuario nvarchar(256),
    @IdComprobanteSecuencia int OUTPUT,
    @NCF nvarchar(20) OUTPUT,
    @FechaVencimiento datetime OUTPUT,
    @IdCompania int = NULL
)
AS
DECLARE @Codigo int;
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @r TABLE (IdComprobanteSecuencia int, Serie nvarchar(1), Siguiente int, FechaVencimiento datetime)
--            @Codigo int);

    SELECT @Codigo = Codigo FROM dbo.ServComprobanteTipos WHERE IdTipoComprobante = @IdTipoComprobante;

    ;WITH c AS
    (
        SELECT TOP (1) s.*
          FROM dbo.ServComprobanteSecuencias s
         WHERE s.IdTipoComprobante = @IdTipoComprobante
           AND (@IdCompania IS NULL OR s.IdCompania = @IdCompania)
           AND s.Estado = 'A'
           AND s.UltimoUsado < s.NumeroHasta
           AND (s.FechaVencimiento IS NULL OR s.FechaVencimiento >= CONVERT(date, GETDATE()))
         ORDER BY s.FechaVencimiento, s.NumeroDesde
    )
    UPDATE c
       SET UltimoUsado = UltimoUsado + 1,
           UsuarioModifica = @Usuario,
           FechaModifica = GETDATE()
    OUTPUT inserted.IdComprobanteSecuencia, inserted.Serie, inserted.UltimoUsado, inserted.FechaVencimiento
      INTO @r;

    SELECT @IdComprobanteSecuencia = IdComprobanteSecuencia, @FechaVencimiento = FechaVencimiento
      FROM @r;

    IF @IdComprobanteSecuencia IS NULL
        THROW 50130, N'No hay secuencia NCF activa o disponible para el tipo seleccionado.', 1;

    SELECT @NCF = CASE WHEN LEFT(@Codigo, 1) = Serie THEN @Codigo ELSE Serie + @Codigo END
                  + RIGHT(REPLICATE('0', 8) + CONVERT(varchar(8), Siguiente), 8)
      FROM @r;
END;
GO

-- 5) POS: detalle en un solo INSERT, validaciones de pertenencia, errores reales --
CREATE OR ALTER PROCEDURE dbo.sp_ServFacturas_POS_FinalizarVenta
(
    @IdCompania int,
    @FecFactura date,
    @IdCliente int,
    @IdVehiculo int,
    @Chofer nvarchar(80),
    @Condicion int,
    @Comentario nvarchar(256),
    @SolicitaNcf bit,
    @IdTipoComprobante int = NULL,
    @FiscalDocumento nvarchar(20) = NULL,
    @FiscalDocumentoTipo nvarchar(10) = NULL,
    @FiscalNombre nvarchar(200) = NULL,
    @FiscalActividad nvarchar(200) = NULL,
    @FiscalEstado nvarchar(30) = NULL,
    @FiscalRegimen nvarchar(30) = NULL,
    @Usuario nvarchar(256),
    @Detalles dbo.ServFacturaPosDetalleType READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Ini int = @@TRANCOUNT,
            @NumFactura int, @IdFactura int,
            @IdComprobanteSecuencia int = NULL, @NCF nvarchar(20) = NULL, @FechaVencimiento datetime = NULL,
            @Importe numeric(18, 2), @Cobrado numeric(18, 2),
            @TipoComprobanteCodigo nvarchar(3);

    SET @Chofer = LTRIM(RTRIM(ISNULL(@Chofer, N'')));

    IF @IdCliente <= 0 OR @IdVehiculo <= 0 OR @Chofer = N''
        THROW 50140, N'Datos básicos incompletos para finalizar la venta.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.ServClientes WHERE IdCliente = @IdCliente AND IdCompania = @IdCompania)
        THROW 50141, N'El cliente no pertenece a la compañía.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.ServVehiculos WHERE IdVehiculo = @IdVehiculo AND IdCliente = @IdCliente)
        THROW 50142, N'El vehículo no pertenece al cliente.', 1;

    IF NOT EXISTS (SELECT 1 FROM @Detalles)
        THROW 50143, N'Debe agregar al menos un servicio.', 1;

    IF EXISTS (SELECT 1 FROM @Detalles WHERE IdServicio <= 0 OR Precio <= 0)
        THROW 50144, N'Todos los servicios deben tener precio mayor que cero.', 1;

    IF @SolicitaNcf = 1
    BEGIN
        IF ISNULL(@IdTipoComprobante, 0) <= 0
            THROW 50145, N'Debe seleccionar un tipo de comprobante.', 1;

        SELECT @TipoComprobanteCodigo = Codigo
          FROM dbo.ServComprobanteTipos
         WHERE IdTipoComprobante = @IdTipoComprobante AND Estado = 'A';

        IF @TipoComprobanteCodigo IS NULL
            THROW 50146, N'El tipo de comprobante no existe o está inactivo.', 1;

        IF @TipoComprobanteCodigo = N'B01'
           AND (   ISNULL(LTRIM(RTRIM(@FiscalDocumento)), '') = ''
                OR ISNULL(LTRIM(RTRIM(@FiscalDocumentoTipo)), '') = ''
                OR ISNULL(LTRIM(RTRIM(@FiscalNombre)), '') = '')
            THROW 50147, N'Debe seleccionar o validar el cliente fiscal para comprobante B01.', 1;
    END;

    SELECT @Importe = SUM(Precio) FROM @Detalles;
    SET @Cobrado = CASE WHEN @Condicion = 1 THEN @Importe ELSE 0 END;

    BEGIN TRY
        IF @Ini = 0 BEGIN TRANSACTION;

        EXEC @NumFactura = dbo.sp_FacturaSecuenciaMensual_next
            @IdCompania = @IdCompania, @Modulo = 'SERVICIO', @SinResultado = 1,
            @FechaFactura = @FecFactura, @Usuario = @Usuario;

        IF ISNULL(@NumFactura, 0) <= 0
            THROW 50148, N'No se pudo obtener el número de factura.', 1;

        IF @SolicitaNcf = 1
            EXEC dbo.sp_ServComprobanteConsumir
                @IdTipoComprobante = @IdTipoComprobante, @Usuario = @Usuario,
                @IdComprobanteSecuencia = @IdComprobanteSecuencia OUTPUT,
                @NCF = @NCF OUTPUT, @FechaVencimiento = @FechaVencimiento OUTPUT,
                @IdCompania = @IdCompania;

        EXEC @IdFactura = dbo.sp_ServFacturas_mant
            @IdFactura = 0, @NumFactura = @NumFactura, @FecFactura = @FecFactura,
            @IdCliente = @IdCliente, @IdVehiculo = @IdVehiculo, @Chofer = @Chofer,
            @TipFactura = 9, @FecPago = '29991231', @Condicion = @Condicion,
            @Importe = @Importe, @Cobrado = @Cobrado, @Comentario = @Comentario,
            @Estado = 'A', @Usuario = @Usuario,
            @IdTipoComprobante = @IdTipoComprobante,
            @IdComprobanteSecuencia = @IdComprobanteSecuencia, @NCF = @NCF;

        IF ISNULL(@IdFactura, 0) <= 0
            THROW 50149, N'La factura no fue creada.', 1;

        IF @TipoComprobanteCodigo = N'B01'
            UPDATE dbo.ServFacturas
               SET FiscalDocumento = @FiscalDocumento, FiscalDocumentoTipo = @FiscalDocumentoTipo,
                   FiscalNombre = @FiscalNombre, FiscalActividad = @FiscalActividad,
                   FiscalEstado = @FiscalEstado, FiscalRegimen = @FiscalRegimen
             WHERE IdFactura = @IdFactura;

        -- Sin cursor ni un SP por renglon (igual que sp_ServFacturas_Lavado_Crear)
        INSERT INTO dbo.ServFacturasDetalle (IdFactura, IdServivio, Precio, Importe, Estado)
        SELECT @IdFactura, IdServicio, Precio, Precio, N'A' FROM @Detalles;

        IF @Ini = 0 COMMIT TRANSACTION;

        SELECT @IdFactura AS IdFactura, @NumFactura AS NumFactura, @NCF AS NCF,
               @IdComprobanteSecuencia AS IdComprobanteSecuencia;

        RETURN @IdFactura;
    END TRY
    BEGIN CATCH
        IF @Ini = 0 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_Mensajes_registrar N'sp_ServFacturas_POS_FinalizarVenta';
        THROW;
    END CATCH
END;
GO
/* Lavado_Crear: aplicar los mismos cambios (usar EXEC @NumFactura = ..._next @SinResultado = 1
   en vez de INSERT..EXEC, validar @NumFactura > 0, validar tipo B01 activo y pasar
   @IdCompania a Consumir). Generar: reemplazar el WHILE por el INSERT set-based de arriba. */

-- 6) Clientes -------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_ServClientes_mant
(
      @IdCliente     int,
      @IdCompania    int,
      @Documento     nvarchar(15),
      @NombreComp    nvarchar(80),
      @Direccion     nvarchar(128),
      @Contacto      nvarchar(80),
      @Telefono      nvarchar(15),
      @Celular       nvarchar(15),
      @Correo        nvarchar(50),
      @Estado        nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        -- Antes se buscaba solo por IdCliente: si era de otra compania el UPDATE no tocaba nada en silencio
        IF EXISTS (SELECT 1 FROM dbo.ServClientes WHERE IdCliente = @IdCliente AND IdCompania <> @IdCompania)
            THROW 50150, N'El cliente pertenece a otra compañía.', 1;

        IF EXISTS (SELECT 1 FROM dbo.ServClientes WHERE IdCliente = @IdCliente AND IdCompania = @IdCompania)
        BEGIN
            UPDATE dbo.ServClientes
               SET Documento = @Documento, NombreComp = @NombreComp, Direccion = @Direccion,
                   Contacto = @Contacto, Telefono = @Telefono, Celular = @Celular,
                   Correo = @Correo, Estado = @Estado
             WHERE IdCliente = @IdCliente AND IdCompania = @IdCompania;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.ServClientes
                   (IdCompania, Documento, NombreComp, Direccion, Contacto, Telefono, Celular, Correo, Estado)
            VALUES (@IdCompania, @Documento, @NombreComp, @Direccion, @Contacto, @Telefono, @Celular, @Correo, @Estado);

            SET @IdCliente = SCOPE_IDENTITY();   -- antes el UPDATE devolvia NULL/identidad vieja
        END;

        SELECT @IdCliente AS IdCliente;
        RETURN 0;
    END TRY
    BEGIN CATCH
        EXEC dbo.sp_Mensajes_registrar N'sp_ServClientes_mant';
        THROW;
    END CATCH
END;
GO

-- Upsert sin carrera (dos usuarios guardando el mismo precio a la vez daban PK duplicada)
CREATE OR ALTER PROCEDURE dbo.sp_ServClientesServicio_mant
(
    @IdCliente  int,
    @IdServicio int,
    @Precio     numeric(18, 2)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Ini int = @@TRANCOUNT;

    IF @Precio < 0
        THROW 50160, N'El precio no puede ser negativo.', 1;

    BEGIN TRY
        IF @Ini = 0 BEGIN TRANSACTION;

        UPDATE dbo.ServClientesServicio WITH (UPDLOCK, HOLDLOCK)
           SET Precio = @Precio
         WHERE IdCliente = @IdCliente AND IdServicio = @IdServicio;

        IF @@ROWCOUNT = 0
            INSERT INTO dbo.ServClientesServicio (IdCliente, IdServicio, Precio)
            VALUES (@IdCliente, @IdServicio, @Precio);

        IF @Ini = 0 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @Ini = 0 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_Mensajes_registrar N'sp_ServClientesServicio_mant';
        THROW;
    END CATCH
END;
GO

-- 7) Pendientes de cobro ----------------------------------------------------------
-- Cambios: solo facturas activas, Cobrado NULL tratado como 0, y se excluyen los
-- conduces ya consolidados (su deuda vive en la factura consolidada; si no, se cuenta doble).
-- Se quitan joins sin uso (Codigos, viE_Estados, ServVehiculos) que podian filtrar o duplicar filas.
CREATE OR ALTER PROCEDURE dbo.sp_ServClientes_FactPend_list
(
    @pCompania int
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT t.IdCliente, c.NombreComp, c.Contacto, c.Telefono, c.Celular,
           COUNT(1) AS facturas,
           SUM(t.Importe - ISNULL(t.Cobrado, 0)) AS Pendiente
      FROM dbo.ServFacturas t
      JOIN dbo.ServClientes c ON c.IdCliente = t.IdCliente
     WHERE c.IdCompania = @pCompania
       AND t.Estado = N'A'
       AND t.Importe > ISNULL(t.Cobrado, 0)
       AND NOT EXISTS (SELECT 1 FROM dbo.ServFacturasConsolidacion fc
                        WHERE fc.IdFacturaOrigen = t.IdFactura AND fc.Estado = 'A')
     GROUP BY t.IdCliente, c.NombreComp, c.Contacto, c.Telefono, c.Celular
     ORDER BY c.NombreComp;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ServClientes_FactPendFecha_list
(
    @pCompania int
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT t.IdCliente, c.NombreComp, t.FecFactura,
           COUNT(1) AS facturas,
           SUM(t.Importe - ISNULL(t.Cobrado, 0)) AS Pendiente
      FROM dbo.ServFacturas t
      JOIN dbo.ServClientes c ON c.IdCliente = t.IdCliente
     WHERE c.IdCompania = @pCompania
       AND t.Estado = N'A'
       AND t.Importe > ISNULL(t.Cobrado, 0)
       AND NOT EXISTS (SELECT 1 FROM dbo.ServFacturasConsolidacion fc
                        WHERE fc.IdFacturaOrigen = t.IdFactura AND fc.Estado = 'A')
     GROUP BY t.IdCliente, c.NombreComp, t.FecFactura
     ORDER BY c.NombreComp, t.FecFactura;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ServClientes_FactPendVehiculo_list
(
    @pCompania int
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT t.IdCliente, c.NombreComp, v.Placa, t.Chofer,
           COUNT(1) AS facturas,
           SUM(t.Importe - ISNULL(t.Cobrado, 0)) AS Pendiente
      FROM dbo.ServFacturas t
      JOIN dbo.ServVehiculos v ON v.IdVehiculo = t.IdVehiculo
      JOIN dbo.ServClientes c ON c.IdCliente = t.IdCliente
     WHERE c.IdCompania = @pCompania
       AND t.Estado = N'A'
       AND t.Importe > ISNULL(t.Cobrado, 0)
       AND NOT EXISTS (SELECT 1 FROM dbo.ServFacturasConsolidacion fc
                        WHERE fc.IdFacturaOrigen = t.IdFactura AND fc.Estado = 'A')
     GROUP BY t.IdCliente, c.NombreComp, v.Placa, t.Chofer
     ORDER BY c.NombreComp, v.Placa, t.Chofer;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ServFacturas_ClientesPend_list
(
    @pIdCliente int
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT t.IdFactura, t.NumFactura, t.FecFactura, v.CodVehiculo, v.Placa, v.Marca, t.Chofer,
           t.Importe, ISNULL(t.Cobrado, 0) AS Cobrado,
           t.Importe - ISNULL(t.Cobrado, 0) AS Pendiente
      FROM dbo.ServFacturas t
      JOIN dbo.ServVehiculos v ON v.IdVehiculo = t.IdVehiculo
     WHERE t.IdCliente = @pIdCliente
       AND t.Estado = N'A'
       AND t.Importe > ISNULL(t.Cobrado, 0)
       AND NOT EXISTS (SELECT 1 FROM dbo.ServFacturasConsolidacion fc
                        WHERE fc.IdFacturaOrigen = t.IdFactura AND fc.Estado = 'A')
     ORDER BY t.FecFactura, t.NumFactura;
END;
GO

/* 8) Indices recomendados (verificar que no existan):
   CREATE UNIQUE INDEX UX_ServFacturasConsolidacion_Origen ON dbo.ServFacturasConsolidacion (IdFacturaOrigen) WHERE Estado = 'A';
   CREATE INDEX IX_ServFacturas_Cliente_Fecha ON dbo.ServFacturas (IdCliente, FecFactura) INCLUDE (Importe, Cobrado, Estado, Condicion, NCF);
   CREATE INDEX IX_ServRecibosDetalle_Factura ON dbo.ServRecibosDetalle (IdFactura) INCLUDE (Cobrado, Estado, IdRecibo);
   CREATE UNIQUE INDEX UX_ServVehiculos_Cliente_Placa ON dbo.ServVehiculos (IdCliente, Placa);
*/
