# RHNominas — Análisis y plan de migración

Fecha: 2026-10-21 · Base: `C:\WebApp\RHNominas.zip` (extraído y revisado; no se ejecutó nada ni se tuvo acceso a la BD).

---

## 1. Análisis del proyecto actual

### 1.1 Qué es
Sistema de RRHH y nómina (cultura `es-DO`: ISR, AFP/ARS, TSS, DGT-3/DGT-4, regalía pascual, prestaciones, vacaciones, propinas). ASP.NET **WebForms** en **VB.NET**, `targetFramework 4.0`, acceso a datos con **LINQ to SQL** (`DCls_RHumanos.dbml`) contra SQL Server `DBRHUMANOS`.

### 1.2 Tamaño y composición

| Elemento | Cantidad |
|---|---|
| Código VB (sin designer) | ~42 700 líneas, 281 archivos `.vb` |
| Páginas `.aspx` / Master / User controls | 153 / 14 / ~100 `.ascx` (155 archivos en `UserControl`) |
| DataContext LINQ to SQL (designer) | 1,9 MB; **198 tablas/vistas y 480 procedimientos** mapeados |
| Reportes RDLC | 40 archivos (unos 15–18 activos; el resto son `Backup`, `xxx/`, `Report.rdlc`…) |
| DataSets tipados (`ds*.xsd`) | 26, solo para alimentar RDLC |
| Archivos de ruido | ~82 `Copy`/`Backup`/`.exclude`, carpetas `ztmp`, `zzTemp`, `zprg*`, 1 233 JS y ~500 CSS de plugins/temas (jQuery 1.4.1) |

Distribución funcional (por prefijo de página): `nom_` 32 · `emp_` 23 · `adm_` 20 · `reg_` 6 · `vac_` 5 · `base_` 5 · `tss_` 4 · `rpt_` 4.

### 1.3 Hallazgos clave

**Arquitectura**
- Lógica en code-behind; las páginas llaman a SP vía el DataContext (`db_.sp_NomParametros_list_Act(...)`). Casi no hay capa de negocio: **el cálculo de nómina vive en los SP** (`sp_Calc_Nominas`, `sp_Calc_ISR`, `sp_Calc_Novedades`, `sp_Calc_Prestaciones`, …). Eso es bueno: se conserva y se optimiza en BD en vez de reescribir.
- Estado por **Session** a través de `Class_Seccion` (1 309 usos en 139 archivos: compañía, usuario, perfil, nómina activa…). Es el mayor acoplamiento a deshacer.
- `Class_CalculoRetenciones.vb` son funciones vacías (código muerto). Muchísimo código comentado.
- Mezcla de aplicaciones copiadas: `Main.aspx` habla de "Combustibles y Partes / Préstamos / Ingresos y Gastos"; `ztmp` contiene páginas de "Colegio/Padres/Cajeros".

**Multiempresa — ya existe a medias**
- ~214 columnas `IdCompania` en el modelo, es decir, el diseño es **una BD con discriminador por compañía**, y hay tablas `aspnet_CniaUsers` y `aspnet_CniaUsersInRoles` (usuario↔compañía y rol por compañía) que hoy no se aprovechan bien.
- La compañía activa se guarda en Session. En `nom_Proc_CalcNominas.aspx.vb` hay valores **fijos**: `pCompania = 1` como respaldo y `Class_Seccion.Nomina = 2022001` — un riesgo real de calcular la nómina de la empresa equivocada.

**Seguridad (urgente, independiente de la migración)**
- `web.config` contiene en texto plano: la clave del usuario **`sa`** de SQL Server, la clave SMTP de una cuenta Gmail y las credenciales de la API de SMS. **Considérelas comprometidas: rotarlas ya** y no copiarlas al proyecto nuevo.
- Conexión como `sa` y servidor `DESKTOP-…` (equipo de desarrollo).
- El login pasa usuario y clave a `sp_UserAndPassWord`; hay que verificar en BD cómo se guarda la clave (`aspnet_Membership.PasswordFormat`: 0 = texto plano, 1 = hash, 2 = cifrada).
- `web.config` no define `<authorization>`; la protección depende de lo que cada página revise en Session. `loginUrl="Main.aspx"` no coincide con `login.aspx`, y el login redirige a `Seleccion_Compania.aspx` / `MenuRHumanos.aspx`, que no aparecen en el zip (la página existente es `sys_Seleccion_Compania.aspx`).
- `debug="true"` en producción.

