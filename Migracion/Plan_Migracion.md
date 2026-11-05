# Plan de migración — wfFacturacion → ASP.NET Core MVC (C#) + base de datos nueva

Fecha: 2026-10-11. Base: [Inventario_Migracion.md](Inventario_Migracion.md) (solo objetos utilizados).

## 1. Decisiones de arquitectura

| Tema | Decisión | Motivo |
|---|---|---|
| Plataforma | .NET 10 (LTS), ASP.NET Core MVC con Razor, C# | Soportado por Visual Studio 2026 y con soporte a largo plazo. Verificar la versión instalada en la Fase 0. |
| Solución | `Facturacion.Web` (MVC), `Facturacion.Data` (acceso a datos), `Facturacion.Reports`, `Facturacion.Tests`, `Database` (scripts SQL) | Separa UI, datos y reportes; hoy todo vive en el code-behind. |
| Acceso a datos | **Dapper + procedimientos almacenados** (se conservan los 322 usados) | El código actual ya usa Dapper en ~145 archivos. Conservar los procedimientos reduce el riesgo; solo se corrigen y se versionan. |
| Autenticación | Cookie auth con claims (usuario, agencia, compañía, grupo) sobre `Usuarios` / `UsuariosApp` | Las tablas `AspNet*` no las usa nadie. Los `Session("IdUsuario")` etc. (32 usos) pasan a claims. |
| Reportes | **Reusar los 33 RDLC** con ReportViewerCore, entregando PDF desde una acción MVC. Plan B: QuestPDF | Reescribir 33 reportes cuesta mucho más. La viabilidad en .NET 10 se valida en un spike de la Fase 0. |
| Front-end | Razor + Bootstrap 5 + jQuery (lo que ya usa el sitio) | Evita sumar un framework JS a una migración ya grande. |
| Layouts | 6 master pages → 1 `_Layout` + menú por módulo | El menú se define en un solo lugar. |
| Controles .ascx (23) | Partial views / View Components | |
| Datasets .xsd | Se eliminan. Cada reporte recibe `DataTable` o lista tipada desde Dapper | Los 17 sin uso no se migran. |

## 2. Base de datos nueva

**Nombre propuesto:** `dbFacturacion` (la actual, `dbAsodumiha3`, queda intacta como respaldo y fuente de datos).

| Objeto | Actual | Nueva |
|---|---:|---:|
| Tablas | 97 | 69 usadas |
| Procedimientos | 533 | 322 usados |
| Vistas y funciones | 44 | 8 usadas |

- **Tablas excluidas (28):** las 7 `AspNet*`, `sysdiagrams`, respaldos y temporales (`Partes_bck2`, `GkCtrl_Backup_Restore`, `tmpcontroles`, `tmpCombustibles_Dia`, `tmpPartes_Dia`), el módulo de préstamos antiguo (`pre_Codigos`, `pre_MCodigos`, `pre_PagosDetalle`, `pre_PrestamosCuotas`), el de servicios (`Serv*` sin uso, `ServicioIconos`), `Clientes`, `HChoferes`.
- **Excepción a validar:** `pre_Clientes`, `pre_Pagos` y `pre_Prestamos` sí tienen referencias en código alcanzable y pasan a la nueva base. Confirma con el negocio si el módulo de préstamos sigue vigente.
- **Fuente de verdad en el repo:** proyecto `Database/` con scripts numerados, ejecutados por un runner (DbUp) y una pipeline. Hoy los procedimientos no están versionados y hay correcciones que nunca se desplegaron; esto lo evita.
- **Esquema IG:** se toma el modelo normalizado vigente (`IgOperaciones`, estado calculado). Releer el esquema vivo antes de generar scripts, porque ha cambiado recientemente.
- **Datos:** ETL re-ejecutable (`Database/Etl/`). Los volúmenes son bajos (la tabla mayor, `Choferes`, tiene 3 441 filas), así que el ensayo de carga es rápido. Cada tabla se valida con conteos y sumas de control.
- **Procedimientos:** se extraen de la base viva (nunca del repo), se prueban contra datos reales y se corrigen los que tienen parámetros inconsistentes con sus llamadas.

## 3. Estrategia de corte

Como la base es nueva, **no se puede ir módulo por módulo en producción** sin sincronización bidireccional (costosa y frágil). Se propone:

1. Se construye todo en paralelo al sistema actual.
2. Cada módulo se valida con una copia de datos reales refrescada por el ETL.
3. **Un solo corte final** (ETL final, congelamiento breve del sistema viejo, cambio de URL).
4. Sistema viejo en solo lectura durante 1–2 meses como respaldo.

Costo de esta decisión: durante la migración, cada corrección urgente en el sistema actual debe replicarse en el nuevo. Recomiendo congelar funciones nuevas en el sistema viejo.

## 4. Fases y esfuerzo

Esfuerzo en **días-persona**, incluye pruebas del desarrollador y un 25 % de endurecimiento. Base de cálculo por página: 1 día (<150 LOC), 2 días (150–400), 3,5 días (>400); reportes con ReportViewer a 0,6 de ese valor; +1 día por RDLC; +0,1 día por procedimiento a verificar.

