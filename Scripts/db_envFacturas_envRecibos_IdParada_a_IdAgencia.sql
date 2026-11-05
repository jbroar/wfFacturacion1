/*
============================================================================
 Renombrar terminologia: "Parada" -> "Agencia" en el modulo de Envios.

 Alcance (confirmado con el usuario, quien inicialmente escribio
 "envEnvios" por error -- esa tabla ya usaba "IdAgencia" desde antes y no
 tiene relacion con este modulo, ningun stored procedure la referencia):

   - dbo.envFacturas.IdParada         -> IdAgencia          (agencia ORIGEN)
   - dbo.envFacturas.IdParadaDestino  -> IdAgenciaDestino    (agencia DESTINO)
   - dbo.envRecibos.IdParada          -> IdAgencia           (unico campo;
     envRecibos no tiene "destino" -- representa donde se entrego el envio)

 IMPORTANTE -- descubierto a mitad de este cambio: ya existia trabajo en
 paralelo (hecho por el usuario directo en Visual Studio, fuera de esta
 conversacion) que introdujo una tabla NUEVA dbo.Agencias (IdAgencia,
 IdCompania, Nombre, Direccion, Telefono, Estado -- ya poblada con NIGUA/
 PARQUE ENRIQUILLO) y un control UserControl/FC/uc_Agencias.ascx que la
 consulta, ya cableado en en_EnviosFac.aspx/.aspx.vb/.designer.vb (aunque
 solo a medias: el markup/designer ya usaban "uc_Agencias"/"tbIdAgencia"
 pero el code-behind todavia llamaba a controles/propiedades viejos que ya
 no existian -- no compilaba). Por eso el join de estos procedures es
 contra dbo.Agencias, NO contra dbo.Paradas (la tabla maestra vieja).

 Fuera de alcance (NO se tocan): dbo.Paradas (tabla maestra vieja, sigue
 usada por otras paginas), uc_Paradas.ascx / spUC_Paradas, y el modulo
 "ct_" (Controles: ct_Paradas, ct_enviosFac, sp_ct_*) que es un dominio de
 negocio totalmente distinto y no usado por en_EnviosFac.aspx / en_EnviosRec.aspx.

 Objetos actualizados:
   1) sp_rename de las 3 columnas.
   2) sp_env_Facturas_List, sp_env_Facturas_Pendientes, sp_env_Facturas_Mant
      -- join contra dbo.Agencias (no dbo.Paradas).
   3) sp_env_Recibos_Mant
   4) sp_env_Recibos_List (no usada por el codigo actual, pero se actualiza
      para no dejar un procedure roto; ya tenia referencias rotas a
      f.IdFicha/f.IdChofer de una limpieza anterior de envFacturas -- eso
      queda fuera de alcance de este cambio, se quitaron esas columnas del
      SELECT porque ni siquiera compilaba).
   5) en_EnviosFac.aspx.vb / en_EnviosRec.aspx.vb -- se completaron las
      referencias que quedaron rotas por la migracion parcial a Agencias.
============================================================================
*/

USE [dbAsodumiha3]
GO

IF COL_LENGTH('dbo.envFacturas', 'IdParada') IS NOT NULL AND COL_LENGTH('dbo.envFacturas', 'IdAgencia') IS NULL
    EXEC sp_rename 'dbo.envFacturas.IdParada', 'IdAgencia', 'COLUMN';
GO
IF COL_LENGTH('dbo.envFacturas', 'IdParadaDestino') IS NOT NULL AND COL_LENGTH('dbo.envFacturas', 'IdAgenciaDestino') IS NULL
    EXEC sp_rename 'dbo.envFacturas.IdParadaDestino', 'IdAgenciaDestino', 'COLUMN';
GO
IF COL_LENGTH('dbo.envRecibos', 'IdParada') IS NOT NULL AND COL_LENGTH('dbo.envRecibos', 'IdAgencia') IS NULL
    EXEC sp_rename 'dbo.envRecibos.IdParada', 'IdAgencia', 'COLUMN';
GO

