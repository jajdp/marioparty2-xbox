# Arma y firma lo que se instala en la consola: paquetes\MarioParty2Recompiled_<versión>_x64.msix
#   empaquetar.ps1 -Version 1.0.0.0
#   empaquetar.ps1 -Version 0.9.0.0 -Semilla     un paquete mínimo, que solo hace falta si la consola dice que no hay sitio
#                                                la primera vez (docs\INSTALL)
#
# La versión tiene que subir en cada paquete nuevo: la consola no cambia uno por otro que lleve la misma, ni una más baja.
# ⚠ El programa lleva dentro código del juego, sacado de tu ROM: el paquete es para tus consolas, y no se comparte. La ROM no va en
#   él: se sube aparte.
param(
    [Parameter(Mandatory)][ValidatePattern('^\d+\.\d+\.\d+\.\d+$')][string]$Version,
    # El certificado de firma: su asunto («CN=...») o su huella. Si solo tienes uno, no hace falta decirlo.
    [string]$Certificado,
    # El nombre con el que sale en la consola, si quieres otro
    [string]$Nombre = 'Mario Party 2',
    [switch]$Semilla
)
. (Join-Path $PSScriptRoot 'comun.ps1')
Confirm-Ruta $programa 'Falta el juego compilado: ejecuta antes compilar.ps1.'
Import-VisualStudio consola

# --- con qué se firma ------------------------------------------------------------------------------------------------
$mios = @(Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert | Where-Object { $_.HasPrivateKey -and $_.NotAfter -gt (Get-Date) })
if ($Certificado) { $mios = @($mios | Where-Object { $_.Subject -eq $Certificado -or $_.Thumbprint -eq $Certificado }) }
if ($mios.Count -eq 0) { throw 'No hay ningún certificado con el que firmar. La guía de instalación dice cómo se crea uno.' }
if ($mios.Count -gt 1) {
    $mios | ForEach-Object { Write-Host "   $($_.Subject)   $($_.Thumbprint)" }
    throw 'Hay varios certificados de firma: elige uno con -Certificado «CN=...» o con su huella.'
}
$cert = $mios[0]

# --- el montaje ------------------------------------------------------------------------------------------------------
$x = New-Object Xml.XmlDocument
$x.PreserveWhitespace = $true
$x.LoadXml([IO.File]::ReadAllText("$repo\package\Package.appxmanifest"))
$x.Package.Identity.Version = $Version
$x.Package.Identity.Publisher = $cert.Subject
$x.Package.Properties.DisplayName = $Nombre
$x.Package.Applications.Application.VisualElements.DisplayName = $Nombre
$archivo = "$($x.Package.Identity.Name)_${Version}_x64" + $(if ($Semilla) { '-semilla' })
$montaje = Join-Path $paquetes "montaje\$archivo"
if (Test-Path -LiteralPath $montaje) { Remove-Item -LiteralPath $montaje -Recurse -Force }      # nada de la vez anterior
New-Item -ItemType Directory -Force "$montaje\Mosaicos" | Out-Null

# Las imágenes: las tuyas, si las hay, y las que falten, dibujadas.
if (Test-Path -LiteralPath "$repo\package\Mosaicos") { Copy-Item -Path "$repo\package\Mosaicos\*.png" -Destination "$montaje\Mosaicos" -Force }
Invoke-Paso 'empaquetar-1-imagenes' { & (Join-Path $PSScriptRoot 'imagenes.ps1') -Paquete $montaje }
# Alrededor de la pantalla de carga, su mismo color: así no se nota dónde acaba la imagen.
$x.Package.Applications.Application.VisualElements.SplashScreen.BackgroundColor = [IO.File]::ReadAllText("$registros\color-de-la-carga.txt").Trim()
$x.Save("$montaje\AppxManifest.xml")

if ($Semilla) {
    Copy-Item -LiteralPath "$compilado\semilla.exe" -Destination "$montaje\MarioParty2.exe"
} else {
    Copy-Item -LiteralPath $programa -Destination $montaje
    foreach ($dll in 'SDL2.dll', 'libuwp.dll', 'dxcompiler.dll', 'dxil.dll') { Copy-Item -LiteralPath "$consola\x64\bin\$dll" -Destination $montaje }
    # Los menús, sus letras y sus dibujos, y la lista de mandos: todo, del autor del juego
    Copy-Item -LiteralPath "$juego\assets" -Destination $montaje -Recurse
    Copy-Item -LiteralPath "$juego\recompcontrollerdb.txt" -Destination $montaje
    Copy-Item -LiteralPath "$juego\LICENSE" -Destination "$montaje\LICENSE.txt"
}

# --- empaquetar y firmar ---------------------------------------------------------------------------------------------
$msix = Join-Path $paquetes "$archivo.msix"
Invoke-Paso 'empaquetar-2-paquete' { & makeappx pack /o /d $montaje /p $msix }
Invoke-Paso 'empaquetar-3-firma' { & signtool sign /fd SHA256 /sha1 $cert.Thumbprint $msix }
# Las bibliotecas de C++ de Microsoft, que el paquete pide aparte: vienen con Visual Studio.
$vclibs = Join-Path $env:ExtensionSdkDir 'Microsoft.VCLibs\14.0\Appx\Retail\x64\Microsoft.VCLibs.x64.14.00.appx'
Confirm-Ruta $vclibs 'Es la biblioteca que el paquete necesita, y tendría que venir con Visual Studio.'
Copy-Item -LiteralPath $vclibs -Destination $paquetes -Force
Write-Host ('listo: {0}  ({1:N1} MB), firmado por {2}' -f $msix, ((Get-Item -LiteralPath $msix).Length / 1MB), $cert.Subject) -ForegroundColor Green
Write-Host "       con lo que necesita al lado: $(Split-Path -Leaf $vclibs)" -ForegroundColor Green
