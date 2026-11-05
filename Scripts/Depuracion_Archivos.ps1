<#
 Depuracion de archivos sin uso de wfFacturacion (reportes .rdlc, user controls .ascx y DataSets .xsd)
 Origen: Scripts\Depuracion_BD_y_Archivos.md

 Que hace:
   1) MUEVE (no borra) cada archivo sin uso, con sus archivos asociados, a la carpeta _Depurados\ conservando su ruta.
      - .ascx  -> .ascx.vb y .ascx.designer.vb
      - .xsd   -> .xsc, .xss, .Designer.vb, .Designer.vb.bak y .vb
   2) Quita de wfFacturacion.vbproj las entradas (Content / None / Compile / EmbeddedResource) de esos archivos.
   3) Quita tambien entradas "huerfanas" de reportes (.rdlc) cuyo archivo ya no existe en disco.
   4) Hace antes una copia del .vbproj (wfFacturacion.vbproj.bak_depuracion).

 Uso (desde la carpeta del proyecto):
   powershell -ExecutionPolicy Bypass -File Scripts\Depuracion_Archivos.ps1            # simulacion
   powershell -ExecutionPolicy Bypass -File Scripts\Depuracion_Archivos.ps1 -Ejecutar  # aplica
   powershell -ExecutionPolicy Bypass -File Scripts\Depuracion_Archivos.ps1 -Revertir -Ejecutar  # devuelve todo desde _Depurados

 Despues de ejecutar: compile la solucion y pruebe. Cuando todo este bien, elimine la carpeta _Depurados
 (o no la incluya en el control de versiones / publicacion).
#>
param(
    [switch]$Ejecutar,
    [switch]$Revertir,
    [string]$Raiz = (Split-Path -Parent $PSScriptRoot)
)
$ErrorActionPreference = 'Stop'
$proyecto = Join-Path $Raiz 'wfFacturacion.vbproj'
$destino  = Join-Path $Raiz '_Depurados'
$registro = Join-Path $destino '_movimientos.csv'

