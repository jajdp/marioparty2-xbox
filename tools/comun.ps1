# Lo que comparten los demás guiones: las rutas, Visual Studio, Python y cómo se cuenta cada paso. No se ejecuta solo.
#
# Todo va en una misma carpeta, la que contiene a este repositorio:
#
#   <raíz>\marioparty2-xbox\     este repositorio
#   <raíz>\juego\                el código del juego y de sus bibliotecas, con los cambios de esta receta  \
#   <raíz>\consola\              SDL2, dxcompiler y lo demás, ya compilado para la consola                  |  preparar.ps1
#   <raíz>\zig\                  un clang que sabe hacer código de N64, para las correcciones del juego    /
#   <raíz>\para-la-consola\      tu ROM, con el nombre que busca el juego: la deja roms.ps1
#   <raíz>\compilado\            el programa: lo deja compilar.ps1
#   <raíz>\paquetes\             lo que se instala en la consola: lo deja empaquetar.ps1
#   <raíz>\registros\            todo lo que dice cada paso
$ErrorActionPreference = 'Stop'
# Si se abre desde PowerShell 7 con otro programa en medio, como cmd o Git Bash, la PowerShell de Windows hereda la lista de módulos de la 7
# y se queda sin Get-FileHash, entre otras.
if ($PSVersionTable.PSVersion.Major -lt 6) { $env:PSModulePath = [Environment]::GetEnvironmentVariable('PSModulePath', 'Machine') }
(Get-Process -Id $PID).PriorityClass = 'BelowNormal'       # compila con todos los núcleos sin estorbar a lo demás

$repo      = Split-Path -Parent $PSScriptRoot
$raiz      = Split-Path -Parent $repo
$juego     = Join-Path $raiz 'juego'
$consola   = Join-Path $raiz 'consola'
$zig       = Join-Path $raiz 'zig'
$roms      = Join-Path $raiz 'para-la-consola'
$compilado = Join-Path $raiz 'compilado'
$paquetes  = Join-Path $raiz 'paquetes'
$registros = Join-Path $raiz 'registros'
$programa  = Join-Path $compilado 'MarioParty2.exe'
if ($raiz -match '\s') { throw "La carpeta «$raiz» lleva espacios: usa otra, como C:\mp2." }
if ($raiz.Length -gt 24) { throw "La ruta «$raiz» es larga, y dentro hay carpetas muy hondas: usa otra, como C:\mp2." }

function Confirm-Ruta([string]$ruta, [string]$que) {
    if (-not (Test-Path -LiteralPath $ruta)) { throw "No está $ruta`n   $que" }
}

