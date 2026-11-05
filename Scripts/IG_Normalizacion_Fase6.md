# Modulo Ingresos y Gastos (IG) - Normalizacion de tablas base (Fase 6)

Scripts (ejecutar en este orden con `sqlcmd -I`):

1. `db_Ig_Normalizacion_Fase6.sql` - tablas, claves foraneas, UNIQUE, CHECK, semillas (idempotente)
2. `db_Ig_Procedimientos_Fase6.sql` - SP de catalogos, cuentas, operaciones y carga automatica de ingresos
3. `db_Ig_Informes_Fase6.sql` - SP de informes sobre IgOperaciones
4. `db_Ig_LimpiezaLegado_Fase6.sql` - elimina objetos legados rotos (definiciones en `db_Ig_Legado_Respaldo_Fase6.sql`)

## Modelo resultante

```
IgTiposEstados (1 Activo, 2 Inactivo, 3 Anulado) <----- Estado de todas las tablas de abajo
IgTiposOperaciones (1 Ingresos, 2 Gastos)
IgTiposCuentas (Corriente, Ahorros...)            <---- IgCuentas.IdTipoCuenta
igTiposDocumentos (DP deposito, CK cheque...)

Companias --< IgGrupos --< IgConceptos --< IgOperaciones >-- IgCuentas >-- IgBancos
                                  |                              ^
                                  +-- IdCuentaIng ---------------+     (cuenta de ingreso por defecto)
                                  +-- IdTipFactura (carga automatica desde RecibosDetalle)
```

* El concepto pertenece a un grupo y el grupo a una compania (no se repite IdCompania en el concepto).
* `IgOperaciones.Origen` y `CategoriaId` se conservan, pero ligados al concepto por claves compuestas
  `(IdConcepto, Origen)` y `(IdConcepto, CategoriaId)`: no pueden contradecirlo. La compania se protege con
  `(IdCompania, CuentaId)` y `(CategoriaId, IdCompania)`.
* `IgCuentas.Estado` es ahora una columna calculada ('A','I','X') sobre `IdEstado`, para que el codigo de las
  fases 1-5 (que lee `Estado`) siga funcionando; las escrituras usan `IdEstado`.

## Problemas encontrados y como se resolvieron

| Problema | Solucion |
|---|---|
| Sin FK/UNIQUE/CHECK en ninguna tabla | 24+ FK, UNIQUE por codigo/descripcion, CHECK de importe, numero, orden |
| Estados en 4 tipos distintos | `Estado int` FK a IgTiposEstados (IgCuentas: IdEstado + calculada) |
| Origen/CategoriaId redundantes con el concepto | FK compuestas contra IgConceptos |
| `CuentaIng` era un numero de cuenta como texto | `IdCuentaIng` FK a IgCuentas |
| `TipoCuenta` texto libre | `IdTipoCuenta` FK a IgTiposCuentas |
| `idCliente` era la compania | renombrado a `IdCompania` + FK |
| IgOperaciones sin compania ni Beneficiario | `IdCompania`, `Beneficiario`, `FechaRegistro`, `EsAutomatica` |
| Carga automatica enlazaba concepto y tipo de factura por numeros iguales | `IgConceptos.IdTipFactura` explicito |
| La recarga mensual borraba tambien los depositos digitados | solo reemplaza `EsAutomatica = 1` activas; respeta anulaciones |
| Informes sumaban operaciones anuladas | todos filtran `Estado = 1` |
| Informe de combustible con IDs fijos (1, 13) | conceptos/grupos cuyo nombre contenga COMBUSTIBLE |
| Balance anterior del cuadro anual limitado al rango | acumula todo lo previo |

## Paginas reconstruidas sobre el modelo nuevo

Las seis paginas huerfanas se reconstruyeron y ya tienen enlace en el menu:

* **Cargas Excel/CSV** (`ig_CargarOpXLS`, `ig_CargarDep_Ck_XLS`, `ig_CargarChequesXLS`, `ig_Cons_IG`): las cuatro alojan
  el control `UserControl\IG\uc_IgCargaExcel` y solo cambian titulo y tipos permitidos (cualquiera / DP,CK / CK).
  Lee .xlsx/.xls (ACE OLEDB) o .csv por NOMBRE de columna (Fecha, Tipo, Numero, Cuenta, Concepto, Importe,
  Beneficiario, Nota); el concepto se busca por descripcion y la cuenta por numero; valida todo antes de guardar
  (fecha, importe, cuenta/concepto activos, origen del concepto, beneficiario en cheques, duplicados en BD y archivo) y
  guarda con `spIgOperaciones_Mant`. Incluye plantilla CSV descargable.
* `ig_rpt_Mes`: usa `sp_igop_rpt_Mes` + `igop_Periodos.rdlc`, con filtro de cuenta.
* `ig_rpt_Diarios`: informe HTML concepto x dia (`sp_igop_rpt_Dias`) con exportacion CSV.