$rdlc = @(
    'Reports_rdlc\FC\CuadroRodajesMes.rdlc',
    'Reports_rdlc\FC\CueadreCombustibles.rdlc',
    'Reports_rdlc\FC\EstadoCuentaFicha - Backup - Backup.rdlc',
    'Reports_rdlc\FC\FacturasPV.rdlc',
    'Reports_rdlc\FC\FacturasPV3.rdlc',
    'Reports_rdlc\FC\fc_RecibosPV.rdlc',
    'Reports_rdlc\FC\fc_RecibosPV3.rdlc',
    'Reports_rdlc\FC\RecibosPV - Backup.rdlc',
    'Reports_rdlc\FC\RecibosPV.rdlc',
    'Reports_rdlc\FC\RecibosPV3.rdlc',
    'Reports_rdlc\FC\ResumenDeudaPendiente.rdlc',
    'Reports_rdlc\IG\igop_Combustible_Cob_Mes.rdlc',
    'Reports_rdlc\IG\igop_Combustible_Cob_Periodo.rdlc',
    'Reports_rdlc\IG\igop_Combustible_Fac_Periodo.rdlc',
    'Reports_rdlc\IG\igop_Combustible_Gls_Mes.rdlc',
    'Reports_rdlc\IG\igop_Combustible_Gls_Periodo.rdlc',
    'Reports_rdlc\IG\igop_Comb_Periodo.rdlc',
    'Reports_rdlc\IG\igop_Importe_Mes.rdlc',
    'Reports_rdlc\IG\igop_Importe_Periodo.rdlc',
    'Reports_rdlc\IG\ig_CierreCombustibleDiario.rdlc',
    'Reports_rdlc\MV\mv_Recibos.rdlc',
    'Reports_rdlc\MV\mv_rpt_PagosDia.rdlc',
    'Reports_rdlc\PP\rptCobro_Dia.rdlc',
    'Reports_rdlc\PP\rptConsPrestamos.rdlc',
    'Reports_rdlc\PP\rptConsPrestamos3.rdlc',
    'Reports_rdlc\PP\rptPagoCuotas.rdlc',
    'Reports_rdlc\PP\rptPagoCuotas3.rdlc',
    'Reports_rdlc\PP\rptPagosPrestamosMes.rdlc',
    'Reports_rdlc\PP\rptPrestamos.rdlc',
    'Reports_rdlc\PP\rptPrestamos3.rdlc',
    'Reports_rdlc\PP\rptPrestamosConsumo.rdlc',
    'Reports_rdlc\PP\rptPrestamosEstadoCuenta.rdlc',
    'Reports_rdlc\PP\rptPrestamosPendientes.rdlc',
    'Reports_rdlc\PP\rptPrestamosVencidos.rdlc',
    'Reports_rdlc\PP\rptResumenDeudaPendiente.rdlc',
    'Reports_rdlc\PP\rptVolantePago.rdlc',
    'Reports_rdlc\PP\rptVolantePago3.rdlc',
    'Reports_rdlc\PP\rpt_pre_Cobros.rdlc',
    'Reports_rdlc\RP\FacturasPV3.rdlc',
    'Reports_rdlc\RP\RecibosPV - Backup - Backup.rdlc',
    'Reports_rdlc\RP\RecibosPV - Backup.rdlc',
    'Reports_rdlc\RP\RecibosPV3.rdlc',
    'Reports_rdlc\RP\ServFacturasPV.rdlc',
    'Reports_rdlc\RP\ServFacturasPVbck.rdlc',
    'Reports_rdlc\RP\ServRecibosPV.rdlc',
    'Reports_rdlc\RP\ServRecibosPV2.rdlc',
    'Reports_rdlc\RP\ServRecibosPV_Claude.rdlc',
    'Reports_rdlc\zzzrdlc\AcuerdosPV.rdlc',
    'Reports_rdlc\zzzrdlc\AnularDeuda.rdlc',
    'Reports_rdlc\zzzrdlc\BeneficiosFact.rdlc',
    'Reports_rdlc\zzzrdlc\DDD.rdlc',
    'Reports_rdlc\zzzrdlc\Facturas.rdlc',
    'Reports_rdlc\zzzrdlc\FacturasDeuda.rdlc',
    'Reports_rdlc\zzzrdlc\fc_CobrosDia.rdlc',
    'Reports_rdlc\zzzrdlc\fc_FacturasPV.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\AcuerdosPV.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\AnularDeuda.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\BeneficiosFact.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\CT\ct_CobrosDias.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\CT\ct_CobrosDiass.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\CT\ct_Cons_Minutos.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\CT\ct_FacturasDias.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\CT\ct_FacturasFechas.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\CT\ct_PagosDias.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\CT\ct_Recibos.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\DDD.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\Facturas.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\FacturasDeuda.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\fc_CobrosDia.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\fc_FacturasPV.rdlc',
    'Reports_rdlc\zzzrdlc\NewFolder1\Recibos.rdlc',
    'Reports_rdlc\zzzrdlc\Recibos.rdlc'
)
$ascx = @(
    'UserControl\FC\uc_Bancos.ascx',
    'UserControl\FC\uc_Companias.ascx',
    'UserControl\FC\uc_FichasDeuda.ascx',
    'UserControl\FC\uc_Productos.ascx',
    'UserControl\IG\uc_Anos.ascx',
    'UserControl\IG\uc_Conceptos.ascx',
    'UserControl\IG\uc_Cuentas.ascx',
    'UserControl\IG\uc_CuentasBCK.ascx',
    'UserControl\IG\uc_Origen.ascx',
    'UserControl\IG\uc_TipDoc.ascx'
)
$xsd = @(
    'App_Code\dsRpt_ResumenCombustibles.xsd',
    'App_Code\dsRpt_ResumenPartes.xsd'
)

# ---------- Revertir ----------
if ($Revertir) {
    if (-not (Test-Path $registro)) { throw "No existe $registro" }
    foreach ($f in Import-Csv $registro) {
        $o = Join-Path $destino $f.Ruta; $d = Join-Path $Raiz $f.Ruta
        if (Test-Path -LiteralPath $o) {
            Write-Host ("REVIERTE  " + $f.Ruta)
            if ($Ejecutar) {
                New-Item -ItemType Directory -Force (Split-Path $d) | Out-Null
                Move-Item -LiteralPath $o -Destination $d
            }
        }
    }
    $bak = "$proyecto.bak_depuracion"
    if ($Ejecutar -and (Test-Path $bak)) { Copy-Item $bak $proyecto -Force; Write-Host 'wfFacturacion.vbproj restaurado desde la copia.' }
    if (-not $Ejecutar) { Write-Host '(simulacion: use -Revertir -Ejecutar para aplicar)' }
    return
}

