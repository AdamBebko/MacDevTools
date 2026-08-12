# Copy Full Path — Finder toolbar button

The same thing as the [Copy Full Path](../CopyFullPath/) Quick Action, but as a button
that sits **directly in the Finder toolbar**: select files, click the button, paths are
on your clipboard. One click, no context menu, no **Quick Actions** submenu.

Use this if the submenu bothers you. macOS gives Automator Services no way to appear at
the top level of the right-click menu — that requires a full Finder Sync app extension.
A toolbar button gets you the same number of clicks (fewer, actually) for a fraction of
the machinery.

---

## Install

**Double-click `../install.command`.** It compiles the script into
`~/Applications/Copy Full Path.app`.

Then put it in the toolbar:

1. Open `~/Applications` in Finder (**Go → Home → Applications**).
2. Hold **⌘** and drag **Copy Full Path.app** onto the toolbar of any Finder window.
3. Drop it where you want it. Done — the button persists across restarts.

The first click shows a one-time macOS prompt asking to let the app control Finder.
Click **OK**; that's how it reads your selection. If you click *Don't Allow* by mistake,
re-enable it under **System Settings → Privacy & Security → Automation**.

The app is built into `~/Applications` rather than the repo on purpose: a toolbar button
stores a path to the app, so it breaks if the app moves or the repo is deleted.

---

## How to use it

- **Select files/folders → click the button** → paths are on the clipboard, one per line.
- **Nothing selected?** It copies the path of the folder the window is showing.
- **Drag files onto the button** — that works too, including from another window.

---

## How it works

[`Copy Full Path.applescript`](Copy%20Full%20Path.applescript) has two entry points,
because a toolbar app can be triggered two ways:

- `on open` — files dropped onto the button.
- `on run` — a plain click. Whether macOS hands the app the current selection on click
  isn't consistent across versions, so this branch asks Finder for the selection itself.
  That's the branch that needs the Automation permission.

`install.command` compiles it with `osacompile`, applies the icon and the Automation
prompt's message, and re-signs the bundle ad-hoc (editing the bundle invalidates the
applet stub's signature).

Output is identical to the Quick Action's — POSIX paths, one per line, trailing newline.
`POSIX path of` appends a `/` to folders; the script strips it so both tools agree.

---

## The icon

A clipboard with a path separator knocked out of it, in light and dark versions.
Everything is committed, so installing needs nothing but the repo. To change it, edit
and re-run the generator:

```sh
swift make-icon.swift
```

That needs the **full Xcode**, not just the Command Line Tools — the Command Line Tools
ship no `actool`. Three files come out, all committed:

| File | What it is |
| --- | --- |
| `Copy Full Path.icon` | The source. One glyph layer over a coloured fill; opens in Xcode's Icon Composer if you'd rather tweak it by hand. |
| `Assets.car` | Compiled from it. Holds the light, dark and tinted renditions macOS 26 picks between. |
| `Copy Full Path.icns` | Flat fallback for macOS 25 and earlier. |

### Why two formats

`.icns` holds exactly one image per size and has no notion of appearance, so a single
file has to serve both modes — there is no dark variant to put in it. macOS 26 derives
genuinely separate light, dark and tinted versions from an `.icon`: you supply the glyph,
the system re-renders the fill per appearance and leaves the white glyph alone. Older
systems can't read that, so they fall back to the `.icns` and get the light one.

### Getting the icon to stick

Three things make custom applet icons less obvious than they look, all handled in
`install.command`:

- `osacompile` names the icon file after what it built — `applet.icns` for a plain
  script, **`droplet.icns`** when the script has an `on open` handler, as this one does.
  The installer reads `CFBundleIconFile` instead of guessing.
- The applet stub also ships an `Assets.car`, and on modern macOS that asset catalog
  **beats** `CFBundleIconFile`. Write the prettiest `.icns` you like and the stock
  AppleScript droplet still shows. The stub's catalog has to go; ours goes in its place,
  with `CFBundleIconName` pointed at it.
- `actool` only treats an `.icon` as *the app icon* when `--app-icon` matches its
  filename — otherwise it quietly compiles a catalog with no appearance variants and no
  `.icns` at all. That's why the name is threaded through `make-icon.swift` as one
  constant.

Design notes: Finder draws toolbar icons around 32pt, where detailed SF Symbols
(`doc.on.clipboard` and friends) smear into noise. A filled plate with one high-contrast
mark survives the downscale. The separator is knocked *out* of the plate rather than
painted on, so it picks up whichever fill sits behind it and stays legible after the
system recolours that fill for dark mode.

---

## Notes

- Toolbar buttons live in the Finder toolbar, so this works only in Finder. For copying
  paths from other apps, keep the Quick Action.
- To remove the button: right-click the toolbar → **Customize Toolbar…**, then drag the
  button off. Or hold ⌘ and drag it off directly.
- To uninstall the app: double-click `../uninstall.command`, or delete
  `~/Applications/Copy Full Path.app`.
