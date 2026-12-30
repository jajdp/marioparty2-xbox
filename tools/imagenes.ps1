# Dibuja las imágenes que falten en el paquete: los mosaicos y la pantalla de carga. Las que ya estén se quedan como están. No se
# ejecuta solo: lo llama empaquetar.ps1.
param([Parameter(Mandatory)][string]$Paquete)
. (Join-Path $PSScriptRoot 'comun.ps1')
Add-Type -AssemblyName System.Drawing
$fondo  = [Drawing.Color]::FromArgb(92, 40, 96)
$blanco = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(250, 248, 240))
$negro  = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(32, 32, 40))

# Al doble de lo que dice su nombre: en un televisor de 4K, la consola las enseña a ese tamaño.
$tamanos = [ordered]@{
    'StoreLogo.png' = 100, 100; 'Square44x44Logo.png' = 88, 88; 'Square71x71Logo.png' = 142, 142
    'Square150x150Logo.png' = 300, 300; 'Square310x310Logo.png' = 620, 620; 'Wide310x150Logo.png' = 620, 300
    'SplashScreen.png' = 1240, 600
}
foreach ($cual in $tamanos.Keys) {
    $ruta = "$Paquete\Mosaicos\$cual"
    if (Test-Path -LiteralPath $ruta) { "ya estaba: $ruta"; continue }
    $ancho, $alto = $tamanos[$cual]
    $imagen = New-Object Drawing.Bitmap $ancho, $alto
    $lapiz = [Drawing.Graphics]::FromImage($imagen)
    $lapiz.SmoothingMode = 'AntiAlias'
    $lapiz.Clear($fondo)
    # Un dado con el dos, un poco girado
    $lado = [single]([Math]::Min($ancho, $alto) * 0.56)
    $lapiz.TranslateTransform([single]($ancho / 2), [single]($alto / 2))
    $lapiz.RotateTransform(-14)
    $esquina = [single]($lado * 0.36); $medio = [single](-$lado / 2); $otra = [single]($lado / 2 - $esquina)
    $cara = New-Object Drawing.Drawing2D.GraphicsPath
    $cara.AddArc($medio, $medio, $esquina, $esquina, 180, 90)
    $cara.AddArc($otra, $medio, $esquina, $esquina, 270, 90)
    $cara.AddArc($otra, $otra, $esquina, $esquina, 0, 90)
    $cara.AddArc($medio, $otra, $esquina, $esquina, 90, 90)
    $cara.CloseFigure()
    $lapiz.FillPath($blanco, $cara)
    $punto = [single]($lado * 0.19)
    foreach ($p in @(-1, 1), @(1, -1)) {
        $lapiz.FillEllipse($negro, [single]($p[0] * $lado * 0.26 - $punto / 2), [single]($p[1] * $lado * 0.26 - $punto / 2), $punto, $punto)
    }
    $lapiz.Dispose()
    $imagen.Save($ruta, [Drawing.Imaging.ImageFormat]::Png)
    $cara, $imagen | ForEach-Object { $_.Dispose() }
    "dibujada: $ruta"
}

# El color que más se repite en el borde de arriba de la pantalla de carga: empaquetar.ps1 lo pone alrededor.
$carga = [Drawing.Bitmap]::FromFile("$Paquete\Mosaicos\SplashScreen.png")
$borde = foreach ($i in 0..($carga.Width - 1)) { $punto = $carga.GetPixel($i, 0); '#{0:X2}{1:X2}{2:X2}' -f $punto.R, $punto.G, $punto.B }
$carga.Dispose()
$color = ($borde | Group-Object | Sort-Object Count -Descending | Select-Object -First 1).Name
Set-Content -LiteralPath "$registros\color-de-la-carga.txt" -Value $color -Encoding ascii -NoNewline
"alrededor de la pantalla de carga: $color"
