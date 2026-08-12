# MacDevTools

A small collection of macOS **Quick Actions** (Services menu items) — each one is a
self-contained Automator workflow you can install with a double-click or a script.

## Included tools

| Tool | What it does |
| --- | --- |
| [Copy Full Path](CopyFullPath/) | Right-click file(s)/folder(s) in Finder → copy their full paths to the clipboard, one per line. |
| [Save Console Log](SaveConsoleLog/) | Select text in any app → save it to a timestamped `console-*.log` in `~/Downloads`. Built for grabbing Safari console output. |
| [Copy Full Path (toolbar)](CopyFullPathToolbar/) | The same path-copying, as a one-click button you drag into the Finder toolbar — no right-click menu at all. |

Each tool has its own README with full details.

---

## Install everything at once

**Double-click `install.command`** in Finder — it opens Terminal and installs every
tool. (If macOS blocks it the first time, right-click → **Open**.)

Or run it from the repo root:

```sh
./install.command
```

This copies every `*.workflow` bundle into `~/Library/Services`, **switches it on in
Finder's right-click menu**, and relaunches Finder so it shows up immediately. (That
last part matters: on Ventura and later, a newly-installed file Quick Action defaults
to *off* in the context menu — see "The right-click toggle" below.)

It also compiles every `*.applescript` source into an app in `~/Applications`, ready to
⌘-drag into the Finder toolbar — see [Copy Full Path (toolbar)](CopyFullPathToolbar/).

To remove them again, double-click `uninstall.command`, or run:

```sh
./uninstall.command
```

Uninstall removes the bundles and clears their right-click toggle too.

## Install just one tool

Open the tool's folder and double-click its `.workflow` bundle, then click
**Install** when macOS prompts. Note: this does **not** flip the right-click toggle for
you — see below. Running `install.command` is the turnkey path.

---

## The right-click toggle

Copying a `.workflow` into `~/Library/Services` *registers* it, but on modern macOS a
file Quick Action starts **disabled** in the Finder context menu. To turn it on by
hand: right-click a file → **Quick Actions** → **Customize…**, then tick the action.

`install.command` does this automatically by setting `ContextMenu = 1` for each action
under `NSServicesStatus` in the `pbs` Services preferences (`uninstall.command` clears
it). That's the same flag the Customize panel writes.

---

## How these work

Each `.workflow` is an Automator "Quick Action" bundle containing:

- `Contents/Info.plist` — registers the Services menu item (name, where it appears,
  what input it accepts).
- `Contents/document.wflow` — the workflow itself, which here is a single **Run Shell
  Script** action.

They live in `~/Library/Services` once installed. macOS reads that folder via the
pasteboard server (`pbs`); the install/uninstall scripts call `pbs -flush` so changes
show up without a logout.

Each `.applescript` is plain source that `install.command` compiles with `osacompile`
into an app bundle in `~/Applications`. Those aren't Services at all — they're normal
apps, which is what lets them live in the Finder toolbar. A `<name>.icns` sitting next
to the source becomes the app's icon; an `Assets.car` beside it goes in too, which is
what gives an icon separate light and dark versions (`.icns` can't hold both).

## Why toolbar buttons?

Services always land inside Finder's **Quick Actions** submenu; macOS offers no way to
promote one to the top level of the right-click menu. (That needs a Finder Sync app
extension — a signed app bundle with an embedded extension the user enables in System
Settings.) A toolbar button sidesteps the menu entirely and takes one click.

## Requirements

- macOS (built and tested on macOS 26).
- No dependencies — only system tools (`pbcopy`, `printf`, `osacompile`, Automator).

## License

[WTFPL](LICENSE) — Do What The Fuck You Want To Public License.
