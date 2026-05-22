#!/usr/bin/env bash
#
# Install every *.workflow bundle in this repo as a macOS Quick Action and
# switch it ON in Finder's right-click menu.
#
# Copying a workflow into ~/Library/Services registers it, but on modern macOS
# (Ventura and later) a file Quick Action defaults to OFF in the Finder context
# menu -- you'd otherwise have to enable it by hand via
# "right-click > Quick Actions > Customize...". This script writes that toggle
# for you by setting ContextMenu = 1 in the `pbs` Services preferences.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICES_DIR="$HOME/Library/Services"
PBS_PLIST="$HOME/Library/Preferences/pbs.plist"
PB="/usr/libexec/PlistBuddy"

mkdir -p "$SERVICES_DIR"

# Make sure the prefs file exists and cfprefsd has flushed it to disk before
# we edit it directly.
defaults read pbs >/dev/null 2>&1 || true
[ -f "$PBS_PLIST" ] || plutil -create xml1 "$PBS_PLIST" >/dev/null 2>&1 || true

# Switch a freshly-installed Quick Action ON in the Finder context menu.
# Reads the menu name / message straight from the workflow's Info.plist so this
# stays generic for any workflow added to the repo.
# NOTE: menu names must not contain a literal "." (plutil keypath separator).
enable_in_context_menu() {
	local info="$1" name msg bid key
	name="$("$PB" -c "Print :NSServices:0:NSMenuItem:default" "$info" 2>/dev/null || true)"
	[ -z "$name" ] && return 0
	msg="$("$PB" -c "Print :NSServices:0:NSMessage" "$info" 2>/dev/null || true)"
	[ -z "$msg" ] && msg="runWorkflowAsService"
	bid="$("$PB" -c "Print :CFBundleIdentifier" "$info" 2>/dev/null || true)"
	[ -z "$bid" ] && bid="(null)"
	key="${bid} - ${name} - ${msg}"

	plutil -insert "NSServicesStatus" -json '{}' "$PBS_PLIST" >/dev/null 2>&1 || true
	plutil -replace "NSServicesStatus.${key}" \
		-json '{"presentation_modes":{"ContextMenu":1,"FinderPreview":1,"ServicesMenu":1,"TouchBar":0}}' \
		"$PBS_PLIST" >/dev/null 2>&1 || true
}

installed=0
while IFS= read -r -d '' wf; do
	name="$(basename "$wf")"
	dest="$SERVICES_DIR/$name"
	echo "Installing: $name"
	rm -rf "$dest"
	cp -R "$wf" "$dest"
	enable_in_context_menu "$dest/Contents/Info.plist"
	installed=$((installed + 1))
done < <(find "$SCRIPT_DIR" -maxdepth 2 -type d -name '*.workflow' -print0)

if [ "$installed" -eq 0 ]; then
	echo "No .workflow bundles found next to this script." >&2
	exit 1
fi

# Drop cfprefsd's cache so our prefs edits win, refresh the Services registry,
# then relaunch Finder so the right-click menu rebuilds. (Finder windows reopen
# automatically.)
killall cfprefsd >/dev/null 2>&1 || true
/System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true
killall Finder >/dev/null 2>&1 || true

echo
echo "Installed and enabled $installed Quick Action(s)."
echo "Right-click a file or folder in Finder -> Quick Actions to use them."