**Reportes**
- RDLC + ReportViewer 10 (2010) + `cls_pdf.vb` para exportar PDF. ReportViewer WebForms no existe en .NET moderno; los DataSets `.xsd` solo existen para el diseñador.

**Base de datos (según el DBML; los cuerpos de los SP no vienen en el zip)**
- ~60 entidades con el mismo juego CRUD de SP (`_ins`, `_upd`, `_est`, `_mant`, `_list_edit`) = unos 300 SP triviales. Prefijo `sp_` (provoca búsqueda previa en `master`).
- Tablas `tmp*` permanentes (`tmpEmpleados`, `tmpTransacciones`, …) usadas como temporales → contención y bloqueos con varios usuarios/empresas.
- Tablas históricas `H*` (`HNomTransacciones`, `HEmplAsistencias`…) que crecen sin archivado.
- ~60 vistas `viC_/viE_/viD_` que son catálogos simples cargados en cada página.
- Tablas `aspnet_*` completas (Membership/Profile/WebParts) con uso parcial.
- `Imagenes`, fotos y documentos guardados en BD (`Handler_Foto/Logo/file.ashx`).

---

## 2. Decisiones de arquitectura (tomadas)

| Tema | Decisión | Por qué |
|---|---|---|
| Plataforma | **ASP.NET Core MVC sobre .NET 10 (LTS)**, solución para Visual Studio 2026 | MVC 5 clásico no funciona con Visual Studio moderno ni con .NET actual; "MVC" hoy es ASP.NET Core MVC. |
| Lenguaje | **C# 14** | — |
| Estructura | **Monolito modular**: un solo despliegue, `Areas` MVC + un proyecto de clases por módulo | Cumple "separar por módulos" sin el costo de microservicios. |
| Datos | **Dapper** (+ `Microsoft.Data.SqlClient`); repositorios por módulo; se **mantienen los SP de cálculo y reportes**, el CRUD simple pasa a SQL parametrizado | Dapper llama SP o SQL igual de fácil; reescribir el cálculo de nómina en C# sería el mayor riesgo sin beneficio. |
| Autenticación | **ASP.NET Core Identity** con *stores* propios en Dapper (tablas nuevas `Seg_*`), políticas por rol y permiso | Reemplaza Membership/Session. |
| Multiempresa | **Una BD, discriminador `IdCompania`** (ya existe) + `ICompanyContext` obligatorio en todo repositorio + **Row-Level Security** de SQL Server (`SESSION_CONTEXT`) como red de seguridad | Nóminas separadas por empresa sin duplicar BD; RLS evita que un olvido en el código mezcle empresas. Si alguna empresa exige BD propia, el `ICompanyContext` ya permite resolver otra cadena de conexión. |
| Reportes | Cada reporte = **Vista Razor (HTML)** + datos de un SP; **PDF generado desde ese mismo HTML con Playwright/Chromium** (servicio `IReportRenderer`) | Una sola plantilla para HTML y PDF, sin licencias de pago, diseño con CSS. Alternativa si no se quiere Chromium en el servidor: QuestPDF (dos plantillas por reporte). |
| UI | Bootstrap 5 + jQuery actual (se descartan los 1 233 JS / 500 CSS heredados) + DataTables | — |
| Config/secretos | `appsettings` + User Secrets / variables de entorno / Key Vault | — |
| Otros | Serilog, FluentValidation, health checks, Swagger solo si se expone API | — |

