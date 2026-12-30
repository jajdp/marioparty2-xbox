# Mario Party 2 on Xbox — a UWP port

How to take [Mario Party 2: Recompiled](https://github.com/n64hub/mario-party-2-recomp) v0.2.4, which turns the Nintendo 64 game into a
program for the PC, and run it **on an Xbox Series X or Series S in Developer Mode**.

*(Español: [README.es.md](README.es.md))*

It is not an emulator. It is its authors' own program, built for the console, and it runs at 60 FPS.

**You need your own ROM of the game**, the US one. There is none here, and nothing about where to get it.

**To build it and install it: [docs/INSTALL.md](docs/INSTALL.md)**, from an empty folder to the game on the console.

## Which console it was tested on

**On an Xbox Series X and on an Xbox Series S**, both in Developer Mode, with keys sent from a PC. **Nobody has played it with a controller yet.**
What is tested and what is not, and with which package, is in [how it was checked](docs/HOW-IT-WORKS.md#how-it-was-checked).

If you play it, [say here how it went](https://github.com/jajdp/marioparty2-xbox/issues).

## What is here

| | |
|---|---|
| `tools/` | Four scripts that go from an empty folder to a signed package: they download, find your ROM, build and package, with everything at the exact version this was tested with. And the ones they use |
| `patches/` | What changes in the game and in its libraries, one patch for each. Every patch starts by saying what it does and whose it is |
| `src/` | The entry point for the console |
| `package/` | The manifest. There is nothing to edit |
| `docs/` | [The step by step](docs/INSTALL.md), [how it works](docs/HOW-IT-WORKS.md), [the exact versions](docs/DEPENDENCIES.md) and [the package's images](docs/ASSETS.md), in English and in Spanish |

## What is **not** here

No ROM, nothing taken out of one, no built program, no package, no artwork, no signing certificate, and none of the libraries that go in the
package: the scripts bring them from where their authors publish them. See [`NOTICE.md`](NOTICE.md).

## What you need first

| | |
|---|---|
| A PC | With Windows 10 or 11, Git, Python 3 and Visual Studio 2022. [INSTALL.md](docs/INSTALL.md) says which parts of it |
| Your ROM | *Mario Party 2*, the US one. The scripts tell it by what is in it |
| An Xbox | Series X or Series S, in Developer Mode |

## What had to be solved

This is what took the time. The recipe already takes care of all of it:

| | Symptom | Fix |
|---|---|---|
| 1 | The console only opens UWP apps, and the game is a Windows program | It is built as libraries, and an entry point of our own opens it, with SDL2 and Direct3D 12 |
| 2 | It closes before it has a window: `SDL not built with haptic (force feedback) support` | The console's SDL2 is built without haptics, and asking for them fails everything asked for with them, controllers included. They are not asked for |
| 3 | The game looks for the ROM in a folder that nobody can reach | Everything of yours goes to `LocalState`, which the console's portal shows |
| 4 | Black surfaces, from the opening on | The console's shader compiler has it the wrong way round about which side of each triangle is seen (`SV_IsFrontFace`) |
| 5 | A scene can stop the game for 200 seconds | Some textures ask for a huge shader. They are drawn with the ordinary one |
| 6 | Specks, dashes and a thin line at the seams of what is drawn | The antialiasing looks at two points of each pixel, and the second one was farther from the center than the console looks: at times nothing painted it. Now both fit |
| 7 | There is no way to see why it fails, nor to try it without somebody at the controller | It leaves what it does in text files, and it reads others: [switches for testing](docs/HOW-IT-WORKS.md#switches-for-testing) |
| 8 | The package does not fit, though there is room | The first installation goes through a small part of the console. A minimal package goes in first, and the real one after it, as an update |

[HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md) has the detail.

## The version of the game

It is **v0.2.4**, from 2026-11-01, the one that was tested on the consoles. Its authors publish new ones very often —they were at v0.2.129 on
2026-12-30—, and this recipe does not follow them: the changes in `patches/` are written over v0.2.4. [What they have fixed since
then](https://github.com/n64hub/mario-party-2-recomp/releases) is not here. Some of it shows: with the smooth motion it comes with, a part of a
character can flicker for an instant; when the turn changes, the curtain closes over the spaces and the characters, but not over the map; in the
minigames that do not fill the screen, the names and the scores spread over the black at the sides; and in *Shell Shocked*, the first of the four
views has a black block on its left.

## Credits and license

**Almost nothing of what makes this work is ours.** This repository is a recipe that puts together other people's work; without any one of
these pieces there would be no port.

| What it does | Who made it | License |
|---|---|---|
| **[Mario Party 2: Recompiled](https://github.com/n64hub/mario-party-2-recomp)**, **[mario-party-engine](https://github.com/n64hub/mario-party-engine)** and **[N64Recomp-browser](https://github.com/n64hub/N64Recomp-browser)** — the game, what it shares with the other *Mario Party*, and the changes it needs in the libraries below | **n64hub**: AmazingAlek, Fridolin86, clintosfan and contributors, with Claude | GPL-3.0 |
| **[The decompilation of the game](https://github.com/mariopartyrd/marioparty2)**, where the names of its functions come from | **Rainchus** and **Bl00D4NGEL** | it does not state one |
| **What it takes for the console**: [uwp-dep](https://github.com/worleydl/uwp-dep), with SDL2 and the rest already built, and their own versions of [RT64](https://github.com/worleydl/rt64-dev), [plume](https://github.com/worleydl/plume-uwp), [N64ModernRuntime](https://github.com/worleydl/N64ModernRuntime-dev) and [RecompFrontend](https://github.com/worleydl/RecompFrontend-dev), where nearly all that our patches change in them comes from | **Daniel Worley** | that of each project; libuwp's is zlib |
| **[N64Recomp](https://github.com/N64Recomp/N64Recomp)** — turns a ROM's code into C | **Wiseguy** and contributors | MIT |
| **[N64ModernRuntime](https://github.com/N64Recomp/N64ModernRuntime)** and **[RecompFrontend](https://github.com/N64Recomp/RecompFrontend)** — they stand in for the N64's own system, and bring the menus and the controllers | **Wiseguy** and contributors | GPL-3.0 |
| **[RT64](https://github.com/rt64/rt64)** and **[plume](https://github.com/renderbag/plume)** — they draw | **Dario** and contributors | MIT |
| **[RmlUi](https://github.com/mikke89/RmlUi)**, **[LunaSVG](https://github.com/sammycage/lunasvg)** and **[FreeType](https://freetype.org)** — the pages, the drawings and the letters of the menus | the **RmlUi team**; **Samuel Ugochukwu**; the **FreeType project** | MIT; MIT; FTL |
| **[SDL](https://github.com/libsdl-org/SDL)** — controllers, sound and window | **Sam Lantinga** and the SDL contributors | zlib |
| **[PromptFont](https://shinmera.com/promptfont/)** — the pictures of the buttons | **Yukari “Shinmera” Hafner** | OFL |
| **[Zig](https://ziglang.org)** — it brings the clang that compiles for the N64. It does not go in the package | the **Zig Software Foundation**, and the LLVM contributors | MIT, and LLVM's |

**The entry point for the console, the scripts and this documentation** are by **Recompilaciones**, under the same license as the game, the
[GPL-3.0](LICENSE).

None of these people made this version for the Xbox. If something fails on the console,
[say it here](https://github.com/jajdp/marioparty2-xbox/issues), and not to them.

*Mario Party* is © Nintendo / Hudson Soft. This project is not affiliated with them, nor with Microsoft, nor with the authors of the projects
above, and it distributes nothing that belongs to them: see [`NOTICE.md`](NOTICE.md). Rights holders can write to **jajdpmail@gmail.com**.