-- ============================================================================
-- sp_env_Facturas_List
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_env_Facturas_List]
(
    @IdCompania  int,
    @IdFactura   int
)
AS
BEGIN

    SELECT t.IdFactura,
           t.NumFactura,
           t.FecFactura,
           t.IdCompania,
           t.TipFactura,
           t.Importe,
           t.IdAgencia,
           po.Nombre AS DescParada,
           t.IdAgenciaDestino,
           pd.Nombre AS DescParadaDestino,
           t.QuienEnvia,
           t.Cedula,
           t.TelEnvia,
           t.QuienRecibe,
           t.TelRecibe,
           t.CedulaRecibe,
           t.Comentario,
           t.Estado,
           e.DescEstado,
           CASE WHEN EXISTS (SELECT 1 FROM dbo.envRecibos r
                               WHERE r.IdEnvioFac = t.IdFactura
                                 AND r.Estado = 'A')
                THEN 'S' ELSE 'N' END AS Entregado
      FROM [dbo].[envFacturas] t
           LEFT JOIN dbo.Agencias po ON po.IdAgencia = t.IdAgencia
           LEFT JOIN dbo.Agencias pd ON pd.IdAgencia = t.IdAgenciaDestino
           LEFT JOIN viE_Estados e ON t.Estado = e.IdEstado
     WHERE t.IdCompania = @IdCompania
       AND (@IdFactura = 0 OR t.IdFactura = @IdFactura)
     ORDER BY t.IdFactura DESC;

END;
GO

-- ============================================================================
-- sp_env_Facturas_Pendientes
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_env_Facturas_Pendientes]
(
    @IdCompania  int
)
AS
BEGIN

    SELECT t.IdFactura,
           t.NumFactura,
           t.FecFactura,
           t.IdCompania,
           t.TipFactura,
           t.Importe,
           t.IdAgencia,
           po.Nombre AS DescParada,
           t.IdAgenciaDestino,
           pd.Nombre AS DescParadaDestino,
           t.QuienEnvia,
           t.Cedula,
           t.TelEnvia,
           t.QuienRecibe,
           t.TelRecibe,
           t.CedulaRecibe,
           t.Comentario,
           t.Estado,
           e.DescEstado,
           'N' AS Entregado
      FROM [dbo].[envFacturas] t
           LEFT JOIN dbo.Agencias po ON po.IdAgencia = t.IdAgencia
           LEFT JOIN dbo.Agencias pd ON pd.IdAgencia = t.IdAgenciaDestino
           LEFT JOIN viE_Estados e ON t.Estado = e.IdEstado
     WHERE t.IdCompania = @IdCompania
       AND t.Estado = 'A'
       AND NOT EXISTS (SELECT 1 FROM dbo.envRecibos r
                         WHERE r.IdEnvioFac = t.IdFactura
                           AND r.Estado = 'A')
     ORDER BY t.IdFactura DESC;

END;
GO

-- ============================================================================
-- sp_env_Facturas_Mant
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_env_Facturas_Mant]
(
    @IdFactura        int,
    @NumFactura       int,
    @FecFactura       datetime,
    @IdCompania       int,
    @TipFactura       int,
    @Importe          decimal(18, 2),
    @IdAgencia        int,
    @IdAgenciaDestino int,
    @QuienEnvia       nvarchar(128),
    @Cedula           nvarchar(25),
    @TelEnvia         nvarchar(20),
    @QuienRecibe      nvarchar(128),
    @TelRecibe        nvarchar(20),
    @CedulaRecibe     nvarchar(25),
    @Comentario       nvarchar(256),
    @Estado           nchar(1)
)
AS
BEGIN

    IF @IdFactura = 0
    BEGIN
        INSERT INTO [dbo].[envFacturas]
              (NumFactura, FecFactura, IdCompania, TipFactura, Importe, IdAgencia, IdAgenciaDestino,
               QuienEnvia, Cedula, QuienRecibe, Comentario, Estado, TelEnvia, TelRecibe, CedulaRecibe)
        VALUES (@NumFactura, @FecFactura, @IdCompania, @TipFactura, @Importe, @IdAgencia, @IdAgenciaDestino,
               @QuienEnvia, @Cedula, @QuienRecibe, @Comentario, @Estado, @TelEnvia, @TelRecibe, @CedulaRecibe);

        SET @IdFactura = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE [dbo].[envFacturas]
           SET NumFactura       = @NumFactura,
               FecFactura       = @FecFactura,
               TipFactura       = @TipFactura,
               Importe          = @Importe,
               IdAgencia        = @IdAgencia,
               IdAgenciaDestino = @IdAgenciaDestino,
               QuienEnvia       = @QuienEnvia,
               Cedula           = @Cedula,
               TelEnvia         = @TelEnvia,
               QuienRecibe      = @QuienRecibe,
               TelRecibe        = @TelRecibe,
               CedulaRecibe     = @CedulaRecibe,
               Comentario       = @Comentario,
               Estado           = @Estado
         WHERE IdCompania = @IdCompania
           AND IdFactura = @IdFactura;
    END

    SELECT @IdFactura;

END;
GO

