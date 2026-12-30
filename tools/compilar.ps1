# Compila el juego para la consola: compilado\MarioParty2.exe
# Se puede repetir las veces que haga falta. Solo vuelve a compilar lo que haya cambiado.
. (Join-Path $PSScriptRoot 'comun.ps1')
Confirm-Ruta "$juego\.git\receta.txt" 'Falta el código del juego: ejecuta preparar.ps1.'
Confirm-Ruta "$consola\x64\lib\SDL2.lib" 'Faltan las bibliotecas de la consola: ejecuta preparar.ps1.'
Confirm-Ruta "$zig\zig.exe" 'Falta Zig: ejecuta preparar.ps1.'
$rom = "$roms\marioparty2.n64.us.1.0.z64"
Confirm-Ruta $rom 'Falta la ROM: ejecuta roms.ps1.'
$python = Find-Python
$dedonde = '--juego', $juego, '--zig', $zig, '--consola', $consola, '--rom', $rom, '--sale', $compilado
Import-VisualStudio escritorio
Invoke-Paso 'compilar-1-bibliotecas' { & $python -X utf8 (Join-Path $PSScriptRoot 'construir.py') bibliotecas @dedonde }
Import-VisualStudio consola
Invoke-Paso 'compilar-2-programa' { & $python -X utf8 (Join-Path $PSScriptRoot 'construir.py') programa @dedonde }
Confirm-Ruta $programa 'La compilación no ha dejado el programa.'
Write-Host ('listo: {0}  ({1:N1} MB)' -f $programa, ((Get-Item -LiteralPath $programa).Length / 1MB)) -ForegroundColor Green