| Fase | Contenido | Días |
|---|---|---:|
| **F0 Fundación** | Solución en VS 2026, capas, `_Layout` y menú, autenticación por claims, manejo de errores y logging, spike de ReportViewerCore, pipeline CI | 15 |
| **F1 Base de datos nueva** | Esquema de 69 tablas, 8 vistas/funciones, 114 procedimientos compartidos, ETL, validación de datos | 32 |
| **F2 Piloto y controles compartidos** | ADM (2 páginas) + login + 23 controles `.ascx` como partial views | 28 |
| **F3 Ingresos/Gastos (IG)** | 50 páginas, 13 RDLC, 59 procedimientos. Independiente del resto; buena para ganar ritmo | 97 |
| **F4 Facturación: catálogos** | Choferes, Fichas, Socios, Suplidores, Medidas, Partes, MCódigos, MEstados | 25 |
| **F5 Facturación: operación** | Facturas de combustible/compras, cobros, abonos, anulación de recibos, ventas y compras de partes, transferencias | 45 |
| **F6 Facturación: reportes** | 14 páginas de reporte + PDF de resumen de cobros, 15 RDLC | 29 |
| **F7 Rodajes y Controles (CR, CN)** | 16 páginas; reutilizan los RDLC de F6 | 31 |
| **F8 Envíos (EN)** | 5 páginas | 11 |
| **F9 Compras (CM)** | 13 páginas, 49 procedimientos | 37 |
| **F10 Estabilización y corte** | Pruebas de aceptación con usuarios, corrida en paralelo, ensayo de corte, capacitación, corte final | 25 |
| **Total** | | **≈ 375** |

Rango razonable: **±30 %** (≈ 260–490 días-persona). Son estimaciones por tamaño de código, no medidas; la F0 y la primera mitad de F3 permiten recalibrarlas con datos reales.

### Dependencias

- F1 es requisito de todo lo demás, pero F0 y F1 pueden avanzar en paralelo tras la primera semana.
- F2 (controles compartidos) bloquea F4–F9, porque FC, CR, CN y EN usan `uc_Fichas`, `uc_Choferes`, `uc_Agencias`, etc.
- F4 debe estar antes de F5 y F7 (catálogos). F6 debe estar antes de los reportes de F7.
- F3 (IG) y F9 (CM) son independientes del resto y se pueden hacer en paralelo.

### Calendario según tamaño del equipo

| Equipo | Duración estimada | Observación |
|---|---|---|
| 1 desarrollador | 17–18 meses | Sin paralelismo. |
| **2 desarrolladores** | **≈ 9 meses** | Recomendado. A: F0, F2, F4, F5, F6. B: F1, F3. Luego reparten F7, F8, F9 y F10. |
| 3 desarrolladores | ≈ 7 meses | Rendimientos decrecientes; más costo de coordinación. |

Calendario con 2 desarrolladores:

| Mes | Desarrollador A | Desarrollador B |
|---|---|---|
| 1 | F0 + F2 (inicio) | F0 + F1 (inicio) |
| 2 | F2, F4 | F1, F3 (inicio) |
| 3–4 | F5 | F3 |
| 5–6 | F5, F6 | F3 (fin) |
| 7 | F7 | F9 |
| 8 | F7, F8 | F9 |
| 9 | F10 (ambos) | F10 (ambos) |

## 5. Criterios de terminado por página

1. Controller + vista + modelo en C#; sin lógica de negocio en la vista.
2. Todos los procedimientos que invoca verificados contra la base nueva (parámetros y resultados).
3. Misma funcionalidad que la página original, comprobada con datos reales.
4. Reportes: PDF comparado contra el que genera el sistema actual con el mismo filtro.
5. Pruebas automáticas para las reglas de cálculo (totales, secuencias de facturas, cuadres) antes de migrar la pantalla.

## 6. Riesgos principales

| Riesgo | Impacto | Mitigación |
|---|---|---|
| ReportViewerCore no funciona bien en .NET 10 | Sube el costo de reportes (33 RDLC) | Spike en F0 con 3 reportes reales (uno con subreporte). Plan B: QuestPDF, +25–35 días. |
| Lógica de negocio dentro del code-behind (≈ 20 600 líneas VB) | Errores de traducción en facturación y cobros | Pruebas de las reglas de cálculo antes de migrar; comparar contra el sistema actual con los mismos datos. |
| Procedimientos desfasados entre repo y base | Reportes con datos incorrectos (ya ocurrió con `RecibosDetalle.TipFactura`) | Extraer de la base viva, versionar, y revisar también los puntos de llamada. |
| Cambios en el sistema actual durante 9 meses | Divergencia entre ambos sistemas | Congelar funciones nuevas; registrar cada corrección para replicarla. |
| Procedimientos "no usados" que usa algo externo (jobs, otros sistemas) | Falla en producción tras el corte | Confirmar con quien administra la base antes de omitirlos. Mantener la base vieja intacta. |
| Módulo IG sigue cambiando | Retrabajo | Congelar el esquema IG antes de F1; migrar IG tras la estabilización. |
| Código sin pruebas ni documentación | Estimaciones imprecisas | Recalibrar al terminar F2 y a mitad de F3. |

## 7. Pendientes que necesito confirmar contigo

Seguí adelante con los valores indicados; si alguno no te sirve, cambia el plan antes de F0.

1. ¿El módulo de **préstamos** (`pre_*`) sigue vigente? Asumí que sí para 3 tablas y no para 4.
2. ¿Los **procedimientos sin uso** (211) pueden descartarse, o los usa algo fuera de esta aplicación?
3. ¿Se acepta el **corte único** con el sistema viejo congelado?
4. ¿Cuántos desarrolladores habrá? El calendario asume 2.

## 8. Primeras dos semanas

1. Crear la solución en VS 2026 con las capas descritas y un repositorio con rama principal protegida.
2. Spike de ReportViewerCore con `CobrosDia.rdlc`, `CuadreRodajes.rdlc` y `igop_Conceptos.rdlc`.
3. Extraer el DDL de las 69 tablas y los 322 procedimientos desde la base viva al proyecto `Database/`.
4. Definir el `_Layout`, el menú y la autenticación por claims; migrar el login.
5. Elegir una página piloto de ADM (`amd_Usuarios`) para fijar el patrón que seguirán las demás.
