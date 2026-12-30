# Notice

*(Español: [NOTICE.es.md](NOTICE.es.md))*

## No affiliation

An unofficial, non-profit fan project. It is **not affiliated with, endorsed by or connected to** Nintendo, Hudson Soft, Microsoft or the
authors of the projects it relies on. *Mario Party*, *Nintendo 64*, *Xbox* and the other names and brands belong to their respective owners.
Nothing is sold here.

## What this repository does not distribute

No ROM, and nothing taken out of one: not its code turned into C, nor its pictures, nor its sounds. No built program or package. None of the
libraries that go in the package. No saved games. No images for the package: the ones used on the consoles have art in them that is not ours. No
signing certificate, nor the fingerprint of one. The `.gitignore` blocks it all by extension.

The scripts download the other projects from where their authors publish them, on your PC, when you run them. The ROM is yours to bring, and
nothing here looks for it on the internet.

## What it does contain of other people's work

The patches need the lines around a change to find its place, and some of the ones they add are those same lines with something changed:

| | Removed and around | Added | Whose it is | License |
|---|---|---|---|---|
| `patches/juego.patch` | 6 and 51, in 2 files | 30 | [Mario Party 2: Recompiled](https://github.com/n64hub/mario-party-2-recomp), by n64hub. What is added is ours | GPL-3.0 |
| `patches/N64ModernRuntime.patch` | 0 and 18, in 2 files | 12 | [N64ModernRuntime](https://github.com/N64Recomp/N64ModernRuntime). What is added follows Daniel Worley's version | GPL-3.0 |
| `patches/RecompFrontend.patch` | 0 and 64, in 3 files | 138 | [RecompFrontend](https://github.com/N64Recomp/RecompFrontend). What is added follows Daniel Worley's version, except for the frames per second, which are ours | GPL-3.0 |
| `patches/rt64.patch` | 43 and 213, in 10 files | 171 | [RT64](https://github.com/rt64/rt64). Nearly all that is added is Daniel Worley's; the patch says which three things are ours | MIT |
| `patches/plume.patch` | 2 and 45, in 1 file | 27 | [plume](https://github.com/renderbag/plume). What is added is Daniel Worley's | MIT |
| `tools/construir.py` | — | 3 | The options the game's corrections are compiled with, from its `Makefile` | GPL-3.0 |
| `LICENSE` | — | all | The text of the GPL-3.0, as the Free Software Foundation publishes it | — |

Everything else is ours: `src/`, the scripts, the manifest and the documentation. It is under the same license as the game, the GPL-3.0.

The page of Mario Party 2: Recompiled says that nearly all of its code was written by AI agents (Claude), directed and play-tested by a person.
That is its authors' own statement, repeated here because whoever follows this recipe is going to build that code.

## The package you build is yours, and only yours

It has code of the game inside, taken from your ROM, and pieces by many other people, each with its own license; among them, the letters of the
menus, *Chiaro*, which are © Fontworks and come with the game's code. Do not pass it on: whoever wants one can make their own with this same recipe
and their own ROM.

## Takedown

Write to **jajdpmail@gmail.com** and it is taken down. No argument and no delay.
