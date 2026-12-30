# Las imágenes del paquete

*(English: [ASSETS.md](ASSETS.md))*

**Aquí no tienes que hacer nada.** Las imágenes que falten se dibujan al empaquetar: un dado sobre un fondo morado oscuro. Las de las consolas en
las que se ha probado llevan arte que no es nuestro, y por eso no están aquí ([`../NOTICE.es.md`](../NOTICE.es.md)).

## Poner las tuyas

1. Crea la carpeta `C:\mp2\marioparty2-xbox\package\Mosaicos` y copia en ella tus PNG, con los nombres de la tabla. Las que no pongas se
   dibujan.
2. Haz otra vez el paquete, paso 6 de [INSTALL.es.md](INSTALL.es.md#6-el-paquete), con una `-Version` **más alta**: con la misma, la
   consola se queda con las imágenes de antes.

| Archivo | Tamaño | Qué hace la consola con él |
|---|---|---|
| `Square150x150Logo.png` | 300×300 | **El mosaico que ves** en Mis juegos y aplicaciones |
| `SplashScreen.png` | 1240×600 | **La pantalla de carga**, un par de segundos. Después, negro hasta la primera imagen del juego |
| `Square44x44Logo.png` | 88×88 | El icono pequeño, en las listas |
| `StoreLogo.png` | 100×100 | El logotipo del paquete |
| `Square71x71Logo.png`, `Square310x310Logo.png` y `Wide310x150Logo.png` | 142×142, 620×620 y 620×300 | Los otros tamaños del mosaico |

Las dos primeras son las que importan. Es fácil equivocarse en esto:

- **El doble de lo que dice el nombre.** En un televisor de 4K la consola las enseña a ese tamaño, y una del tamaño del nombre habría que
  estirarla.
- **Lo que rodea a la pantalla de carga** toma el color que más se repite en el borde de arriba de esa imagen, para que no se note el
  marco. Una imagen de fondo liso es la que mejor se funde.
- **Sin texto dentro del archivo.** Un PNG que sale de un programa de capturas puede llevar una ruta o el nombre de un equipo, y es raro
  entregar eso con una imagen.

Para volver a las sencillas, borra esa carpeta. Git no mira lo que pongas en ella, así que actualizar este repositorio no la toca.

El nombre con el que sale en la consola también se puede cambiar: `empaquetar.ps1 -Nombre 'Otro nombre'`.