### Estructura de solución propuesta
```
RHNominas.sln
 ├─ Rh.Web                 (Host MVC: Login, layout, Areas, DI)
 │   └─ Areas/ Administracion, Empleados, Asistencia, Nomina, Vacaciones,
 │             Prestaciones, Regalias, Tss, Reportes, Seguridad
 ├─ Rh.Core                (ICompanyContext, Result<T>, utilidades, fechas/ISR comunes)
 ├─ Rh.Data                (IDbConnectionFactory, Dapper, RLS, migraciones SQL)
 ├─ Rh.Reports             (IReportRenderer HTML/PDF, plantillas base, firma/logo)
 ├─ Rh.Modulo.<Nombre>     (servicios + repositorios + modelos por módulo)
 └─ Rh.Tests               (unitarias + pruebas de paridad de nómina)
```

### Módulos (mapeo desde las páginas actuales)

| Módulo | Origen |
|---|---|
| **Seguridad** (login, usuarios, roles, empresas) | `login`, `Account/*`, `sys_Seleccion_Compania`, `adm_Companias*` |
| **Administración / Catálogos** | `adm_*` (bancos, cargos, deptos, CCostos, grupos AFP/ARS, ISR, tarifas, turnos, códigos, estados) |
| **Empleados** | `emp_*` (datos personales, cuentas, dependientes, docs, fotos, bajas, movimientos, préstamos, incapacidades) |
| **Asistencia y horas** | `emp_Asistencias`, `nom_Cargar_Horas*`, `nom_Horas*`, `adm_Cargar_AsistenciasReloj` |
| **Nómina** | `nom_*` (parámetros, novedades, cálculo, cierre mensual/anual, consultas) |
| **Vacaciones** | `vac_*`, `emp_rpt_Vacaciones_Anual` |
| **Prestaciones** | `base_Prestaciones`, `Site_Prestaciones`, `PrestacionesEmpl/Trans` |
| **Regalía** | `reg_*`, `base_Regalias` |
| **Otras nóminas / Propinas** | `base_OtrasNominas`, `emp_Propinas`, `adm_Propinas` |
| **TSS / DGT** | `tss_*`, `rpt_DGT*` |
| **Reportes** | `*_rpt_*` + 15–18 RDLC activos |

---

## 3. Plan de trabajo por fases

Estimación orientativa para **1–2 desarrolladores** con apoyo funcional de quien conozca la nómina; se afina al cierre de la Fase 0. Total aproximado: **6–8 meses**.

### Fase 0 — Preparación (1–2 semanas)
1. Rotar credenciales expuestas (sa, SMTP, SMS) y crear un login de SQL con permisos mínimos.
2. Obtener **backup de `DBRHUMANOS` y script completo de esquema + SP** (hoy solo hay firmas en el DBML).
3. Inventario de páginas **realmente usadas** (log IIS o una semana de telemetría) para no migrar `Copy`, `ztmp`, `zzTemp`, `zprg*`, `Report.rdlc`, etc.
4. Congelar el código en control de versiones (el zip no es un repo) y definir la matriz de roles/permisos.
5. **Juego de pruebas dorado**: nóminas cerradas de 3–4 períodos (incluida regalía, prestaciones, ISR) con resultados esperados, para comparar contra el sistema nuevo.

### Fase 1 — Base de la solución (3–4 semanas)
- Crear la solución .NET 10 / VS 2026, `Rh.Data` con `IDbConnectionFactory`, convenciones Dapper (mapeo snake/Pascal, `TypeHandler` de fechas) y logging.
- Generar POCOs desde el esquema (no del designer de 1,9 MB).
- **Seguridad y multiempresa** (puntos 7, 8, 9 del pedido):
  - Tablas `Seg_Usuarios`, `Seg_Roles`, `Seg_Permisos`, `Seg_UsuarioEmpresaRol` (reutiliza la idea de `aspnet_CniaUsersInRoles`).
  - **Login** (usuario + clave) con bloqueo por intentos, y **selección de empresa** tras autenticar si el usuario tiene varias; la empresa activa viaja en *claim*, nunca en Session ni en valores fijos.
  - Compatibilidad de claves: un `IPasswordHasher` que valida el hash heredado de Membership y lo **re-hashea (PBKDF2/Argon2) al primer ingreso**; si las claves están en texto plano, se fuerza cambio.
  - Roles iniciales: *Administrador de plataforma, Administrador de empresa, Nómina, RRHH, Consulta/Auditor*; autorización por política (`[Authorize(Policy=…)]`) en cada acción.
  - `ICompanyContext` + RLS (`SESSION_CONTEXT('IdCompania')`) + prueba automatizada que intenta leer datos de otra empresa.
