# How it works

*(Español: [HOW-IT-WORKS.es.md](HOW-IT-WORKS.es.md))*

## The way, script by script

| Script | What it does |
|---|---|
| `preparar.ps1` | Brings the game's code and that of its libraries, each at its commit, and puts the patches on them: first the ones the game itself brings for them and then those in `patches/`. It also downloads what already comes built for the console, and Zig |
| `roms.ps1` | Tells your ROM by what is in it and leaves it with the name the game looks for |
| `compilar.ps1` | Turns the ROM's code into C and compiles it (`construir.py`): first the game and its libraries, and then the program for the console, with the entry point in `src/main.cpp` |
| `empaquetar.ps1` | Puts together the program, the libraries and the menus, with your certificate's name and the version in the manifest; draws the images that are missing (`imagenes.ps1`), and packages and signs. The ROM does not go in |

What they share is in `comun.ps1`: where each thing goes, how Visual Studio and Python are found, and how each step leaves its log.

## The pieces

A **recompilation** turns the machine code of a ROM into C, function by function, and compiles it like any other program. The boards, the drawings
and the music are still read from the ROM as you play.

That is why it is needed twice: on the PC, to build, and on the console, to play.

| Piece | What it does |
|---|---|
| **N64Recomp** | Turns the ROM's code into C |
| **N64ModernRuntime** | Does what the N64's system did: threads, timing, sound and saves |
| **mario-party-engine** | What the *Mario Party* recompilations share, such as the way the game goes from one of its small programs to another |
| **RT64**, with **plume** | Draws what the ROM says to draw, with Direct3D 12 |
| **RecompFrontend**, with **RmlUi** | The menus, the settings and the controllers |
| **SDL2** and **libuwp** | The console's window, controller and sound |

The rest is what a Windows program takes for granted and the console does not do:

