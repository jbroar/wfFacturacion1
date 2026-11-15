/*
  Datos ficticios de ENVIOS (encomiendas) para demostracion, entre las dos oficinas:
    Agencia 1 = MUNICIPIO DE NIGUA    Agencia 2 = PARQUE ENRIQUILLO (Santo Domingo)

  Carga 16 encomiendas (envFacturas): 8 que salen de cada oficina, con estados variados:
    1 Espera (sin despachar), 2 Transito, 3 Recibido en destino, 4 Entregado (con recibo).
  Carga 4 viajes (envEnvios + envEnviosDetalle) con ficha y chofer, y 5 recibos de entrega (envRecibos).
  Los numeros usan las mismas secuencias que la aplicacion (ENVIOFAC, ENVIO, ENVIOREC).

  Uso: sqlcmd -S DESKTOP-UVDLFBO -d AsodumihaPro -I -i db_EN_DatosDemo.sql
  Se detiene si ya existen encomiendas (no duplica).
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

BEGIN TRAN;

DECLARE @Cia INT = 1;

IF EXISTS (SELECT 1 FROM envFacturas) OR EXISTS (SELECT 1 FROM envEnvios)
BEGIN
    RAISERROR('Ya existen encomiendas o envios: no se cargan los datos demo.', 16, 1);
    ROLLBACK; RETURN;
END

-- Encomiendas: K = clave local, Org/Dst = agencia origen/destino, Est = EstadoEnvio, Env = viaje (1..4) o NULL
CREATE TABLE #F (K INT, Fec DATE, Org INT, Dst INT, Importe DECIMAL(18,2), Pagado BIT, Est INT, Env INT,
                 Envia NVARCHAR(128), CedEnvia NVARCHAR(25), TelEnvia NVARCHAR(20),
                 Recibe NVARCHAR(128), CedRecibe NVARCHAR(25), TelRecibe NVARCHAR(20),
                 Coment NVARCHAR(256), Usr INT, IdFactura INT NULL, NumFactura INT NULL);

INSERT INTO #F (K,Fec,Org,Dst,Importe,Pagado,Est,Env,Envia,CedEnvia,TelEnvia,Recibe,CedRecibe,TelRecibe,Coment,Usr) VALUES
 -- Salen de Nigua (1) hacia Parque Enriquillo (2)
 ( 1,'2026-10-26',1,2, 350,1,4,1,'Maria Altagracia Perez','002-0123456-7','809-555-2101','Juan Carlos Mejia','001-1234567-8','809-555-3101','Caja con repuestos de frenos',1),
 ( 2,'2026-10-26',1,2, 200,0,4,1,'Pedro Antonio Rosario','002-0234567-8','809-555-2102','Luisa Fernandez','001-2345678-9','809-555-3102','Sobre con documentos legales',1),
 ( 3,'2026-10-26',1,2, 500,1,3,1,'Ramon Emilio Soto','002-0345678-9','809-555-2103','Ferreteria La Esperanza','001-3456789-0','809-555-3103','Bulto de herramientas',1),
 ( 4,'2026-10-26',1,2, 150,1,3,1,'Carmen Rosa Diaz','002-0456789-0','809-555-2104','Altagracia Nunez','001-4567890-1','809-555-3104','Paquete de ropa',1),
 ( 5,'2026-11-12',1,2, 400,0,2,3,'Farmacia San Jose','002-0567890-1','809-555-2105','Clinica Dr. Almonte','001-5678901-2','809-555-3105','Caja de medicamentos (frio no requerido)',1),
 ( 6,'2026-11-12',1,2, 275,1,2,3,'Jose Miguel Tavarez','002-0678901-2','809-555-2106','Rosa Maria Castillo','001-6789012-3','809-555-3106','Maleta pequena',1),
 ( 7,'2026-11-14',1,2, 180,1,1,NULL,'Ana Beatriz Guerrero','002-0789012-3','809-555-2107','Felix Manuel Ortiz','001-7890123-4','809-555-3107','Sobre con contratos',1),
 ( 8,'2026-11-14',1,2, 620,0,1,NULL,'Colmado El Progreso','002-0890123-4','809-555-2108','Supermercado Los Hidalgos','001-8901234-5','809-555-3108','Cajas de productos de colmado',1),
 -- Salen de Parque Enriquillo (2) hacia Nigua (1)
 ( 9,'2026-10-27',2,1, 300,1,4,2,'Distribuidora Rodaje Express','001-9012345-6','809-555-3201','Taller Mecanico Hermanos Cruz','002-1012345-6','809-555-2201','Filtros y correas para flotilla',3),
 (10,'2026-10-27',2,1, 450,0,4,2,'Ines Maria Vargas','001-0123456-7','809-555-3202','Familia Vargas Pena','002-1123456-7','809-555-2202','Caja con electrodomesticos',3),
 (11,'2026-10-27',2,1, 220,1,4,2,'Roberto Carlos Medina','001-1234560-8','809-555-3203','Yolanda Beltre','002-1234567-8','809-555-2203','Paquete de libros escolares',3),
 (12,'2026-10-27',2,1, 780,1,3,2,'Importadora Frenos y Mas','001-2345601-9','809-555-3204','Autopartes Nigua','002-1345678-9','809-555-2204','Discos y pastillas de freno',3),
 (13,'2026-11-13',2,1, 250,0,2,4,'Laboratorio Clinico Central','001-3456012-0','809-555-3205','Centro Medico Nigua','002-1456789-0','809-555-2205','Muestras y reactivos',3),
 (14,'2026-11-13',2,1, 190,1,2,4,'Sandra Milagros Polanco','001-4560123-1','809-555-3206','Martha Jimenez','002-1567890-1','809-555-2206','Paquete de documentos escolares',3),
 (15,'2026-11-14',2,1, 130,0,1,NULL,'Kelvin Jose Almanzar','001-5601234-2','809-555-3207','Daniela Ruiz','002-1678901-2','809-555-2207','Caja pequena con celulares',3),
 (16,'2026-11-14',2,1, 540,1,1,NULL,'Ferreteria Central','001-6012345-3','809-555-3208','Constructora Nigua SRL','002-1789012-3','809-555-2208','Cemento cola y accesorios electricos',3);

-- Numeracion con la misma secuencia de la aplicacion (YYMM####)
DECLARE @K INT, @Fec DATE, @Num INT;
DECLARE cur CURSOR LOCAL FAST_FORWARD FOR SELECT K, Fec FROM #F ORDER BY Fec, K;
OPEN cur; FETCH NEXT FROM cur INTO @K, @Fec;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC @Num = sp_FacturaSecuenciaMensual_next @Cia, 'ENVIOFAC', @Fec, 'admin', 1;

    UPDATE #F SET NumFactura = @Num WHERE K = @K;
    FETCH NEXT FROM cur INTO @K, @Fec;
END
CLOSE cur; DEALLOCATE cur;

-- Insertar encomiendas
INSERT INTO envFacturas (NumFactura, FecFactura, IdCompania, TipFactura, Importe, IdAgencia, IdAgenciaDestino,
                         QuienEnvia, Cedula, TelEnvia, QuienRecibe, CedulaRecibe, TelRecibe, Pagado, Comentario,
                         Estado, EstadoEnvio, IdUsuario)
SELECT NumFactura, Fec, @Cia, 6, Importe, Org, Dst, Envia, CedEnvia, TelEnvia, Recibe, CedRecibe, TelRecibe, Pagado, Coment,
       'A', Est, Usr
FROM #F ORDER BY K;

UPDATE f SET IdFactura = e.IdFactura
FROM #F f JOIN envFacturas e ON e.NumFactura = f.NumFactura AND e.IdCompania = @Cia;

-- Viajes: (Env, fecha, ficha, chofer, agencia origen, usuario)
CREATE TABLE #E (Env INT, Fec DATE, Ficha NCHAR(6), Chofer INT, Org INT, Num INT NULL, IdEnvio INT NULL);
INSERT INTO #E (Env,Fec,Ficha,Chofer,Org) VALUES
 (1,'2026-10-26','F-01',1,1),
 (2,'2026-10-27','F-03',2,2),
 (3,'2026-11-12','F-05',3,1),
 (4,'2026-11-13','F-07',4,2);

DECLARE @E INT, @FecE DATE;
DECLARE cur2 CURSOR LOCAL FAST_FORWARD FOR SELECT Env, Fec FROM #E ORDER BY Fec;
OPEN cur2; FETCH NEXT FROM cur2 INTO @E, @FecE;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC @Num = sp_FacturaSecuenciaMensual_next @Cia, 'ENVIO', @FecE, 'admin', 1;
    UPDATE #E SET Num = @Num WHERE Env = @E;
    FETCH NEXT FROM cur2 INTO @E, @FecE;
END
CLOSE cur2; DEALLOCATE cur2;

INSERT INTO envEnvios (NumEnvio, Fecha, IdCompania, IdFicha, IdChofer, Importe, PagoChofer, IdAgencia, Estado)
SELECT e.Num, e.Fec, @Cia, e.Ficha, e.Chofer,
       (SELECT SUM(f.Importe) FROM #F f WHERE f.Env = e.Env),
       ROUND((SELECT SUM(f.Importe) FROM #F f WHERE f.Env = e.Env) * 0.15, 0),
       e.Org, 'A'
FROM #E e ORDER BY e.Env;

UPDATE e SET IdEnvio = x.IdEnvio FROM #E e JOIN envEnvios x ON x.NumEnvio = e.Num AND x.IdCompania = @Cia;

INSERT INTO envEnviosDetalle (IdEnvio, IdFactura, Estado)
SELECT e.IdEnvio, f.IdFactura, 'A' FROM #F f JOIN #E e ON e.Env = f.Env;

-- Recibos de entrega (Estado de la encomienda = 4)
DECLARE @KR INT, @FecR DATE;
CREATE TABLE #R (K INT, FecR DATE, NumRecibo INT NULL);
INSERT INTO #R (K, FecR) SELECT K, DATEADD(DAY, 1, Fec) FROM #F WHERE Est = 4;
DECLARE cur3 CURSOR LOCAL FAST_FORWARD FOR SELECT K, FecR FROM #R ORDER BY FecR, K;
OPEN cur3; FETCH NEXT FROM cur3 INTO @KR, @FecR;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC @Num = sp_FacturaSecuenciaMensual_next @Cia, 'ENVIOREC', @FecR, 'admin', 1;
    UPDATE #R SET NumRecibo = @Num WHERE K = @KR;
    FETCH NEXT FROM cur3 INTO @KR, @FecR;
END
CLOSE cur3; DEALLOCATE cur3;

INSERT INTO envRecibos (NumRecibo, FecRecibo, IdEnvioFac, IdFactura, IdAgencia, Hora, Recibe, Cedula, Despacha,
                        Cobrado, Comentario, Estado, TelRecibe, IdUsuario)
SELECT r.NumRecibo, r.FecR, f.IdFactura, f.IdFactura, f.Dst,
       CASE f.K % 3 WHEN 0 THEN '09:30' WHEN 1 THEN '11:15' ELSE '15:40' END,
       f.Recibe, f.CedRecibe,
       CASE f.Dst WHEN 1 THEN 'daniel' ELSE 'Estephany' END,
       CASE WHEN f.Pagado = 1 THEN 0 ELSE f.Importe END,
       CASE WHEN f.Pagado = 1 THEN 'Entregado - pagado en origen' ELSE 'Entregado - cobrado en destino' END,
       'A', f.TelRecibe, CASE f.Dst WHEN 1 THEN 1 ELSE 3 END
FROM #F f JOIN #R r ON r.K = f.K;

-- Lo cobrado en destino queda marcado como pagado (igual que sp_env_Recibos_Mant)
UPDATE e SET Pagado = 1
FROM envFacturas e JOIN envRecibos r ON r.IdEnvioFac = e.IdFactura WHERE r.Cobrado > 0;

COMMIT;
GO

-- Resumen
SELECT a.Nombre AS Origen, c.DescCodigo AS Estado, COUNT(*) AS Encomiendas, SUM(f.Importe) AS Importe
FROM envFacturas f
JOIN Agencias a ON a.IdAgencia = f.IdAgencia
JOIN Codigos c ON c.IdMCodigo = 62 AND c.IdCodigo = f.EstadoEnvio
GROUP BY a.Nombre, c.DescCodigo ORDER BY 1, 2;
SELECT (SELECT COUNT(*) FROM envEnvios) Viajes, (SELECT COUNT(*) FROM envEnviosDetalle) Detalles, (SELECT COUNT(*) FROM envRecibos) Recibos;
GO
