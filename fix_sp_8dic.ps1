<#
  fix_sp_8dic.ps1 - La actualizacion de Wansoft (7-dic) quito @HoraAbrir de spInsOrdenPendiente
  y el kiosko ya no podia mandar ordenes. Agrega al final de kiosko-puente\dateHelper.js un parche
  que descarta los parametros que el SP ya no declara. Sirve con o sin la actualizacion.
  NO toca order.js, api.js, .env ni la base. Respaldo: dateHelper.js.bak_<fecha>.
  Uso:  irm "<url de este script>" | iex
#>
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$Ref = '166e00c9fd524e4ed95933965ce6f063d87c7c1b'
$AppRoot = ''
foreach ($c in @('C:\kiosko','C:\Kiosko','C:\interfaz','C:\Interfaz','C:\nomina','C:\Nomina')) {
  if (Test-Path (Join-Path $c 'kiosko-puente\dateHelper.js')) { $AppRoot = $c; break }
}
if (-not $AppRoot) { throw 'No encontre kiosko-puente\dateHelper.js. No se toco nada.' }
$puente = Join-Path $AppRoot 'kiosko-puente'
$dh = Join-Path $puente 'dateHelper.js'
Write-Host "Puente: $puente" -ForegroundColor Cyan
$actual = [IO.File]::ReadAllText($dh)
if ($actual -match 'PARCHE-SP-8DIC') { Write-Host 'El parche ya estaba aplicado. Nada que hacer.' -ForegroundColor Yellow; return }
if ($actual -notmatch "import sql from 'mssql'") { throw "dateHelper.js no trae 'import sql from mssql'. Abortado, no se toco nada." }
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$parche = (Invoke-WebRequest -Uri "https://raw.githubusercontent.com/juanaldanav/kiosko-deploy/$Ref/puente/parche_sp_8dic.js?t=$ts" -UseBasicParsing).Content
if ($parche -notmatch 'PARCHE-SP-8DIC') { throw 'El parche bajo incompleto. Abortado, no se toco nada.' }
Copy-Item $dh "$dh.bak_$ts" -Force
[IO.File]::AppendAllText($dh, ($parche -replace "`r?`n", "`r`n"), (New-Object Text.UTF8Encoding $false))
& node --check $dh
if ($LASTEXITCODE -ne 0) { Copy-Item "$dh.bak_$ts" $dh -Force; throw 'node --check fallo. Se restauro el respaldo.' }
(Get-Item (Join-Path $puente 'routes\order.js')).LastWriteTime = Get-Date
Write-Host 'OK -> kiosko-puente\dateHelper.js (respaldo .bak_'$ts')' -ForegroundColor Green
Write-Host 'Puente reiniciado (nodemon). Si el kiosko estaba cerrado, abre KIOSKO - Shortcut.' -ForegroundColor Green
Write-Host 'LISTO. Haz un pedido de prueba.' -ForegroundColor Green
