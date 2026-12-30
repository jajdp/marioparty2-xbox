# Building and installing it

*(Español: [INSTALL.es.md](INSTALL.es.md))*

From an empty folder to the game on the console. It was followed that way, with the commands on this page, before publishing it. On a fast PC it took
a quarter of an hour, nearly all of it downloads: some 350 MB.

## 1. What you need

| | |
|---|---|
| **Your ROM** | *Mario Party 2*, **the US one**. There is none here, and nothing about where to get it |
| **Windows** | 10 or 11, 64-bit, and some 2 GB free on the drive you build on |
| **[Git](https://git-scm.com/downloads/win)** | Any recent version |
| **[Python](https://www.python.org/downloads/windows/)** | 3.10 or newer |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Community is enough, and free. In its installer: the **Desktop development with C++** workload, and under **Individual components**, **C++ Clang Compiler for Windows** and **Universal Windows Platform tools** (`Microsoft.VisualStudio.ComponentGroup.UWP.Support`), which its search box finds by name |

If something is missing, the scripts stop at once and say what. What they say is in Spanish.

**All the commands on this page go in the same place:**

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From the folder made for this, `C:\mp2`.

## 2. Downloading everything

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. These lines make the folder, `C:\mp2`, and go into it.

```powershell
mkdir C:\mp2
cd C:\mp2
git clone https://github.com/jajdp/marioparty2-xbox
powershell -ExecutionPolicy Bypass -File marioparty2-xbox\tools\preparar.ps1
```

The folder can be another one, as long as its path is **very short** and **has no spaces**: there are very deep folders inside.

`preparar.ps1` brings the game's code and that of its libraries, and puts the changes on them: first the ones the game itself brings for them and
then ours. It also brings SDL2 and the rest already built for the console, and Zig, because there is a clang inside it that can make N64 code.

**It went well if** it ends with a green line, `todo listo en C:\mp2`. If it is cut short, run it again: what is already there
stays as it is.

## 3. Your ROM

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\mp2` (type `cd C:\mp2` first). Change `D:\ROMS` to the folder where you have it.

```powershell
powershell -ExecutionPolicy Bypass -File marioparty2-xbox\tools\roms.ps1 -Carpeta 'D:\ROMS'
```

It also looks in the folders inside and in the `.zip` files, and tells it by what is in it: it makes no difference what it is called, or
whether it is a `.z64`, a `.n64` or a `.v64`. It copies it to `C:\mp2\para-la-consola`; yours is not touched.

**It went well if** it says `Mario Party 2 (USA)` and where it found it. If it says `FALTA`, yours is not the US one, or it has been altered.

## 4. Building the game

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\mp2` (type `cd C:\mp2` first).

```powershell
powershell -ExecutionPolicy Bypass -File marioparty2-xbox\tools\compilar.ps1
```

It turns the ROM's code into C, and compiles it with that of the game and its libraries: some three minutes on a PC with many cores, and quite
a bit longer on a modest one.

**It went well if** the last line starts with `listo: C:\mp2\compilado\MarioParty2.exe`.

## 5. The certificate

A console only installs signed packages, and the signature is yours. **Once and never again**, make a certificate:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From any folder.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

It stays in your Windows user, and the console does not need a copy. If you already made one for another game, the same one will do.

## 6. The package

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\mp2` (type `cd C:\mp2` first).

```powershell
powershell -ExecutionPolicy Bypass -File marioparty2-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**It went well if** it ends with `listo: C:\mp2\paquetes\MarioParty2Recompiled_1.0.0.0_x64.msix`. Next to it it leaves
`Microsoft.VCLibs.x64.14.00.appx`, Microsoft's C++ libraries, which the console asks for. If you already had other certificates of
yours, it stops and lists them: choose one with `-Certificado 'CN=My Xbox packages'`.

⚠ The program has code of the game inside, taken from your ROM: the package is for your consoles, not to be shared.

The package comes out with plain images, a die on a dark purple background. To use your own, see [ASSETS.md](ASSETS.md).

## 7. Installing it

The console has to be in **Developer Mode** ([how to turn it on](https://learn.microsoft.com/en-us/windows/uwp/xbox-apps/devkit-activation)),
**with a profile signed in** and its portal on: in **Dev Home**, on the **Home** tab, **Remote Access Settings**, tick
**Enable Xbox Device Portal** and set a user name and a password. Dev Home itself shows the address there.

1. On the PC, open that address in a browser: `https://`, the console's numbers and `:11443` at the end. The browser warns that the
   site is not trusted, because the certificate is the console's own: go on, and type that user name and that password.
2. On **Home**, under **My games & apps**, press **Add**.
3. Choose `C:\mp2\paquetes\MarioParty2Recompiled_1.0.0.0_x64.msix` and press **Next**.
4. As a dependency, choose `C:\mp2\paquetes\Microsoft.VCLibs.x64.14.00.appx`, and press **Start**.

**It went well if** **Mario Party 2** shows up in that list. If the console says there is no room, see
[that section](#if-the-console-says-there-is-no-room).

**The ROM goes separately**, and is uploaded only once:

1. Open the game on the console. It has no ROM yet, and the first choice on its page is **Load ROM**. Go down to **Exit** and press **A**. ⚠ That
   first time is what creates its folder: until then the portal does not show it, and uploading fails.
2. In the portal, **File explorer** → **LocalAppData** → the folder that starts with `MarioParty2Recompiled` → `LocalState`. Upload there the file in
   `C:\mp2\para-la-consola` as it is, without changing its name and not inside a `.zip`.
3. Open the game again.

**It went well if** where it said **Load ROM** it now says **Start Game**.

## 8. Playing

The first page has five choices: **Start Game**, **Controls**, **Settings**, **Mods** and **Exit**. With **Start Game** the game starts just
as on the Nintendo 64, in English.

- **A party is not saved unless you ask for it.** On your turn, with the dice block over your head: **Menu**, then **A**, and **Save Settings**. It
  comes at **Don't Save**; **Save after Every Turn** saves at the end of each one, and **Save after This Turn**, only at the end of this one. The next
  time, Toad says there is a saved party, on which board and in which turn. With **Yes** it goes on from the start of that turn.
- **Leaving with the Xbox button** stops the game. To go on where it was, press that button again and choose the game there: tried after ten minutes.
  **Opening another game closes it**, and then it starts again from the first page: what was not saved is lost.
- **Up to four controllers.** Each one is a player, in the order they were turned on. To change it, **Controls** → **Assign players**.
- **How many frames per second** it is running at: press the right stick in.
- **The antialiasing** comes at **2X**. It is in **Settings** → **Graphics** → **MS Anti-Aliasing**, and **Apply** puts the change in.

The minigames say which N64 button to press. These are the ones it comes with, and they are changed in **Controls**:

| On the N64 | Xbox controller | USB keyboard |
|---|---|---|
| Stick | Left stick | `W` `A` `S` `D` |
| **A** | **A** | `Space` |
| **B** | **X** | Left `Shift` |
| **Z** | **LT** | `Q` |
| **R** | **RT** | `R` |
| **L** | **LB** | `E` |
| **Start** | **Menu** | `Enter` |
| **C** buttons | Right stick. Also: **Y**, C left; **B**, C right; **RB**, C down; and the right stick pressed, C up | The arrows |
| D-pad | D-pad | `I` `J` `K` `L` |
| The settings, in the middle of a game | **View** | `Esc` |

In the menus of the settings, **A** chooses and **X** goes back.

## 9. Updating it or removing it

**A new package**, with other images or because this recipe has changed: `git -C marioparty2-xbox pull`, and then steps 2 (only its
last line), 4 and 6 again, raising the version every time: the console does not take a different package with the same number, nor a lower
one. Close the game and install it on top, as in step 7: the ROM, the saved games and the settings stay.

**Removing it from the console**: in Dev Home, on the game, the **View** button and **Uninstall**. ⚠ It takes **your saved games** and the ROM
with it: they are in `LocalState`, and the portal's **File explorer** lets you download them first, file by file.

**From the PC**: delete `C:\mp2`. And the certificate, if you do not want it for anything else: in `certmgr.msc`, under **Personal**,
and the copy that Windows leaves in **Intermediate Certification Authorities**.

## If the console says there is no room

The first installation of a program goes through a part of the console of only 5 GB, shared by everything you install. If it is almost
full it answers `There is not enough space on the disk` (`0x80070070`), though there is plenty of room everywhere else. Updates go
somewhere else. So a minimal package is installed first, the **seed**, and then the real one, which is already an update:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\mp2` (type `cd C:\mp2` first).

```powershell
powershell -ExecutionPolicy Bypass -File marioparty2-xbox\tools\empaquetar.ps1 -Version 0.9.0.0 -Semilla
```

Install `C:\mp2\paquetes\MarioParty2Recompiled_0.9.0.0_x64-semilla.msix` as in step 7, do not open it, and repeat step 7 with the real
package.

## When something goes wrong

| What you see | What it is |
|---|---|
| `A Visual Studio 2022 le falta: …` | That component is not installed: add it with the Visual Studio installer |
| `Falta Python 3.10 o más nuevo` | There is no Python, or it is old. A new Windows comes with a `python` that only opens the Store: that one will not do |
| `La carpeta … lleva espacios`, or `La ruta … es larga` | Use another folder, such as `C:\mp2` |
| A step whose name starts with `preparar-` fails | There is no connection, or it was cut. Run it again |
| `… no es el archivo que se esperaba` | The download arrived damaged: move that file out of `descargas\` and run `preparar.ps1` again |
| `FALTA Mario Party 2 (USA)` | The ROM is not in the folder, or it is from another region, or it has been altered |
| The console rejects the package, or installs it and it is still the old one | The version did not go up: step 6 with a higher `-Version` |
| The game is installed, and opening it does nothing | No profile is signed in on the console: it happens after every restart |
| There is no `LocalState` in the portal, or uploading the ROM fails | The game has not been opened yet: its folder does not exist until then. The end of step 7 |
| It says **Load ROM** instead of **Start Game** | The ROM is not in `LocalState`, or its name was changed: the end of step 7 |
