# The package's images

*(Español: [ASSETS.es.md](ASSETS.es.md))*

**There is nothing you have to do here.** The images that are missing are drawn when packaging: a die on a dark purple background. Those of the
consoles it has been tried on have art in them that is not ours, and that is why they are not here ([`../NOTICE.md`](../NOTICE.md)).

## Using your own

1. Make the folder `C:\mp2\marioparty2-xbox\package\Mosaicos` and copy your PNGs into it, with the names in the table. The ones you leave out
   are drawn.
2. Make the package again, step 6 of [INSTALL.md](INSTALL.md#6-the-package), with a **higher** `-Version`: with the same one, the
   console keeps the images it had.

| File | Size | What the console does with it |
|---|---|---|
| `Square150x150Logo.png` | 300×300 | **The tile you see** in My games & apps |
| `SplashScreen.png` | 1240×600 | **The loading screen**, for a couple of seconds. Then, black until the game's first picture |
| `Square44x44Logo.png` | 88×88 | The small icon, in the lists |
| `StoreLogo.png` | 100×100 | The package's logo |
| `Square71x71Logo.png`, `Square310x310Logo.png` and `Wide310x150Logo.png` | 142×142, 620×620 and 620×300 | The other sizes of the tile |

The first two are the ones that matter. It is easy to get this wrong:

- **Twice what the name says.** On a 4K TV the console shows them at that size, and one the size of its name would have to be stretched.
- **What surrounds the loading screen** takes the color that repeats most along the top edge of that image, so that the frame does not
  show. A picture with a plain background is the one that blends best.
- **No text inside the file.** A PNG that comes out of a screenshot program can carry a path or a computer's name, and it is odd to hand that
  over with a picture.

To go back to the plain ones, delete that folder. Git does not look at what you put in it, so updating this repository does not touch it.

The name it shows up with on the console can be changed too: `empaquetar.ps1 -Nombre 'Another name'`.
