# Busca tu ROM en una carpeta (y en las que tenga dentro, también en los .zip) y la deja en para-la-consola\, con el nombre que espera
# el juego. La reconoce por su contenido: da igual cómo se llame, y si es .z64, .n64 o .v64. La tuya no se toca.
#   roms.ps1 -Carpeta D:\ROMS
param([Parameter(Mandatory)][string]$Carpeta)
. (Join-Path $PSScriptRoot 'comun.ps1')
Confirm-Ruta $Carpeta 'Escribe la carpeta donde está tu ROM.'
$python = Find-Python
& $python -X utf8 (Join-Path $PSScriptRoot 'roms.py') $Carpeta $roms
if ($LASTEXITCODE) { throw 'Falta la ROM: sin ella, el juego no se puede compilar.' }