- Layout, menú dinámico por permisos, manejo global de errores.
- **Entregable:** login funcional, cambio de empresa, usuarios/roles/empresas administrables.

### Fase 2 — Análisis y optimización de BD (en paralelo, 3–4 semanas)
1. **Medición**: Query Store y `sys.dm_exec_query_stats` en una réplica con datos reales; ejecutar el cálculo de nómina de una empresa grande y registrar tiempos por SP.
2. Revisar los SP `sp_Calc_*` y `sp_rpt_*` en busca de: cursores/bucles fila a fila, funciones escalares en `WHERE`, `SELECT *`, `NOLOCK` indiscriminado, *parameter sniffing*, conversiones implícitas.
3. **Índices**: toda tabla con `IdCompania` debe tener índices que lo tengan como primera columna (más `IdNomina`/`IdEmpleado` según consulta); revisar índices faltantes/duplicados.
4. Reemplazar tablas `tmp*` permanentes por `#temp`/variables de tabla (o añadir clave de sesión + limpieza).
5. **Históricos `H*`**: estrategia de archivado/particionado por año.
6. Imágenes/documentos: mover a disco/almacenamiento de archivos con referencia en BD.
7. Normalización de nombres: nuevo esquema `rh`, prefijo `usp_`; mantener sinónimos hasta apagar el sistema viejo.
8. Eliminar los ~300 SP CRUD triviales a medida que cada módulo pase a Dapper (queda un script de baja por módulo).
9. Subir nivel de compatibilidad a SQL Server 2022 y habilitar Query Store.
- **Entregable:** informe con "antes/después" por SP y script de índices/cambios probado.

### Fase 3 — Motor de reportes (2–3 semanas)
- `IReportRenderer` (HTML → PDF), plantilla base con logo/encabezado de empresa, paginación, numeración y exportación a Excel opcional.
- Convertir primero 2 reportes de referencia (**Volante de pago** y **Nómina general**), validar formato contra el RDLC, y luego el resto.
- Lista de reportes a portar (del inventario de RDLC): Volantes, Nómina, Nómina por depto., Retenciones, Nómina por banco, Resumen por cuenta y por transacción, Validación ingresos/descuentos, IR mensual, Horas trabajadas, Empleados sin horas, DGT-3/DGT-4/Móviles, Empleados por depto., Regalía (3), Prestaciones/Liquidación (3), Asistencia.
- **Entregable:** cada reporte con botones *Ver HTML* / *Descargar PDF* y misma data que el RDLC.

### Fase 4 — Módulos (orden de dependencia, ~12–16 semanas)
Cada módulo se entrega **completo** (pantallas, repositorios Dapper, reportes, permisos, pruebas) antes de pasar al siguiente. VB→C# no se hace "convirtiendo" páginas WebForms (no existe conversión automática a MVC): se **reescriben las vistas**, y solo las rutinas puras (`clsFunciones`, `Class_HorasTurno`, validaciones) pueden pasar con un conversor VB→C# y revisión manual.

| Orden | Módulo | Notas |
|---|---|---|
| 1 | Administración / Catálogos | Pantallas CRUD genéricas reutilizables; sirve de plantilla para el resto. |
| 2 | Empleados | Incluye fotos/documentos y cuentas bancarias. |
| 3 | Asistencia y horas | Importación del reloj, turnos, cálculo de horas (`Class_HorasTurno`). |
| 4 | **Nómina** | Parámetros, novedades, cálculo (llama `sp_Calc_*`), cierre mensual/anual. Eliminar `Nomina = 2022001` y `pCompania = 1` fijos. |
| 5 | Vacaciones | — |
| 6 | Prestaciones, Regalía, Otras nóminas, Propinas | — |
| 7 | TSS / DGT | Archivos y formatos regulatorios: validar con el formato vigente de TSS/DGT. |