| The game expects | On the console | What is done |
|---|---|---|
| The `main()` to be its own | It belongs to the system | Its own changes name, and it is called from `src/main.cpp` |
| To read and write next to the program | That folder is read-only, and the other one it would use cannot be seen from outside | The ROM, the settings and the saves go to `LocalState`, which the portal shows |
| To pick the ROM with the Windows file window | There is none | The console's own picker, and the ROM chosen is copied to `LocalState` |
| To turn SDL2 on all at once | The console's is built without haptics, and when asked for them it turns nothing on: the game closed with `SDL not built with haptic (force feedback) support` | Its parts, one by one, and not that one |
| 4 GB of addresses for the N64's memory | That is nearly all a game has | 512 MB, which is more than enough |
| Nobody to mind if it waits | The system takes for hung a program that does not see to its events | It sees to them while it waits |
| What it writes to be seen | There is nowhere | It goes to files: [What it leaves on the console](#what-it-leaves-on-the-console) |

The game goes in as libraries compiled for an ordinary Windows, with a macro, `_UWP`, that turns on the changes for the console. Only
`src/main.cpp` and the last step, the linking, are done with what the console allows, and there it shows if something is missing.

## The corrections go first

The game's authors write some functions of the original game again: for the wide screen, for example. Those are the **corrections**. They are
compiled for the N64's processor, turned into C like the rest of the ROM, and **they have the same names as the functions they replace**. On a PC the
linker swaps them because they go first. Here everything is a library, and from a library the linker only takes what it is missing: a function could
stay in its old version, with nothing to say so.

So that library goes first and whole (`/wholearchive`), and at the end `construir.py` looks in the linker's map to see that all 44 are in their new
version. If one is missing, it stops.

## The shaders

RT64 draws every new thing with a shader that is good for everything, while it compiles a tailor-made one on another thread. On the console three
things had to change:

- **The one that is good for everything did not get through the console's compiler.** Daniel Worley rewrote it for their version of RT64, and
  that is the one used here.
- **Black surfaces, from the opening on.** That shader throws away the sides of the triangles that are not seen, and on the console the value that
  tells them apart, `SV_IsFrontFace`, comes the other way round: it was throwing away the ones that are seen. Now it throws none away.
- **One scene could stop the game for 200 seconds.** A texture with several sizes (*mipmaps*) that repeat in different ways asks for a shader with
  every case in it, and that one takes minutes to compile. It was seen in another game with this same renderer. On the console the way of the first
  size is used for all of them, and the ordinary one is enough, which takes 0.3 s. All that changes is how the smaller sizes repeat.

## The antialiasing

To smooth the edges, RT64 looks at two points of each pixel, and it chooses where: both down and to the right of the center, at 2/16 and 6/16 of a
pixel, so that the flat drawings of the N64 fall where they should. The console lets them be chosen but, from what was measured, when it shares out
the triangles over the screen it only looks as far as its usual pattern goes, which is 4/16. If the second point was all that a triangle covered of a
piece of the screen, that point was left unpainted: specks and dashes at the seams, and in the opening a thin line across the sign.

The two points are now at 0/16 and 4/16, the same distance apart. Measured on an Xbox Series X, in the opening of the game's v0.2.4, with photos of the
same instants before and after:

| **MS Anti-Aliasing**, in **Settings** → **Graphics** | Loose dots in each photo, before → now | Photos with the line, before → now |
|---|---|---|
| **2X**, the one it comes with | 605 → 78 (101 pairs) | 36 → 0 |
| **4X** | 206 → 78 (100 pairs) | none |
| None | 85, against 79 with 2X as it is now (98 pairs) | none |

With no antialiasing there are as many as now: what is left belongs to the drawing. In v0.2.8 it is the same: 85, against 77 with 2X (84 pairs, on an
Xbox Series S). With **4X** the last point was only 1/16 too far, and it is fixed in the same way. One line of the drawing is not counted, the dark
edge above the stage.

## How it runs

Measured on 2026-12-30 at 1920×1080, with the 2X antialiasing it comes with:

| | Series X, opening | Series X, a party | Series S, opening | Series S, a party |
|---|---|---|---|---|
| Frames per second, every ten seconds | 33.5 in the first ten, while it gets its shaders ready; after that, 58.5 to 60.0 | 58.0 to 60.0 | 34.2 in the first ten, while it gets its shaders ready; after that, 57.8 to 60.0 | 58.4 to 60.0 |
| The frame that took the longest | 732 ms when starting; after 20 seconds, 24 ms | 165 ms | 274 ms when starting; after 20 seconds, 44 ms | 171 ms |
| Memory, at most, of the 5 GB the console gives | 1.5 GB | 1.6 GB | 1.5 GB | 1.7 GB |

In the parties the four players were the machine, on *Western Land*, minigames included: more than five minutes in a row on each console.

## What it leaves on the console

In `LocalState`, which the portal's **File explorer** shows:

| | |
|---|---|
| `marioparty2.n64.us.1.0.z64` | Your ROM |
| `saves\` | Your saved games |
| `general.json`, `graphics.json`, `sound.json` and `controls.json` | The settings |
| `mods\`, `mod_config\` and `mods.json` | The mods, if you add any |
| `arranque.txt` | The start, step by step, and the crashes, with the place in the code |
| `ritmo.txt` | Every 10 seconds, how many frames per second it was running at, how long the longest one took and how much memory it used |
| `salida.txt` and `errores.txt` | What the game writes for whoever programs it |

Of the last three lines there is also the one from the time before, which ends in `-anterior.txt`. The places that come up in `arranque.txt`
(`MarioParty2.exe+0x…`) are looked up in `compilado\MarioParty2.map`.

## Switches for testing

Three text files in `LocalState`. Without them, everything is the way it should be:

- `argumentos.txt`, with an option of the game on each line. `--boot` goes straight into the ROM, without the **Start Game** page.
- `entorno.txt`, with variables, one per line, like `NAME=value`.
- `fps.txt`, empty: the counter of frames per second is there from the start. Without it, press the right stick in, or **F3**.

## How it was checked

**The recipe.** The guide was followed from an empty folder, with the PowerShell that comes with Windows: it took 15 minutes and 32 seconds, of which
just under twelve went on the downloads and the patches. The only step not taken was the certificate's: it was signed with one we already had. The
package that came out is the one that was tested.

**The package**, on an Xbox Series S and on an Xbox Series X. On the Series X, installing it on a console without the game, the seed and the pages of the
settings were tried that same day with the package of version 1.1.0, which has v0.2.4:

| Test | Detail |
|---|---|
| Installing it | On a console without the game: until it is opened once there is no folder for the ROM, and uploading it fails; opened once, it says **Load ROM**; with the ROM in its place and opened again, **Start Game** |
| With the seed first | It went in, and the package on top of it |
| On top of another version | The package of version 1.1.0, with v0.2.4, and this one on top: the ROM, the settings and the saved game stayed |
| A party | The four players set to **COM**, more than six minutes in a row, with their minigames. `errores.txt` was left empty |
| Saving | Saved after every turn, the file changed when each one ended. Closed halfway through a turn and opened again, it offered that turn and went on from its start |
| Leaving with the Xbox button | Back after ten minutes on the Series S, and after one on the Series X, it went on where it was. When another game was opened, the console closed it |
| The first page and the settings | **Exit** closes the game, **Controls** now has the keyboard's keys too, and **Graphics** what the guide says of it |
| Removing it | Only this game went from the console's list |

The game was driven with keys sent from a PC, through the portal.

**Not tested on the console:** a real controller, the sound heard by a person, several players, choosing the ROM by hand and the mods. And nobody has
played a whole party from beginning to end.
