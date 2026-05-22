# MacDevTools

A small collection of macOS **Quick Actions** (Services menu items) — each one is a
self-contained Automator workflow you can install with a double-click or a script.

## Included tools

| Tool | What it does |
| --- | --- |
| [Copy Full Path](CopyFullPath/) | Right-click file(s)/folder(s) in Finder → copy their full paths to the clipboard, one per line. |
| [Save Console Log](SaveConsoleLog/) | Select text in any app → save it to a timestamped `console-*.log` in `~/Downloads`. Built for grabbing Safari console output. |

Each tool has its own README with full details.

---

## Install everything at once

**Double-click `install.command`** in Finder — it opens Terminal and installs every
tool. (If macOS blocks it the first time, right-click → **Open**.)

Or run it from the repo root:

```sh
./install.command
```

This copies every `*.workflow` bundle in the repo into `~/Library/Services` and
refreshes the Services registry. If the items don't appear in the right-click menu
right away, relaunch Finder with `killall Finder`.

To remove them again, double-click `uninstall.command`, or run:

```sh
./uninstall.command
```

## Install just one tool

Open the tool's folder and double-click its `.workflow` bundle, then click
**Install** when macOS prompts. See the tool's own README for details.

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

## Requirements

- macOS (built and tested on macOS 26).
- No dependencies — only system tools (`pbcopy`, `printf`, Automator).

## License

[WTFPL](LICENSE) — Do What The Fuck You Want To Public License.