### Fase 5 — Paralelo, migración y salida (4–6 semanas)
1. Correr **ambos sistemas en paralelo** 2 ciclos de nómina y comparar al centavo contra el juego dorado (pruebas automáticas de paridad en `Rh.Tests`).
2. Migración de usuarios (con re-hash al primer login) y asignación de empresa/rol.
3. Pruebas de carga con varios usuarios y empresas simultáneas; pruebas de aislamiento entre empresas.
4. Publicación (IIS o Kestrel), HTTPS, respaldos, `appsettings` por entorno, capacitación y retiro del sistema WebForms.

---

## 4. Riesgos y cómo se cubren

| Riesgo | Mitigación |
|---|---|
| Diferencias en el cálculo de nómina | No reescribir `sp_Calc_*`; pruebas de paridad contra nóminas cerradas. |
| Mezcla de datos entre empresas | RLS + `ICompanyContext` + pruebas de aislamiento; eliminar valores fijos. |
| SP no disponibles hasta tener la BD | Fase 0 lo exige antes de empezar Fase 2/4. |
| Cambios regulatorios (ISR, TSS, DGT) | Parámetros en tablas (`ParametrosIsr`, etc.), nunca en código. |
| Alcance inflado por pantallas muertas | Inventario de uso en Fase 0. |
| Claves de usuario heredadas inseguras | Re-hash al primer login o reinicio forzado. |

## 6. Anexo — Auditoría de los scripts SQL recibidos (`Temp.rar`, 2026-10-21)

Contenido: 117 tablas, 72 vistas, 480 procedimientos, 14 funciones (`SQLQuery4` y `SQLQuery5` son el mismo script, solo difieren en la fecha). Sin datos, sin plan de ejecución ni Query Store, por lo que **lo que sigue es revisión estática**; los tiempos reales se miden en la Fase 2.

**Hallazgos**
1. **Las claves se guardan en texto plano.** `sp_UserAndPassWord` compara `Membership.Password` directamente contra la clave escrita (solo `lower()`), sin usar `PasswordSalt`. Además, no distingue mayúsculas. Hay que forzar cambio de clave en la migración y no se puede "re-hashear" lo que no se conoce: se hashea la clave que el usuario escriba en su primer ingreso, si coincide.
2. **El script de tablas no trae PK, índices, FK ni defaults** (0 `CONSTRAINT`, 0 `CREATE INDEX`). Puede ser una opción del asistente de SSMS al generar, o que de verdad no existan. **Falta re-generarlo con "Script indexes / Script keys"** o dar acceso a la BD; es lo más importante para optimizar.
3. **Cálculo de nómina fila por fila.** 15 procedimientos usan `CURSOR` + `WHILE` (`sp_Calc_Nominas`, `sp_Calc_Horas`, `sp_Calc_HorasExtras`, `sp_Calc_HorasTrabajadas`, `sp_Calc_Propinas`, `sp_Calc_Salario(Cta)`, `sp_PrestacionesSel`, tarifas, y dos reportes de distribución monetaria).
   - `sp_Calc_Nominas` recorre `NomTransacciones` y arma una fila de `Nominas` por empleado con ~25 `IF/ELSE`: es un **pivot**, que se reemplaza por un único `INSERT … SELECT` con agregación condicional (`SUM(CASE WHEN IdTrans = @HBas …)`).
   - `sp_Calc_Horas` llama `EXEC sp_NomTransacciones_mant` **por cada empleado y cada tipo de hora** (hasta 7 llamadas por empleado) → una sola sentencia `MERGE`/`INSERT … SELECT` por nómina.
   - `fn_HorasTab` (19 usos) y `fn_CalcImporte` (19 usos) son funciones escalares dentro de `SUM(...)`/ciclos: impiden paralelismo y se ejecutan por fila → convertir a expresiones en línea o TVF en línea.