# ---------- Lista de archivos a mover (principal + asociados) ----------
$mover = New-Object System.Collections.Generic.List[string]
$todos = New-Object System.Collections.Generic.List[string]   # incluye archivos que ya no existen (p. ej. ya movidos)
function Agregar($rel) {
    if (-not $todos.Contains($rel)) { $todos.Add($rel) }
    if ((Test-Path -LiteralPath (Join-Path $Raiz $rel)) -and -not $mover.Contains($rel)) { $mover.Add($rel) }
}
foreach ($r in $rdlc) { Agregar $r }
foreach ($r in $ascx) { Agregar $r; Agregar "$r.vb"; Agregar "$r.designer.vb" }
foreach ($r in $xsd) {
    $b = $r.Substring(0, $r.Length - 4)
    Agregar $r; Agregar "$b.xsc"; Agregar "$b.xss"; Agregar "$b.Designer.vb"; Agregar "$b.Designer.vb.bak"; Agregar "$b.vb"
}

# ---------- Entradas del vbproj ----------
$xml = New-Object System.Xml.XmlDocument
$xml.PreserveWhitespace = $true
$xml.Load($proyecto)
$ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
$ns.AddNamespace('m', $xml.DocumentElement.NamespaceURI)
$setMover = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
foreach ($m in $todos) { [void]$setMover.Add($m) }
$quitar = New-Object System.Collections.ArrayList
$huerfanas = New-Object System.Collections.ArrayList
foreach ($it in $xml.SelectNodes('//m:ItemGroup/*[@Include]', $ns)) {
    $inc = $it.GetAttribute('Include')
    if ($inc.Contains('*')) { continue }
    if ($setMover.Contains($inc)) { [void]$quitar.Add($it); continue }
    if ($inc -match '^Reports_rdlc\\.*\.rdlc$' -and -not (Test-Path -LiteralPath (Join-Path $Raiz $inc))) { [void]$huerfanas.Add($it) }
}

Write-Host ("Archivos a mover: {0}  | entradas del vbproj a quitar: {1}  | entradas huerfanas de reportes: {2}" -f $mover.Count, $quitar.Count, $huerfanas.Count)
foreach ($m in $mover) { Write-Host ("MUEVE     " + $m) }
foreach ($h in $huerfanas) { Write-Host ("HUERFANA  " + $h.GetAttribute('Include')) }
if (-not $Ejecutar) { Write-Host '(simulacion: use -Ejecutar para aplicar)'; return }

# ---------- Aplicar ----------
if (-not (Test-Path "$proyecto.bak_depuracion")) { Copy-Item $proyecto "$proyecto.bak_depuracion" }
New-Item -ItemType Directory -Force $destino | Out-Null
$lineas = @('Ruta')
foreach ($m in $mover) {
    $o = Join-Path $Raiz $m; $d = Join-Path $destino $m
    New-Item -ItemType Directory -Force (Split-Path $d) | Out-Null
    Move-Item -LiteralPath $o -Destination $d -Force
    $lineas += $m
}
$lineas | Set-Content -Encoding UTF8 $registro
foreach ($it in (@($quitar) + @($huerfanas))) {
    $padre = $it.ParentNode
    $prev = $it.PreviousSibling
    if ($prev -and $prev.NodeType -eq 'Whitespace') { [void]$padre.RemoveChild($prev) }
    [void]$padre.RemoveChild($it)
}
$cfg = New-Object System.Xml.XmlWriterSettings
$cfg.Encoding = New-Object System.Text.UTF8Encoding($false)
$cfg.Indent = $false
$w = [System.Xml.XmlWriter]::Create($proyecto, $cfg)
$xml.Save($w); $w.Close()
Write-Host 'Listo. Compile la solucion y pruebe. Para deshacer: -Revertir -Ejecutar'
