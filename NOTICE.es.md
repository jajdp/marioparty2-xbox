# Aviso

*(English: [NOTICE.md](NOTICE.md))*

## Sin afiliación

Proyecto de aficionados, no oficial y sin ánimo de lucro. **No está afiliado, respaldado ni relacionado con** Nintendo, Hudson Soft, Microsoft ni
los autores de los proyectos en los que se apoya. *Mario Party*, *Nintendo 64*, *Xbox* y los demás nombres y marcas son de sus respectivos dueños.
Aquí no se vende nada.

## Lo que este repositorio no distribuye

Ni ROM, ni nada sacado de una: ni su código pasado a C, ni sus dibujos, ni sus sonidos. Ni programa ni paquete compilados. Ni ninguna de las
bibliotecas que van en el paquete. Ni partidas guardadas. Ni imágenes para el paquete: las que se usan en las consolas llevan arte que no es
nuestro. Ni certificado de firma, ni la huella de ninguno. El `.gitignore` lo bloquea todo por extensión.

Los guiones descargan los demás proyectos de donde los publican sus autores, en tu PC, cuando los ejecutas. La ROM la pones tú, y nada de aquí la
busca en internet.

## Lo que sí contiene del trabajo de otras personas

Los parches necesitan las líneas de alrededor para encontrar su sitio, y algunas de las que añaden son esas mismas con un cambio:

| | Quitadas y alrededor | Añadidas | De quién es | Licencia |
|---|---|---|---|---|
| `patches/juego.patch` | 6 y 51, en 2 archivos | 30 | [Mario Party 2: Recompiled](https://github.com/n64hub/mario-party-2-recomp), de n64hub. Lo añadido es nuestro | GPL-3.0 |
| `patches/N64ModernRuntime.patch` | 0 y 18, en 2 archivos | 12 | [N64ModernRuntime](https://github.com/N64Recomp/N64ModernRuntime). Lo añadido sigue la versión de Daniel Worley | GPL-3.0 |
| `patches/RecompFrontend.patch` | 0 y 64, en 3 archivos | 138 | [RecompFrontend](https://github.com/N64Recomp/RecompFrontend). Lo añadido sigue la versión de Daniel Worley, menos las imágenes por segundo, que son nuestras | GPL-3.0 |
| `patches/rt64.patch` | 43 y 213, en 10 archivos | 171 | [RT64](https://github.com/rt64/rt64). Casi todo lo añadido es de Daniel Worley; el parche dice qué tres cosas son nuestras | MIT |
| `patches/plume.patch` | 2 y 45, en 1 archivo | 27 | [plume](https://github.com/renderbag/plume). Lo añadido es de Daniel Worley | MIT |
| `tools/construir.py` | — | 3 | Las opciones con las que se compilan las correcciones del juego, de su `Makefile` | GPL-3.0 |
| `LICENSE` | — | todas | El texto de la GPL-3.0, tal como lo publica la Free Software Foundation | — |

Lo demás es nuestro: `src/`, los guiones, el manifiesto y la documentación. Va bajo la misma licencia que el juego, la GPL-3.0.

La página de Mario Party 2: Recompiled dice que casi todo su código lo escribieron agentes de IA (Claude), dirigidos y probados por una persona. Lo
dicen sus autores, y se repite aquí porque quien siga esta receta va a compilar ese código.

## El paquete que compilas es tuyo, y solo tuyo

Lleva dentro código del juego, sacado de tu ROM, y piezas de muchas otras personas, cada una con su licencia; entre ellas, la letra de los menús,
*Chiaro*, que es © de Fontworks y viene con el código del juego. No se lo pases a nadie: quien lo quiera puede hacer el suyo con esta misma receta y
su propia ROM.

## Retirada

Escribe a **jajdpmail@gmail.com** y se retira. Sin discusión y sin demora.
