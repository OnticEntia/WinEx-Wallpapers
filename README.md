# WinEx Wallpapers

The wallpapers for WinEx, a desktop layer for Windows 11. Each folder
here is one module: an animated background that WinEx draws behind your
windows.

Download WinEx from <https://onticentia.ai/dl/winex>.

WinEx fetches from this collection when you choose **Get modules** in its
Library, or run:

```powershell
winex --fetch
```

Nothing is fetched until you ask.

## What is in a module

A module is a folder of plain files:

- `module.txt`, a short manifest: the name, author, version, description
  and category, and any options you can change.
- one pixel shader (`.hlsl`), which draws the picture.
- optionally one picture (`.png`, `.jpg`, `.jpeg`, `.bmp` or `.webp`),
  named by `picture=` in the manifest, which the shader can draw from.
  No wallpaper here has one yet.

A module holds no program code. The shader runs on the graphics card,
where it can draw but cannot read files, use the network or touch other
programs. A background cannot go online. When WinEx fetches a module it
checks it before installing it, and installs only text, shader and
picture files.

A shader does run for every pixel on every frame, so a heavy one can slow
the desktop's frame rate.

## What being in this collection means

Every wallpaper here was checked by the owner of this repository before
it was published. Nobody else publishes here.

Anyone can host a collection of their own (see below). Collections hosted
elsewhere are not checked by the owner of this one. WinEx applies the
same rules to their modules, but whether to trust what they draw is for
you to judge.

## Licence

You may copy these wallpapers, change them, and make your own from them,
for any purpose. The only condition is credit in the code: keep the
copyright line from [LICENSE](LICENSE) in a comment in the files you
took, or beside them. No credit is needed anywhere else, such as in a
module's name or description. The full terms are the MIT licence in
[LICENSE](LICENSE).

That licence covers what is in this repository: the wallpapers. It does
not cover WinEx itself. The program is not open source, and all rights
in it are reserved.

## Writing a wallpaper

How a module is written, with everything a shader can use, is in
[MODULES.md](https://github.com/OnticEntia/WinEx-Widgets/blob/main/MODULES.md).

Start from a working one:

```powershell
winex --new-module background mything
```

That creates the module among your installed ones, in
`%APPDATA%\WinEx\modules\mything`, and prints the path of its shader.
The folder's name is the module's id: 1 to 40 characters from `a-z`,
`0-9`, `-` and `_`. Show it on the desktop and edit the shader; the
desktop follows each time you save.

```powershell
winex --effect mything
```

If the shader has a mistake, the previous picture stays and the
compiler's message is written to `%APPDATA%\WinEx\effect-error.txt`, with
line numbers that match your file.

To draw one frame to a file without touching the desktop, name the
module's id or its folder. The numbers are the width, the height and how
many seconds in:

```powershell
winex --render mything out.bmp 1920 1080 30
```

No picture is written if the shader does not compile.

## Hosting your own collection

A collection is a folder of module folders with an `index.txt` beside
them, like this repository.

1. Copy each module's folder into your collection's folder.
2. Put your own name in its manifest, as `author=`. WinEx uses the
   author to tell one publisher's module from another's: it never
   replaces an installed module with one of the same id by a different
   author.
3. Write the index, which also checks every module and refuses while one
   is broken:

   ```powershell
   winex --index D:\path\to\your\collection
   ```

4. Put the folder somewhere it can be read under a public `https://`
   address, such as a public repository. `index.txt` must sit directly
   under that address, with the module folders beside it.

Someone who wants your wallpapers fetches them by that address:

```powershell
winex --fetch https://example.com/your/collection
```

That installs the modules they are missing and updates the ones they
installed from an earlier version of yours.

## Working on this collection

Install one folder directly while you work on it:

```powershell
winex --install .\<id> --replace
```

Or fetch from your checkout as it is, index or not:

```powershell
winex --fetch D:\path\to\this\folder
```

Fetching replaces an installed module only when its `version` differs, so
use `--install --replace` to see a change you have not given a new
version yet.

To make **Get modules** and a plain `winex --fetch` read your checkout
too, point the setting at it:

```powershell
winex --set wallpapers_source "D:\path\to\this\folder"
```

When you are done, set it back to this collection's address:

```powershell
winex --set wallpapers_source https://raw.githubusercontent.com/OnticEntia/WinEx-Wallpapers/main
```

## Publishing a change

1. Put the module's folder here. Its manifest says `kind=background`.
2. When you change a module that is already here, raise its `version`.
   WinEx only fetches a module again when its version has changed.
3. Write the index whenever a module is added or removed, gains or loses
   a file, or changes its `version`:

   ```powershell
   winex --index .
   ```

4. Commit `index.txt` with your change and push to `main`. WinEx reads
   the collection from there over HTTPS, so a change is live once it is
   pushed.

`index.txt` lists each module's id, version, author and files, because a
program reading over HTTPS cannot list a folder.
