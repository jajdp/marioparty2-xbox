# Compilarlo e instalarlo

*(English: [INSTALL.md](INSTALL.md))*

De una carpeta vacía al juego en la consola. Se siguió así, con las órdenes de esta página, antes de publicarla. En un PC rápido fue un cuarto de
hora, casi todo de descargas: son unos 350 MB.

## 1. Lo que hace falta

| | |
|---|---|
| **Tu ROM** | *Mario Party 2*, **la de Estados Unidos**. Aquí no hay ninguna, ni se dice de dónde sacarla |
| **Windows** | 10 u 11, de 64 bits, y unos 2 GB libres en la unidad donde se compila |
| **[Git](https://git-scm.com/downloads/win)** | Cualquier versión reciente |
| **[Python](https://www.python.org/downloads/windows/)** | 3.10 o más nuevo |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Basta el Community, que es gratis. En su instalador: la carga de trabajo **Desarrollo para el escritorio con C++** (*Desktop development with C++*) y, en **Componentes individuales**, **C++ Clang Compiler for Windows** y **Universal Windows Platform tools** (`Microsoft.VisualStudio.ComponentGroup.UWP.Support`), que su buscador encuentra por el nombre |

Si falta algo, los guiones se paran enseguida y dicen qué.

**Todas las órdenes de esta página van en el mismo sitio:**

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde la carpeta que se crea para esto, `C:\mp2`.

## 2. Bajarlo todo

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Estas líneas crean la carpeta, `C:\mp2`, y entran en ella.

```powershell
mkdir C:\mp2
cd C:\mp2
git clone https://github.com/jajdp/marioparty2-xbox
powershell -ExecutionPolicy Bypass -File marioparty2-xbox\tools\preparar.ps1
```

La carpeta puede ser otra, siempre que su ruta sea **muy corta** y **no lleve espacios**: dentro hay carpetas muy hondas.

`preparar.ps1` trae el código del juego y el de sus bibliotecas, y les pone los cambios: primero los que trae para ellas el propio juego y después
los nuestros. Trae también SDL2 y lo demás ya compilado para la consola, y Zig, porque dentro lleva un clang que sabe hacer código de N64.

**Ha ido bien si** termina con una línea verde, `todo listo en C:\mp2`. Si se corta a medias, vuelve a ejecutarlo: lo que ya está se
queda como está.

## 3. Tu ROM

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\mp2` (escribe antes `cd C:\mp2`). Cambia `D:\ROMS` por la carpeta donde la tengas.

```powershell
powershell -ExecutionPolicy Bypass -File marioparty2-xbox\tools\roms.ps1 -Carpeta 'D:\ROMS'
```

La busca también en las carpetas de dentro y en los `.zip`, y la reconoce por su contenido: da igual cómo se llame, y si es `.z64`, `.n64`
o `.v64`. La copia en `C:\mp2\para-la-consola`; la tuya no se toca.

**Ha ido bien si** dice `Mario Party 2 (USA)` y dónde la ha encontrado. Si dice `FALTA`, la tuya no es la de Estados Unidos, o está retocada.

## 4. Compilar el juego

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\mp2` (escribe antes `cd C:\mp2`).

```powershell
powershell -ExecutionPolicy Bypass -File marioparty2-xbox\tools\compilar.ps1
```

Pasa a C el código de la ROM, y lo compila con el del juego y sus bibliotecas: unos tres minutos en un PC de muchos núcleos, y bastante más en
uno modesto.

**Ha ido bien si** la última línea empieza por `listo: C:\mp2\compilado\MarioParty2.exe`.

## 5. El certificado

Una consola solo instala paquetes firmados, y la firma es tuya. **Una vez y nunca más**, crea un certificado:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde cualquier carpeta.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

Se queda en tu usuario de Windows, y la consola no necesita una copia. Si ya hiciste uno para otro juego, vale el mismo.

## 6. El paquete

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\mp2` (escribe antes `cd C:\mp2`).

```powershell
powershell -ExecutionPolicy Bypass -File marioparty2-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**Ha ido bien si** termina con `listo: C:\mp2\paquetes\MarioParty2Recompiled_1.0.0.0_x64.msix`. Al lado deja
`Microsoft.VCLibs.x64.14.00.appx`, las bibliotecas de C++ de Microsoft, que la consola pide. Si ya tenías otros certificados tuyos,
se para y los enumera: elige uno con `-Certificado 'CN=My Xbox packages'`.

⚠ El programa lleva dentro código del juego, sacado de tu ROM: el paquete es para tus consolas, no para compartirlo.

El paquete sale con unas imágenes sencillas, un dado sobre un fondo morado oscuro. Para poner las tuyas, mira [ASSETS.es.md](ASSETS.es.md).

## 7. Instalarlo

La consola tiene que estar en **modo desarrollador** ([cómo se activa](https://learn.microsoft.com/es-es/windows/uwp/xbox-apps/devkit-activation)),
**con un perfil iniciado** y con su portal encendido: en **Dev Home**, pestaña **Home**, **Remote Access Settings**, marca
**Enable Xbox Device Portal** y pon un usuario y una contraseña. La dirección la enseña ahí el propio Dev Home.

1. En el PC, abre esa dirección en un navegador: `https://`, los números de la consola y `:11443` al final. El navegador avisa de
   que el sitio no es de confianza, porque el certificado es de la propia consola: sigue adelante y escribe ese usuario y esa
   contraseña.
2. En **Home**, dentro de **My games & apps**, pulsa **Add**.
3. Elige `C:\mp2\paquetes\MarioParty2Recompiled_1.0.0.0_x64.msix` y pulsa **Next**.
4. Como dependencia, elige `C:\mp2\paquetes\Microsoft.VCLibs.x64.14.00.appx`, y pulsa **Start**.

**Ha ido bien si** **Mario Party 2** aparece en esa lista. Si la consola dice que no hay sitio, mira
[ese apartado](#si-la-consola-dice-que-no-hay-sitio).

**La ROM va aparte**, y se sube una sola vez:

1. Abre el juego en la consola. Todavía no tiene ROM, y la primera opción de su página es **Load ROM**. Baja hasta **Exit** y pulsa **A**. ⚠ Esa
   primera vez es la que crea su carpeta: hasta entonces el portal no la enseña, y subir algo falla.
2. En el portal, **File explorer** → **LocalAppData** → la carpeta que empieza por `MarioParty2Recompiled` → `LocalState`. Sube ahí el archivo de
   `C:\mp2\para-la-consola` tal cual, sin cambiarle el nombre ni meterlo en un `.zip`.
3. Abre el juego otra vez.

**Ha ido bien si** donde decía **Load ROM** ahora dice **Start Game**.

## 8. Jugar

La primera página tiene cinco opciones: **Start Game**, **Controls**, **Settings**, **Mods** y **Exit**. Con **Start Game** el juego empieza igual que
en la Nintendo 64, en inglés.

- **La partida no se guarda si no se lo pides.** En tu turno, con el dado sobre la cabeza: **Menú**, después **A**, y **Save Settings**. Viene en
  **Don't Save**; **Save after Every Turn** guarda al acabar cada turno, y **Save after This Turn**, solo al acabar este. La próxima vez, Toad dice
  que hay una partida guardada, en qué tablero y en qué turno. Con **Yes** sigue desde el principio de ese turno.
- **Salir con el botón Xbox** detiene el juego. Para seguir donde estaba, pulsa otra vez ese botón y elige ahí el juego: probado a los diez minutos.
  **Abrir otro juego lo cierra**, y entonces empieza otra vez por la primera página: lo que no se haya guardado se pierde.
- **Hasta cuatro mandos.** Cada uno es un jugador, en el orden en que se encienden. Para cambiarlo, **Controls** → **Assign players**.
- **A cuántas imágenes por segundo** va: pulsa la palanca derecha.
- **El suavizado de bordes** viene a **2X**. Está en **Settings** → **Graphics** → **MS Anti-Aliasing**, y **Apply** pone el cambio.

Los minijuegos dicen qué botón de la N64 hay que pulsar. De fábrica son estos, y se cambian en **Controls**:

| En la N64 | Mando de Xbox | Teclado USB |
|---|---|---|
| Palanca | Palanca izquierda | `W` `A` `S` `D` |
| **A** | **A** | `Espacio` |
| **B** | **X** | `Mayús` izquierda |
| **Z** | **LT** | `Q` |
| **R** | **RT** | `R` |
| **L** | **LB** | `E` |
| **Start** | **Menú** | `Enter` |
| Botones **C** | Palanca derecha. También: **Y**, C izquierda; **B**, C derecha; **RB**, C abajo; y la palanca derecha pulsada, C arriba | Las flechas |
| Cruceta | Cruceta | `I` `J` `K` `L` |
| Los ajustes, en mitad de una partida | **Vista** | `Esc` |

En los menús de los ajustes, **A** elige y **X** vuelve atrás.

## 9. Actualizarlo o quitarlo

**Un paquete nuevo**, con otras imágenes o porque esta receta ha cambiado: `git -C marioparty2-xbox pull`, y después otra vez los
pasos 2 (solo su última línea), 4 y 6, subiendo la versión cada vez: la consola no admite un paquete distinto con el mismo número, ni uno
más bajo. Cierra el juego e instálalo encima, como en el paso 7: la ROM, las partidas y los ajustes se quedan.

**Quitarlo de la consola**: en Dev Home, sobre el juego, el botón **Ver** y **Uninstall**. ⚠ Se lleva **tus partidas** y la ROM: están en
`LocalState`, y el **File explorer** del portal deja bajarlas antes, archivo por archivo.

**Del PC**: borra `C:\mp2`. Y el certificado, si no lo quieres para nada más: en `certmgr.msc`, dentro de **Personal**, y la copia que
Windows deja en **Entidades de certificación intermedias**.

## Si la consola dice que no hay sitio

La primera instalación de un programa pasa por una zona de la consola de solo 5 GB, que comparten todos los que instales. Si está casi
llena contesta `There is not enough space on the disk` (`0x80070070`), aunque quede sitio de sobra en el resto. Las actualizaciones
van a otro lado. Así que se instala primero un paquete mínimo, la **semilla**, y después el de verdad, que ya es una actualización:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\mp2` (escribe antes `cd C:\mp2`).

```powershell
powershell -ExecutionPolicy Bypass -File marioparty2-xbox\tools\empaquetar.ps1 -Version 0.9.0.0 -Semilla
```

Instala `C:\mp2\paquetes\MarioParty2Recompiled_0.9.0.0_x64-semilla.msix` como en el paso 7, no lo abras, y repite el paso 7 con el paquete
de verdad.

## Cuando algo sale mal

| Lo que ves | Lo que es |
|---|---|
| `A Visual Studio 2022 le falta: …` | Ese componente no está instalado: añádelo con el instalador de Visual Studio |
| `Falta Python 3.10 o más nuevo` | No hay Python, o es viejo. Un Windows nuevo trae un `python` que solo abre la Tienda: ese no vale |
| `La carpeta … lleva espacios`, o `La ruta … es larga` | Usa otra carpeta, como `C:\mp2` |
| Falla un paso que empieza por `preparar-` | No hay conexión, o se ha cortado. Vuelve a ejecutarlo |
| `… no es el archivo que se esperaba` | La descarga llegó mal: aparta ese archivo de `descargas\` y vuelve a ejecutar `preparar.ps1` |
| `FALTA Mario Party 2 (USA)` | La ROM no está en la carpeta, o es de otra región, o está retocada |
| La consola rechaza el paquete, o lo instala y sigue siendo el de antes | La versión no ha subido: el paso 6 con un `-Version` más alto |
| El juego está instalado, y al abrirlo no hace nada | No hay ningún perfil iniciado en la consola: pasa después de cada reinicio |
| En el portal no está `LocalState`, o falla al subir la ROM | El juego aún no se ha abierto: su carpeta no existe hasta entonces. El final del paso 7 |
| Dice **Load ROM** en lugar de **Start Game** | La ROM no está en `LocalState`, o se cambió su nombre: el final del paso 7 |
