# Trae el código del juego y todo lo que hace falta para compilarlo, en las versiones con las que está probado, y le pone los cambios
# de esta receta. Se puede repetir: lo que ya está se queda como está, y si la receta ha cambiado, pone los cambios nuevos.
#
# ⚠ Lo que cambies a mano en juego\ se pierde cuando la receta cambia.
. (Join-Path $PSScriptRoot 'comun.ps1')
if (-not (Get-Command git -EA SilentlyContinue)) { throw 'Falta Git: https://git-scm.com/downloads/win' }
[void](Find-Python)
$env:GIT_TERMINAL_PROMPT = '0'             # si una dirección ya no existe, que falle en vez de pedir una contraseña
$descargas = Join-Path $raiz 'descargas'
$tar = "$env:SystemRoot\System32\tar.exe"  # el de Windows: el de Git no abre un .zip

# Los renglones, tal como los publica cada autor, que los parches los necesitan así; y sin el límite de 260 letras por ruta.
$comoSon = '-c', 'core.autocrlf=false', '-c', 'core.eol=lf', '-c', 'core.longpaths=true'

# Un repositorio en un commit exacto y sin su historia
function Get-Commit([string]$destino, [string]$url, [string]$commit) {
    if (-not (Test-Path -LiteralPath "$destino\.git")) { & git init -q $destino }
    & git -C $destino cat-file -e "$commit^{commit}"
    if ($LASTEXITCODE) { & git -C $destino fetch -q --depth 1 $url $commit }
    if ($LASTEXITCODE -eq 0) { & git -C $destino @comoSon reset -q --hard $commit }
}

# Los repositorios que otro lleva dentro, cada uno en el commit que ese otro dice
function Get-Dentro([string]$carpeta, [string[]]$cuales, [switch]$Todo) {
    $opciones = @('--init', '--depth', '1', '--jobs', '8') + $(if ($Todo) { '--recursive' })
    & git -C $carpeta @comoSon submodule update @opciones -- @cuales
}

# --- el código del juego ----------------------------------------------------------------------------------------------
$commit = 'e73064b32da32b179cddd7040f7feafe95a8a40c'         # la versión 0.2.4
# Dónde va cada parche: la carpeta de juego\, el de su versión para el navegador, que el juego lleva también en el PC (los trae él, en
# lib\N64Recomp-browser\patches), y el de esta receta.
$parches = @(
    @('.',                              '',                 'juego'),
    @('lib\rt64',                       'rt64',             'rt64'),
    @('lib\rt64\src\contrib\hlslpp',    'hlslpp',           ''),
    @('lib\rt64\src\contrib\plume',     'plume',            'plume'),
    @('lib\N64ModernRuntime',           'N64ModernRuntime', 'N64ModernRuntime'),
    @('lib\N64ModernRuntime\N64Recomp', 'N64Recomp',        ''),
    @('lib\RecompFrontend',             'RecompFrontend',   'RecompFrontend')
)
$huellas = Get-ChildItem -LiteralPath "$repo\patches" -Filter *.patch | Sort-Object Name | ForEach-Object { (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.Substring(0, 16) }
$receta  = "$commit $($huellas -join ' ')"
$marca   = Join-Path $juego '.git\receta.txt'                 # lo que lleva puesto; se escribe lo último
if ((Test-Path -LiteralPath $marca) -and (Get-Content -LiteralPath $marca -Raw).Trim() -eq $receta) {
    Write-Host '== el juego ya estaba' -ForegroundColor Cyan
} else {
    Invoke-Paso 'preparar-1-juego' { Get-Commit $juego 'https://github.com/n64hub/mario-party-2-recomp' $commit }
    Invoke-Paso 'preparar-2-bibliotecas' { Get-Dentro $juego 'lib/rt64', 'lib/N64ModernRuntime', 'lib/RecompFrontend', 'lib/mario-party-engine' -Todo }
    Invoke-Paso 'preparar-3-cabeceras-y-parches' { Get-Dentro $juego 'lib/marioparty2', 'lib/N64Recomp-browser' }
    Invoke-Paso 'preparar-4-parches' {
        foreach ($p in $parches) {
            $donde = if ($p[0] -eq '.') { $juego } else { Join-Path $juego $p[0] }
            # Limpio primero, por si llevaba los de otra versión de la receta. Lo que sale de tu ROM y lo compilado no se toca.
            & git -C $donde @comoSon reset -q --hard
            if ($LASTEXITCODE -eq 0) { & git -C $donde clean -fdq }
            if ($LASTEXITCODE -eq 0 -and $p[1]) { & git -C $donde apply --whitespace=nowarn "$juego\lib\N64Recomp-browser\patches\$($p[1]).patch" }
            if ($LASTEXITCODE -eq 0 -and $p[2]) { & git -C $donde apply --whitespace=nowarn "$repo\patches\$($p[2]).patch" }
            if ($LASTEXITCODE) { "error en $($p[0])"; return }
            "$($p[0]): puesto"
        }
    }
    Set-Content -LiteralPath $marca -Value $receta -Encoding ascii
}

# --- las bibliotecas de la consola, ya compiladas ---------------------------------------------------------------------
if (Test-Path -LiteralPath "$consola\x64\bin\SDL2.dll") { Write-Host '== las bibliotecas de la consola ya estaban' -ForegroundColor Cyan } else {
    Invoke-Paso 'preparar-5-consola' { Get-Commit $consola 'https://github.com/worleydl/uwp-dep' 'ac41fe921ac028a742a493a9890528a92099b79c' }
}

# --- un clang que sabe hacer código de N64 ----------------------------------------------------------------------------
# Las correcciones del juego son funciones del propio juego vueltas a escribir, y se compilan para el procesador de la N64. El clang de
# Visual Studio no trae ese procesador; el que va dentro de Zig, sí, y ocupa mucho menos que un LLVM entero.
if (Test-Path -LiteralPath "$zig\zig.exe") { Write-Host '== Zig ya estaba' -ForegroundColor Cyan } else {
    $cual = 'zig-x86_64-windows-0.14.1'
    $zip = Join-Path $descargas "$cual.zip"
    Invoke-Paso 'preparar-6-zig' {
        New-Item -ItemType Directory -Force $descargas | Out-Null
        # Su servidor es lento y a veces corta: se sigue por donde iba.
        for ($vez = 1; $vez -le 8 -and -not (Test-Path -LiteralPath $zip); $vez++) {
            & curl.exe --fail -sSL -C - -o "$zip.parte" "https://ziglang.org/download/0.14.1/$cual.zip"
            if ($LASTEXITCODE -eq 0) { Move-Item -LiteralPath "$zip.parte" $zip } else { Start-Sleep -Seconds 3 }
        }
    }
    $es = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash
    if ($es -ne '554F5378228923FFD558EAC35E21AF020C73789D87AFEABF4BFD16F2E6FEED2C') { throw "$zip no es el archivo que se esperaba (SHA-256 $es): apártalo y repite." }
    Invoke-Paso 'preparar-7-zig' { & $tar -xf $zip -C $descargas }
    Move-Item -LiteralPath "$descargas\$cual" $zig
}

Write-Host "todo listo en $raiz. La carpeta «descargas» ya no hace falta." -ForegroundColor Green