4. **Aislamiento por empresa: bien.** Los `DELETE` y los `SELECT` de cálculo revisados llevan `IdCompania`. Son la base sobre la que montar RLS. Excepciones normales: catálogos globales sin `IdCompania` (`ParametrosIsr`, `Codigos`, `Estados`, `MEstados`, `DiaFestivos`, `MBancos`, `Mcodigos`, `Mensajes`, `aspnet_*`, `Auditoria_BD`). **`Auditoria_BD` sin empresa** hay que corregirlo para auditar por empresa.
5. **Numeración con `MAX()+1`** (`sp_MaxSecEmpl_ID`, `sp_Max_ID`, `sp_MaxSec_ID`): provoca duplicados con usuarios simultáneos. Cambiar a `SEQUENCE` o a una tabla de secuencias con `UPDATE … OUTPUT` bajo bloqueo. **Error encontrado:** la opción `emplamonestaciones` calcula el máximo sobre `emplasistencias`, no sobre `emplamonestaciones`.
6. **`sp_Calc_ISR` está bien aislado y es simple** (tramos en `ParametrosISR` por año, 5 niveles). Se conserva; devuelve el valor con `OUTPUT` **y** con un `SELECT` extra (doble salida innecesaria).
7. **Duplicados y restos:** `spZ_*` (4 procedimientos), `fn_Calc_Nomina` y `fn_Calc_Nomina_2`, `sp_upd_NomTransacciones` y `…1`: confirmar cuáles se usan y eliminar el resto.
8. `SELECT *` en ~10 procedimientos de actualización; solo 20 de 480 usan `SET NOCOUNT ON` (sin él, cada operación manda mensajes de filas afectadas; con cursores pesa); 9 usan transacciones explícitas y 630 líneas con `TRY` (buen manejo de errores, pero el `CATCH` de `sp_MaxSecEmpl_ID` devuelve `-1` y oculta la causa).
9. Ninguno usa SQL dinámico (`EXEC(...)`/`sp_executesql`): **sin riesgo de inyección en los SP**; el riesgo estaría en el código, que usa parámetros del DataContext.

**Confirmado contra la BD viva (`DBRHUMANOS`, consulta de metadatos de solo lectura, 2026-10-21):** de 119 tablas, **116 son heaps sin ningún índice ni clave primaria**; solo `aspnet_CniaUsers` y `sysdiagrams` tienen. **0 claves foráneas.** Consecuencias: cada consulta por `IdCompania`/`IdEmpleado` es un *table scan*; no hay nada que impida duplicar registros o dejar huérfanos (p. ej. con el `MAX()+1`). La BD tiene hoy ~22 600 filas en total (la mayor: 3 127 empleados), así que los scans aún no duelen: **el problema aparecerá al crecer a varias empresas**. Esto hace que la Fase 2 empiece por: (a) detectar duplicados que impidan crear las PK, (b) crear PK/índices con `IdCompania` primero, (c) añadir FK.

**Efecto en el plan:** la Fase 2 queda concretada así
- 2.1 Re-generar el esquema **con índices, claves y restricciones** (o darnos acceso de lectura al servidor).
- 2.2 Reescribir en orden de impacto: `sp_Calc_Nominas` → `sp_Calc_Horas*` → `sp_Calc_Propinas` → `sp_Calc_Salario*` → reportes de distribución. Cada reescritura se valida contra el original con la misma entrada (comparación `EXCEPT` fila a fila).
- 2.3 Añadir `SET NOCOUNT ON`, reemplazar `MAX()+1` por `SEQUENCE`, retirar `spZ_*` y duplicados.
- 2.4 Índices con `IdCompania` primero, tras medir con Query Store.

## 5. Pendientes que necesito de usted
1. ~~Backup/script de `DBRHUMANOS`~~ Recibidos los scripts (ver Anexo 6). **Falta:** el esquema con índices/claves, o un `.bak` con datos de prueba (aunque sea anonimizado) para medir tiempos.
2. Lista de roles y qué puede hacer cada uno (se parte de los 5 propuestos).
3. Confirmar si alguna empresa exige **BD propia** (si no, queda una BD con discriminador).
4. Si hay un servidor Windows con Chromium permitido para PDF (si no, se usa QuestPDF).
