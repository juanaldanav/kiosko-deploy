<#
  update_promos_1dic.ps1 — Comunicado de mkt 28-nov: ya no hay promos por dia (6x4 minis martes, rebanadas,
  roles, Hora Feliz). Quita la etiqueta "6x4" del carrito y la tarjeta "Martes de Minipostres".
  Solo toca usePromociones.js (con backup .bak_<fecha>). NO toca api.js, order.js, .env ni hidden_*.json.
  Uso:  irm "<url de este script>" | iex     (luego F5 al Chrome del kiosko)
#>
param(
  [string]$AppRoot = "",
  [string]$Ref     = "654758e660821af4bc14ff6c3b05e97d249cbe93"
)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$rel = 'ui/src/hooks/usePromociones.js'
$url = "https://raw.githubusercontent.com/juanaldanav/kiosko-deploy/$Ref/$rel"
Write-Host "Bajando del ref: $Ref" -ForegroundColor Cyan

if (-not $AppRoot) {
  foreach ($c in @('C:\kiosko','C:\Kiosko','C:\interfaz','C:\Interfaz','C:\nomina','C:\Nomina')) {
    if (Test-Path (Join-Path $c 'ui\src\data\catalog_app.json')) { $AppRoot = $c; break }
  }
}
if (-not $AppRoot) { throw "No encontre la app. Corre con -AppRoot 'C:\<carpeta>'." }
Write-Host "App root: $AppRoot" -ForegroundColor Cyan

$ts  = Get-Date -Format 'yyyyMMdd_HHmmss'
$tmp = Join-Path $env:TEMP "kiosko_promos_$ts.js"
Invoke-WebRequest -Uri ($url + "?t=$ts") -Headers @{ 'Cache-Control'='no-cache' } -OutFile $tmp -UseBasicParsing
$len = (Get-Item $tmp).Length
if ($len -lt 6000) { throw "usePromociones bajo incompleto ($len bytes). Abortado, no se toco el kiosko." }
foreach ($p in 'const PROMOS_POR_DIA = false','export const usePromociones','promocionesAplicadas') {
  if (-not (Select-String -Path $tmp -Pattern $p -SimpleMatch -Quiet)) { throw "usePromociones no trae '$p'. Abortado." }
}

$dest = Join-Path $AppRoot ($rel -replace '/','\')
if (-not (Test-Path $dest)) { throw "No existe $dest. Abortado." }
Copy-Item $dest "$dest.bak_$ts" -Force
Copy-Item $tmp $dest -Force
Remove-Item $tmp -Force -EA SilentlyContinue
Write-Host "OK -> $rel" -ForegroundColor Green
Write-Host ""
Write-Host "LISTO. Da F5 al Chrome del kiosko." -ForegroundColor Green
Write-Host "Ya no sale el 6x4 ni la tarjeta de promo del dia." -ForegroundColor Yellow
