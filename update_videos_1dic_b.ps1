<#
  update_videos_1dic_b.ps1 — Comunicado de mkt 28-nov: fuera Hora Feliz, Cumpleanero, martes, miercoles,
  jueves de roles y viernes. Quedan Navidad, Pastel Vainilla y combo baguette (lun/sab/dom).
  Solo toca MenuPage.jsx (con backup .bak_<fecha>). NO toca api.js, order.js, .env ni hidden_*.json.
  Uso:  irm "<url de este script>" | iex     (luego F5 al Chrome del kiosko)
#>
param(
  [string]$AppRoot = "",
  [string]$Ref     = "379685243187245e33cc88fb18a8d91f2c03c221"
)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$rel = 'ui/src/pages/MenuPage.jsx'
$url = "https://raw.githubusercontent.com/juanaldanav/kiosko-deploy/$Ref/$rel"
Write-Host "Bajando del ref: $Ref" -ForegroundColor Cyan

if (-not $AppRoot) {
  foreach ($c in @('C:\kiosko','C:\Kiosko','C:\interfaz','C:\Interfaz','C:\nomina','C:\Nomina')) {
    if (Test-Path (Join-Path $c 'ui\src\data\catalog_app.json')) { $AppRoot = $c; break }
  }
}
if (-not $AppRoot) { throw "No encontre la app. Corre con -AppRoot 'C:\<carpeta>'." }
Write-Host "App root: $AppRoot" -ForegroundColor Cyan
if (-not (Test-Path (Join-Path $AppRoot 'ui\src\components\FlechasScroll.jsx'))) {
  throw "Este kiosko no tiene las flechas del 21-nov. Corre primero update_flechas.ps1. No se toco nada."
}

$ts  = Get-Date -Format 'yyyyMMdd_HHmmss'
$tmp = Join-Path $env:TEMP "kiosko_menu_$ts.jsx"
Invoke-WebRequest -Uri ($url + "?t=$ts") -Headers @{ 'Cache-Control'='no-cache' } -OutFile $tmp -UseBasicParsing
$len = (Get-Item $tmp).Length
if ($len -lt 35000) { throw "MenuPage bajo incompleto ($len bytes). Abortado, no se toco el kiosko." }
foreach ($p in 'FlechasScroll target=','lastTimestamp = null','KIOSKO_REFRESHER.mp4','NAVIDAD.mp4','PASTEL_VAINILLA.mp4') {
  if (-not (Select-String -Path $tmp -Pattern $p -SimpleMatch -Quiet)) { throw "MenuPage no trae '$p'. Abortado." }
}
foreach ($p in 'MARTES.mp4','MIERCOLES.mp4','COPITAS.mp4','JUEVES.mp4','HORAFELIZ.mp4','CUMPLEANERO.mp4') {
  if (Select-String -Path $tmp -Pattern $p -SimpleMatch -Quiet) { throw "MenuPage todavia trae $p. Abortado." }
}

$dest = Join-Path $AppRoot ($rel -replace '/','\')
Copy-Item $dest "$dest.bak_$ts" -Force
Copy-Item $tmp $dest -Force
Remove-Item $tmp -Force -EA SilentlyContinue
Write-Host "OK -> $rel" -ForegroundColor Green
Write-Host ""
Write-Host "LISTO. Da F5 al Chrome del kiosko." -ForegroundColor Green
Write-Host "Solo quedan Navidad, Pastel Vainilla y el combo baguette (lun/sab/dom)." -ForegroundColor Yellow