-- ============================================================================
-- sp_env_Recibos_Mant
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_env_Recibos_Mant]
(
    @IdRecibo     int,
    @NumRecibo    int,
    @FecRecibo    date,
    @IdEnvioFac   int,
    @IdAgencia    int,
    @Hora         nvarchar(5),
    @Recibe       nvarchar(128),
    @Cedula       nvarchar(25),
    @TelRecibe    nvarchar(20),
    @Despacha     nvarchar(128),
    @Cobrado      decimal(18,2),
    @Comentario   nvarchar(128),
    @Estado       nchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.envFacturas WHERE IdFactura = @IdEnvioFac)
        BEGIN
            RAISERROR('El envio indicado no existe.', 16, 1);
        END

        IF @IdRecibo = 0 AND EXISTS (SELECT 1 FROM dbo.envRecibos WHERE IdEnvioFac = @IdEnvioFac AND Estado = 'A')
        BEGIN
            RAISERROR('Este envio ya fue entregado previamente.', 16, 1);
        END

        IF (SELECT COUNT(1) FROM dbo.envRecibos WHERE IdRecibo = @IdRecibo) = 0
        BEGIN
            -- envRecibos.IdFactura es NOT NULL y redundante con IdEnvioFac (bug
            -- pre-existente, no relacionado al rename: el INSERT nunca la
            -- llenaba y el "Recibir" fallaba con "Cannot insert the value NULL
            -- into column 'IdFactura'"; se descubrio al verificar este cambio).
            INSERT INTO dbo.envRecibos
                (NumRecibo, FecRecibo, IdEnvioFac, IdFactura, IdAgencia, Hora, Recibe, Cedula, TelRecibe, Despacha, Cobrado, Comentario, Estado)
            VALUES
                (@NumRecibo, @FecRecibo, @IdEnvioFac, @IdEnvioFac, @IdAgencia, @Hora, @Recibe, @Cedula, @TelRecibe, @Despacha, @Cobrado, @Comentario, @Estado);

            SELECT CAST(SCOPE_IDENTITY() AS int) AS IdRecibo;
        END
        ELSE
        BEGIN
            UPDATE dbo.envRecibos
               SET NumRecibo = @NumRecibo
                 , FecRecibo = @FecRecibo
                 , IdEnvioFac = @IdEnvioFac
                 , IdFactura = @IdEnvioFac
                 , IdAgencia = @IdAgencia
                 , Hora = @Hora
                 , Recibe = @Recibe
                 , Cedula = @Cedula
                 , TelRecibe = @TelRecibe
                 , Despacha = @Despacha
                 , Cobrado = @Cobrado
                 , Comentario = @Comentario
                 , Estado = @Estado
             WHERE IdRecibo = @IdRecibo;

            SELECT @IdRecibo AS IdRecibo;
        END
    END TRY
    BEGIN CATCH
        INSERT INTO dbo.Mensajes
        VALUES (USER, GETDATE(), 'sp_env_Recibos_Mant', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(),
                ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A');
        THROW;
    END CATCH
END
GO

-- ============================================================================
-- sp_env_Recibos_List (no usada por el codigo actual; se actualiza solo para
-- no dejarla rota por el rename de columna. Ya tenia referencias rotas a
-- f.IdFicha / c.Apodo (via f.IdChofer) de una limpieza anterior de
-- envFacturas -- esas columnas ya no existen -- se quitan aqui porque de lo
-- contrario ni siquiera compila (deferred name resolution no aplica a
-- columnas invalidas en una tabla que si existe); el resto del alcance de
-- ese problema pre-existente queda fuera de este cambio.
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_env_Recibos_List]
(
    @IdRecibo   int = 0,
    @IdEnvioFac int = 0
)
AS
BEGIN
    SELECT t.IdRecibo,
           t.NumRecibo,
           t.FecRecibo,
           t.IdEnvioFac,
           f.NumFactura,
           t.IdAgencia,
           p.Nombre AS DescParada,
           t.Hora,
           t.Recibe,
           t.Cedula,
           t.TelRecibe,
           t.Despacha,
           t.Cobrado,
           t.Comentario,
           t.Estado,
           e.DescEstado
      FROM dbo.envRecibos t
      INNER JOIN dbo.envFacturas f ON t.IdEnvioFac = f.IdFactura
      LEFT JOIN dbo.Agencias p ON t.IdAgencia = p.IdAgencia
      LEFT JOIN dbo.viE_Estados e ON t.Estado = e.IdEstado
     WHERE (t.IdRecibo = @IdRecibo OR @IdRecibo = 0)
       AND (t.IdEnvioFac = @IdEnvioFac OR @IdEnvioFac = 0)
     ORDER BY t.IdRecibo DESC;
END
GO
