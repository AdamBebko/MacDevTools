# Copy Full Path

A small macOS **Quick Action** (Services menu item) that copies the full absolute
path of any selected file(s) or folder(s) in Finder to your clipboard — one path
per line.

macOS can already do this if you hold **Option (⌥)** while right-clicking ("Copy … as
Pathname"), but that requires remembering the modifier key every time. This adds a
plain, always-visible menu item instead.

Select three files and you get:

    /Users/you/Desktop/a.txt
    /Users/you/Desktop/b.txt
    /Users/you/Projects/notes.md

---

## Install (about 30 seconds)

**Easiest — double-click `../install.command`.** It installs the action *and* switches
it on in the right-click menu for you. Done.

**Manual alternative — double-click the workflow:**

1. Double-click `Copy Full Path.workflow`.
2. macOS asks whether to install the Quick Action. Click **Install**.
3. **Turn it on:** right-click any file → **Quick Actions** → **Customize…**, then tick
   **Copy Full Path**. (Installing alone leaves it *off* in the context menu on Ventura
   and later — this step is what makes it appear. `install.command` does it for you.)

---

## How to use it

1. In Finder, select one or more files/folders.
2. **Right-click** → **Quick Actions** (or **Services**) → **Copy Full Path**.
3. The full path(s) are now on your clipboard, one per line.

Tip: assign a keyboard shortcut under **System Settings → Keyboard → Keyboard
Shortcuts… → Services → Files and Folders → Copy Full Path**.

Tired of the **Quick Actions** submenu? [Copy Full Path (toolbar)](../CopyFullPathToolbar/)
is the same action as a one-click button in the Finder toolbar.

---

## How it works

The workflow receives the selected files/folders from Finder and pipes their POSIX
paths through a one-line shell script:

    printf '%s\n' "$@" | /usr/bin/pbcopy

`inputMethod` is set to "as arguments," so each selected item arrives as a separate
argument and `printf` prints one per line.

---

## Notes

- Works with names containing spaces or unusual characters.
- Only appears when right-clicking in **Finder** (scoped via `NSRequiredContext`).
- **Not showing up?** It's installed but disabled in the context menu. Either run
  `../install.command`, or enable it via right-click → **Quick Actions** →
  **Customize…**. Then relaunch Finder (`killall Finder`) if needed.
- To uninstall: double-click `../uninstall.command` (removes the action and its toggle),
  or manually delete `~/Library/Services/Copy Full Path.workflow`.
