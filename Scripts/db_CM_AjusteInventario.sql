-- cm_AjusteInventario: procedimientos que la pagina llamaba y no existian en ninguna base.
-- Un ajuste suma (ENTRADA) o resta (SALIDA) stock en CM_Productos y deja el movimiento en CM_MovimientosStock
-- con RefTipo = 'AJUSTE', igual que sp_Recepciones_confirmar lo hace con las recepciones. Se puede re-ejecutar.
USE AsodumihaPro;
GO

CREATE OR ALTER PROCEDURE dbo.sp_AjusteInventario_insertar
    @pPrograma   VARCHAR(50),
    @pUsuario    VARCHAR(50),
    @IdCompania  INT,
    @IdProducto  INT,
    @TipoAjuste  VARCHAR(20),   -- ENTRADA | SALIDA
    @Cantidad    DECIMAL(18, 2),
    @Comentario  VARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Resultado: 0 ok | -1 cantidad invalida | -2 producto no encontrado | -3 stock insuficiente
    IF @Cantidad IS NULL OR @Cantidad <= 0 OR @TipoAjuste NOT IN ('ENTRADA', 'SALIDA')
    BEGIN
        SELECT -1;
        RETURN;
    END

    BEGIN TRAN;

    DECLARE @Stock DECIMAL(18, 2);
    SELECT @Stock = StockActual
      FROM dbo.CM_Productos WITH (UPDLOCK, HOLDLOCK)
     WHERE IdProducto = @IdProducto AND IdCompania = @IdCompania;

    IF @Stock IS NULL
    BEGIN
        ROLLBACK;
        SELECT -2;
        RETURN;
    END

    IF @TipoAjuste = 'SALIDA' AND @Stock < @Cantidad
    BEGIN
        ROLLBACK;
        SELECT -3;
        RETURN;
    END

    UPDATE dbo.CM_Productos
       SET StockActual = StockActual + CASE WHEN @TipoAjuste = 'ENTRADA' THEN @Cantidad ELSE -@Cantidad END,
           Usuario     = @pUsuario,
           Programa    = @pPrograma,
           FechaUdt    = GETDATE()
     WHERE IdProducto = @IdProducto AND IdCompania = @IdCompania;

    INSERT INTO dbo.CM_MovimientosStock
        (IdCompania, IdProducto, Tipo, Cantidad, RefTipo, RefId, Comentario, FecMovimiento, Usuario)
    VALUES
        (@IdCompania, @IdProducto, @TipoAjuste, @Cantidad, 'AJUSTE', NULL, ISNULL(NULLIF(@Comentario, ''), 'Ajuste de inventario'), GETDATE(), @pUsuario);

    COMMIT;
    SELECT 0;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_AjusteInventario_list
    @IdCompania INT,
    @Filas      INT = 50
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (@Filas)
           m.IdMovimiento,
           CONVERT(VARCHAR(16), m.FecMovimiento, 120) AS FecMovimiento,
           p.Codigo,
           p.Descripcion AS Producto,
           m.Tipo,
           m.Cantidad,
           ISNULL(m.Comentario, '') AS Comentario,
           ISNULL(m.Usuario, '')    AS Usuario
      FROM dbo.CM_MovimientosStock m
      INNER JOIN dbo.CM_Productos p ON p.IdProducto = m.IdProducto AND p.IdCompania = m.IdCompania
     WHERE m.IdCompania = @IdCompania
       AND m.RefTipo = 'AJUSTE'
     ORDER BY m.IdMovimiento DESC;
END
GO