# Trae a esta sesión el entorno de Visual Studio 2022. Las bibliotecas del juego se compilan con el de «escritorio», y el programa se
# enlaza con el de la «consola», que solo tiene lo que ella admite. Se puede cambiar de uno a otro: cada vez parte de cero.
$entorno = $null
function Import-VisualStudio([ValidateSet('escritorio', 'consola')][string]$para) {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    Confirm-Ruta $vswhere 'Falta Visual Studio 2022.'
    $piezas = [ordered]@{
        'Microsoft.VisualStudio.Component.VC.Tools.x86.x64'   = 'Desktop development with C++'
        'Microsoft.VisualStudio.Component.VC.CMake.Project'   = 'C++ CMake tools for Windows'
        'Microsoft.VisualStudio.Component.VC.Llvm.Clang'      = 'C++ Clang Compiler for Windows'
        'Microsoft.VisualStudio.ComponentGroup.UWP.Support'   = 'Universal Windows Platform tools'
    }
    $vs = & $vswhere -latest -products '*' -version '[17.0,18.0)' -requires @($piezas.Keys) -property installationPath
    if (-not $vs) {
        $faltan = @($piezas.Keys | Where-Object { -not (& $vswhere -products '*' -version '[17.0,18.0)' -requires $_ -property installationPath) })
        throw 'A Visual Studio 2022 le falta: ' + (@($faltan | ForEach-Object { "«$($piezas[$_])»" }) -join ', ') + '. Se añade con su instalador.'
    }
    if ($script:entorno) {
        Get-ChildItem Env: | Where-Object { -not $script:entorno.ContainsKey($_.Name) } | ForEach-Object { Remove-Item "Env:$($_.Name)" }
        $script:entorno.GetEnumerator() | ForEach-Object { Set-Item -Path "Env:$($_.Key)" -Value $_.Value }
    } else {
        $script:entorno = @{}
        Get-ChildItem Env: | ForEach-Object { $script:entorno[$_.Name] = $_.Value }
    }
    $bat = Join-Path $vs 'VC\Auxiliary\Build\vcvarsall.bat'
    $cual = if ($para -eq 'consola') { 'x64 store' } else { 'x64' }
    & cmd.exe /c "`"$bat`" $cual >nul 2>&1 && set" | ForEach-Object {
        if ($_ -match '^([^=]+)=(.*)$') { Set-Item -Path "Env:$($Matches[1])" -Value $Matches[2] -EA SilentlyContinue }
    }
    if (-not $env:VCToolsVersion -or (($env:VSCMD_ARG_app_plat -eq 'UWP') -ne ($para -eq 'consola'))) { throw "vcvarsall.bat $cual no ha dejado su entorno." }
    # Los de este Visual Studio, delante de cualquier otro CMake, Ninja o clang que haya en el PC
    $env:PATH = "$vs\VC\Tools\Llvm\x64\bin;$vs\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin;$vs\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja;$env:PATH"
}

# Python 3, sea por su lanzador («py») o por su nombre. El «python» de un Windows sin Python solo abre la Tienda: ese no vale.
function Find-Python {
    $ErrorActionPreference = 'SilentlyContinue'
    foreach ($orden in @('py', '-3'), @('python'), @('python3')) {
        if (-not (Get-Command $orden[0])) { continue }
        $opciones = @($orden | Select-Object -Skip 1)
        $ruta = & $orden[0] @opciones -c 'import sys; print(sys.executable if sys.version_info >= (3, 10) else 0)' 2>$null
        if ($ruta -and (Test-Path -LiteralPath $ruta)) { return $ruta }
    }
    throw 'Falta Python 3.10 o más nuevo: https://www.python.org/downloads/windows/'
}

# Ejecuta un paso guardando todo lo que dice en registros\<nombre>.log. Si falla, enseña lo que importa y se detiene.
# Sus variables empiezan todas por «paso»: la orden que recibe ve las de esta función antes que las de su propio guion.
function Invoke-Paso([string]$pasoNombre, [scriptblock]$pasoOrden) {
    New-Item -ItemType Directory -Force $registros | Out-Null
    $pasoRegistro = Join-Path $registros "$pasoNombre.log"
    Write-Host "== $pasoNombre" -ForegroundColor Cyan
    $pasoReloj = [Diagnostics.Stopwatch]::StartNew()
    $pasoAntes = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'     # para la PowerShell de Windows, un simple aviso por stderr es un error
    $global:LASTEXITCODE = 0
    $pasoSalida = New-Object IO.StreamWriter($pasoRegistro, $false, (New-Object Text.UTF8Encoding $false))
    try {
        & $pasoOrden *>&1 | ForEach-Object { $pasoSalida.WriteLine("$_") }
        $pasoCodigo = $LASTEXITCODE
    } finally { $pasoSalida.Close(); $ErrorActionPreference = $pasoAntes }
    if ($pasoCodigo) {
        $pasoMalas = @(Select-String -LiteralPath $pasoRegistro -Pattern '\berror\b|undefined symbol|fatal:' | Select-Object -First 8)
        if ($pasoMalas) { $pasoMalas | ForEach-Object { Write-Host "   $($_.Line)" } }
        else { Get-Content -LiteralPath $pasoRegistro -Encoding utf8 -Tail 12 | ForEach-Object { Write-Host "   $_" } }
        throw "$pasoNombre ha fallado (código $pasoCodigo). Entero, en $pasoRegistro"
    }
    Write-Host ('   bien, {0:N0} s' -f $pasoReloj.Elapsed.TotalSeconds) -ForegroundColor Green
}
