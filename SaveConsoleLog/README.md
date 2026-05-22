# Save Console Log to Downloads

A small macOS **Quick Action** (Services menu item) that takes any selected text and
saves it to a timestamped log file in your `~/Downloads` folder.

It was built to make it painless to grab Safari Web Inspector console output — Safari
has no "download console" button — but it works with selected text in *any* app.

Each save creates a file named like:

    ~/Downloads/console-2026-05-22-113211.log

---

## Install (about 30 seconds)

**Easiest — double-click:**

1. Double-click `Save Console Log.workflow`.
2. macOS asks whether to install the Quick Action. Click **Install**.
3. Done. It now lives in your Services menu.

**Manual alternative** (if double-click doesn't prompt):

1. Open Finder and press **Shift-⌘-G**.
2. Go to: `~/Library/Services`
3. Drag `Save Console Log.workflow` into that folder.

---

## How to use it

1. Select the text you want to save (e.g. in Safari's console: open Web Inspector
   with **⌥-⌘-C**, click into the console output, then **⌘-A** to select all).
2. **Right-click** the selection → **Services** → **Save Console Log to Downloads**.
3. A `console-<timestamp>.log` file appears in your Downloads folder.

---

## If "Services" doesn't appear when you right-click in Safari's console

Safari's Web Inspector uses its own right-click menu and may not show the macOS
Services submenu. Two fixes:

**A. Use a keyboard shortcut instead (most reliable):**

1. Open **System Settings → Keyboard → Keyboard Shortcuts… → Services**.
2. Scroll to the **Text** section, find **Save Console Log to Downloads**, make sure
   its checkbox is ticked, and (optionally) double-click to assign a shortcut such as
   **⌃-⌘-L**.
3. Now: select text → press your shortcut → file is saved. No right-click needed, so
   the Inspector's menu can't block it.

**B. Fallback that always works:**

   Select the console text, **⌘-C** to copy, paste into any text editor, and save.

---

## Notes

- The file is **plain text**, UTF-8.
- Timestamps are to the second. Two saves within the same second will overwrite each
  other (rare in practice).
- This only captures the *text you select*. Browser-generated console entries (network
  errors, security warnings shown in red) can't be selected as text and won't be
  included — that's a Safari limitation, not this tool.
- To uninstall: delete `~/Library/Services/Save Console Log.workflow`.
