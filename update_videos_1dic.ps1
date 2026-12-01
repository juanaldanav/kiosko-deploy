<#
  update_videos_1dic.ps1 — Quita los videos de promo de martes (minipostres), miercoles (rebanadas)
  y viernes (copitas): vencieron el 30-nov. Quedan Refresher (lunes) y jueves de roles.
  Solo toca MenuPage.jsx (con backup .bak_<fecha>). NO toca api.js, order.js, .env ni hidden_*.json.
  Uso:  irm "<url de este script>" | iex     (luego F5 al Chrome del kiosko)
#>
param(
  [string]$AppRoot = "",
  [string]$Ref     = "aa52e2b15db054fbb3f561d2c2da74c658d6b4b5"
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
foreach ($p in 'FlechasScroll target=','lastTimestamp = null','KIOSKO_REFRESHER.mp4') {
  if (-not (Select-String -Path $tmp -Pattern $p -SimpleMatch -Quiet)) { throw "MenuPage no trae '$p'. Abortado." }
}
foreach ($p in 'MARTES.mp4','MIERCOLES.mp4','COPITAS.mp4') {
  if (Select-String -Path $tmp -Pattern $p -SimpleMatch -Quiet) { throw "MenuPage todavia trae $p. Abortado." }
}

$dest = Join-Path $AppRoot ($rel -replace '/','\')
Copy-Item $dest "$dest.bak_$ts" -Force
Copy-Item $tmp $dest -Force
Remove-Item $tmp -Force -EA SilentlyContinue
Write-Host "OK -> $rel" -ForegroundColor Green
Write-Host ""
Write-Host "LISTO. Da F5 al Chrome del kiosko." -ForegroundColor Green
Write-Host "Ya no salen los videos de martes, miercoles ni viernes (copitas)." -ForegroundColor Yellow
