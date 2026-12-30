# Dependencias

*(English: [DEPENDENCIES.md](DEPENDENCIES.md))*

## Lo que traen los guiones, y en qué versión

`preparar.ps1` trae el juego y sus bibliotecas en esos commits exactos, y comprueba Zig por su SHA-256.

| | Versión |
|---|---|
| [Mario Party 2: Recompiled](https://github.com/n64hub/mario-party-2-recomp), el juego | v0.2.4, commit `e73064b3`. GPL-3.0 |
| Sus bibliotecas, en los commits que dice el propio juego | [RT64](https://github.com/rt64/rt64) `5473732a`, que trae [plume](https://github.com/renderbag/plume) `d890ac89` · [N64ModernRuntime](https://github.com/N64Recomp/N64ModernRuntime) `cdf5abbd`, que trae [N64Recomp](https://github.com/N64Recomp/N64Recomp) `81213c18` · [RecompFrontend](https://github.com/N64Recomp/RecompFrontend) `b2c5c18d` · [mario-party-engine](https://github.com/n64hub/mario-party-engine) `d86a6924` |
| Los cambios que el juego necesita en esas bibliotecas, y que les pone él mismo | [N64Recomp-browser](https://github.com/n64hub/N64Recomp-browser) `889b6273`. Son para su versión para el navegador, y la de PC los lleva también |
| La decompilación del juego, por los nombres de sus funciones | [marioparty2](https://github.com/mariopartyrd/marioparty2) `020a95ae` |
| SDL2 2.28.5, dxcompiler, FreeType y libuwp, ya compilados para la consola | De [worleydl/uwp-dep](https://github.com/worleydl/uwp-dep), rama `rt64`, commit `ac41fe92`. Cada uno con su licencia, en su carpeta `lic`; `dxil.dll` es de Microsoft, con las condiciones de Microsoft |
| [Zig](https://ziglang.org), por el clang que lleva dentro. No va en el paquete | 0.14.1, con clang 19.1.7. SHA-256 `554f5378228923ffd558eac35e21af020c73789d87afeabf4bfd16f2e6feed2c` |

**Con otra versión del juego**, lo que puede no encajar es `patches/`. En la v0.2.8 encajan, cambiando solo el `$commit` de `tools/preparar.ps1`: ese
paquete también se hizo aquí, y corrió en una Xbox Series X el 2026-12-30. Las posteriores, aquí no las ha probado nadie. Sus autores publican
versiones nuevas muy a menudo, y esta receta se queda en la v0.2.4.

## Lo que pones tú

| | |
|---|---|
| Tu ROM | *Mario Party 2*, la de Estados Unidos, de 32 MB. SHA-1 `166eda1c05670d337e2c3f15a5db528ae1e5d6e3` |
| Visual Studio 2022 | Con **Desktop development with C++**, **C++ Clang Compiler for Windows** y **Universal Windows Platform tools**. De ahí salen el compilador, CMake y Ninja, las bibliotecas de la consola, y `makeappx` y `signtool` |
| Git | Cualquier versión reciente |
| Python | 3.10 o más nuevo. No se le instala nada |
| PowerShell | La **5.1** que trae Windows. Las órdenes llevan `-ExecutionPolicy Bypass` porque un Windows recién puesto no ejecuta guiones |
| Una Xbox | Series X o Series S, en **modo desarrollador**, con un perfil iniciado |
