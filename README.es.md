# Mario Party 2 en Xbox — un port UWP

Cómo coger [Mario Party 2: Recompiled](https://github.com/n64hub/mario-party-2-recomp) v0.2.4, que convierte el juego de la Nintendo 64 en un
programa para PC, y ejecutarlo **en una Xbox Series X o Series S en modo desarrollador**.

*(English: [README.md](README.md))*

No es un emulador. Es el programa de sus autores, compilado para la consola, y va a 60 FPS.

**Hace falta tu ROM del juego**, la de Estados Unidos. Aquí no hay ninguna, ni se dice de dónde sacarla.

**Para compilarlo e instalarlo: [docs/INSTALL.es.md](docs/INSTALL.es.md)**, de una carpeta vacía al juego en la consola.

## En qué consola se probó

**En una Xbox Series X y en una Xbox Series S**, las dos en modo desarrollador, con teclas mandadas desde un PC. **Todavía no lo ha jugado nadie con
un mando.** Lo que está probado y lo que no, y con qué paquete, en [cómo se verificó](docs/HOW-IT-WORKS.es.md#cómo-se-verificó).

Si lo juegas, [di aquí cómo te ha ido](https://github.com/jajdp/marioparty2-xbox/issues).

## Qué hay aquí

| | |
|---|---|
| `tools/` | Cuatro guiones que van de una carpeta vacía a un paquete firmado: descargan, buscan tu ROM, compilan y empaquetan, con todo en la versión exacta con la que esto se probó. Y los que usan ellos |
| `patches/` | Lo que cambia en el juego y en sus bibliotecas, un parche para cada una. Cada parche empieza diciendo qué hace y de quién es |
| `src/` | La entrada para la consola |
| `package/` | El manifiesto. No hay nada que editar |
| `docs/` | [El paso a paso](docs/INSTALL.es.md), [cómo funciona](docs/HOW-IT-WORKS.es.md), [las versiones exactas](docs/DEPENDENCIES.es.md) y [las imágenes del paquete](docs/ASSETS.es.md), en inglés y en español |

## Qué **no** hay aquí

Ni ROM, ni nada sacado de una, ni programa compilado, ni paquete, ni arte, ni certificado de firma, ni ninguna de las bibliotecas que van en el
paquete: los guiones las traen de donde las publican sus autores. Mira [`NOTICE.es.md`](NOTICE.es.md).

## Lo que hace falta antes

| | |
|---|---|
| Un PC | Con Windows 10 u 11, Git, Python 3 y Visual Studio 2022. [INSTALL.es.md](docs/INSTALL.es.md) dice qué partes de él |
| Tu ROM | *Mario Party 2*, la de Estados Unidos. Los guiones la reconocen por su contenido |
| Una Xbox | Series X o Series S, en modo desarrollador |

## Lo que hubo que resolver

Esto es lo que costó tiempo. La receta ya se ocupa de todo:

| | Síntoma | Arreglo |
|---|---|---|
| 1 | La consola solo abre aplicaciones UWP, y el juego es un programa de Windows | Se compila como bibliotecas, y una entrada propia lo abre, con SDL2 y Direct3D 12 |
| 2 | Se cierra antes de tener ventana: `SDL not built with haptic (force feedback) support` | El SDL2 de la consola viene sin la parte de vibración (*haptic*), y al pedírsela falla todo lo que se le pide a la vez, también los mandos. No se le pide |
| 3 | El juego busca la ROM en una carpeta a la que nadie puede llegar | Todo lo tuyo va a `LocalState`, que enseña el portal de la consola |
| 4 | Superficies en negro, ya desde la apertura | El compilador de sombreadores de la consola da al revés qué cara de cada triángulo se ve (`SV_IsFrontFace`) |
| 5 | Una escena puede parar el juego 200 segundos | Unas texturas piden un sombreador enorme. Se dibujan con el normal |
| 6 | Motas, rayitas y una línea fina en las juntas de los dibujos | El suavizado de bordes mira dos puntos de cada píxel, y el segundo caía más lejos del centro de lo que mira la consola: a ratos no lo pintaba nadie. Ahora caben los dos |
| 7 | No hay forma de ver por qué falla, ni de probarlo sin alguien al mando | Deja escrito lo que hace en archivos de texto, y lee otros: [interruptores para hacer pruebas](docs/HOW-IT-WORKS.es.md#interruptores-para-hacer-pruebas) |
| 8 | El paquete no cabe, aunque hay sitio | La primera instalación pasa por una zona pequeña de la consola. Entra primero un paquete mínimo, y el de verdad después, como actualización |

[HOW-IT-WORKS.es.md](docs/HOW-IT-WORKS.es.md) tiene el detalle.

## La versión del juego

Es la **v0.2.4**, del 2026-11-01, la que se ha probado en las consolas. Sus autores publican versiones nuevas muy a menudo —el 2026-12-30 iban por la
v0.2.129—, y esta receta no las sigue: los cambios de `patches/` están escritos sobre la v0.2.4. [Lo que han arreglado desde
entonces](https://github.com/n64hub/mario-party-2-recomp/releases) no está aquí. Algo se nota: con el movimiento suave que trae de fábrica, una parte
de un personaje puede parpadear un instante; al cambiar de turno, la cortina se cierra sobre las casillas y los personajes, pero no sobre el mapa; en
los minijuegos que no llenan la pantalla, los nombres y los puntos se estiran sobre el negro de los lados; y en *Shell Shocked*, la primera de las
cuatro vistas tiene un bloque negro a la izquierda.

## Créditos y licencia

**Casi nada de lo que hace que esto funcione es nuestro.** Este repositorio es una receta que junta el trabajo de otras personas; sin
cualquiera de estas piezas no habría port.

| Qué hace | Quién lo hizo | Licencia |
|---|---|---|
| **[Mario Party 2: Recompiled](https://github.com/n64hub/mario-party-2-recomp)**, **[mario-party-engine](https://github.com/n64hub/mario-party-engine)** y **[N64Recomp-browser](https://github.com/n64hub/N64Recomp-browser)** — el juego, lo que comparte con los otros *Mario Party*, y los cambios que necesita en las bibliotecas de abajo | **n64hub**: AmazingAlek, Fridolin86, clintosfan y quienes han colaborado, con Claude | GPL-3.0 |
| **[La decompilación del juego](https://github.com/mariopartyrd/marioparty2)**, de donde salen los nombres de sus funciones | **Rainchus** y **Bl00D4NGEL** | no dice ninguna |
| **Lo que hace falta para la consola**: [uwp-dep](https://github.com/worleydl/uwp-dep), con SDL2 y lo demás ya compilado, y sus versiones de [RT64](https://github.com/worleydl/rt64-dev), [plume](https://github.com/worleydl/plume-uwp), [N64ModernRuntime](https://github.com/worleydl/N64ModernRuntime-dev) y [RecompFrontend](https://github.com/worleydl/RecompFrontend-dev), de donde sale casi todo lo que cambian nuestros parches en ellas | **Daniel Worley** | la de cada proyecto; la de libuwp, zlib |
| **[N64Recomp](https://github.com/N64Recomp/N64Recomp)** — pasa a C el código de una ROM | **Wiseguy** y quienes han colaborado | MIT |
| **[N64ModernRuntime](https://github.com/N64Recomp/N64ModernRuntime)** y **[RecompFrontend](https://github.com/N64Recomp/RecompFrontend)** — hacen de sistema de la N64, y ponen los menús y los mandos | **Wiseguy** y quienes han colaborado | GPL-3.0 |
| **[RT64](https://github.com/rt64/rt64)** y **[plume](https://github.com/renderbag/plume)** — dibujan | **Dario** y quienes han colaborado | MIT |
| **[RmlUi](https://github.com/mikke89/RmlUi)**, **[LunaSVG](https://github.com/sammycage/lunasvg)** y **[FreeType](https://freetype.org)** — las páginas, los dibujos y las letras de los menús | el **equipo de RmlUi**; **Samuel Ugochukwu**; el **proyecto FreeType** | MIT; MIT; FTL |
| **[SDL](https://github.com/libsdl-org/SDL)** — mandos, sonido y ventana | **Sam Lantinga** y los colaboradores de SDL | zlib |
| **[PromptFont](https://shinmera.com/promptfont/)** — los dibujos de los botones | **Yukari «Shinmera» Hafner** | OFL |
| **[Zig](https://ziglang.org)** — trae el clang que compila para la N64. No va en el paquete | la **Zig Software Foundation**, y los colaboradores de LLVM | MIT, y la de LLVM |

**La entrada para la consola, los guiones y esta documentación** son de **Recompilaciones**, bajo la misma licencia que el juego, la
[GPL-3.0](LICENSE).

Ninguna de estas personas hizo esta versión para la Xbox. Si algo falla en la consola,
[dilo aquí](https://github.com/jajdp/marioparty2-xbox/issues), y no a ellas.

*Mario Party* es © Nintendo / Hudson Soft. Este proyecto no está afiliado con ellos, ni con Microsoft, ni con los autores de los proyectos de
arriba, y no distribuye nada que les pertenezca: mira [`NOTICE.es.md`](NOTICE.es.md). Los titulares de derechos pueden escribir a
**jajdpmail@gmail.com**.
