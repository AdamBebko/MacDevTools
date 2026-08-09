#!/usr/bin/env bash
#
# Install everything in this repo:
#
#   *.workflow    -> ~/Library/Services as a macOS Quick Action, switched ON in
#                    Finder's right-click menu.
#   *.applescript -> ~/Applications as a small app you can drag into the Finder
#                    toolbar for one-click access.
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
APPS_DIR="$HOME/Applications"
PBS_PLIST="$HOME/Library/Preferences/pbs.plist"
PB="/usr/libexec/PlistBuddy"
APPLET_ICON="/System/Library/CoreServices/CoreTypes.bundle/Contents/Resources/ClippingText.icns"

mkdir -p "$SERVICES_DIR" "$APPS_DIR"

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

# Give a compiled applet a custom icon.
#
# Fiddlier than it looks. osacompile names the icon file after the kind of
# applet it built -- "applet.icns" for a plain script, "droplet.icns" when the
# script has an `on open` handler -- so read the name out of the bundle rather
# than guessing. And on modern macOS the stub also ships an asset catalog whose
# icon WINS over CFBundleIconFile, so the catalog has to go or the stock
# AppleScript icon shows through no matter what you write to the .icns.
set_applet_icon() {
	local app="$1" icon="$2" info="$app/Contents/Info.plist" iconFile
	iconFile="$("$PB" -c "Print :CFBundleIconFile" "$info" 2>/dev/null || echo applet)"
	cp "$icon" "$app/Contents/Resources/${iconFile%.icns}.icns"
	rm -f "$app/Contents/Resources/Assets.car"
	"$PB" -c "Delete :CFBundleIconName" "$info" >/dev/null 2>&1 || true
}

# Compile an .applescript source into an app bundle in ~/Applications. The app
# lives outside the repo on purpose: a Finder toolbar button breaks if the app
# it points at moves or gets deleted.
build_applet() {
	local src="$1" name app info icon
	name="$(basename "$src" .applescript)"
	app="$APPS_DIR/$name.app"
	rm -rf "$app"
	/usr/bin/osacompile -o "$app" "$src"

	# Text for the one-time "wants to control Finder" prompt. osacompile writes a
	# generic string of its own, so Add is expected to fail -- Set is what lands.
	info="$app/Contents/Info.plist"
	local reason="$name reads the current Finder selection."
	"$PB" -c "Add :NSAppleEventsUsageDescription string \"$reason\"" "$info" >/dev/null 2>&1 || true
	"$PB" -c "Set :NSAppleEventsUsageDescription \"$reason\"" "$info" >/dev/null 2>&1 || true
	# Use the tool's own icon if it ships one ("<name>.icns" beside the source);
	# otherwise fall back to a stock system icon.
	icon="$(dirname "$src")/$name.icns"
	[ -f "$icon" ] || icon="$APPLET_ICON"
	[ -f "$icon" ] && set_applet_icon "$app" "$icon"

	# Editing the bundle invalidates the applet stub's signature -- re-sign ad-hoc.
	codesign --force --sign - "$app" >/dev/null 2>&1 || true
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

built=0
while IFS= read -r -d '' src; do
	echo "Building:   $(basename "$src" .applescript).app"
	build_applet "$src"
	built=$((built + 1))
done < <(find "$SCRIPT_DIR" -maxdepth 2 -type f -name '*.applescript' -print0)

if [ $((installed + built)) -eq 0 ]; then
	echo "Nothing to install next to this script." >&2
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

if [ "$built" -gt 0 ]; then
	echo
	echo "Built $built toolbar app(s) in $APPS_DIR."
	echo "To add one to the Finder toolbar: open $APPS_DIR, then hold Command"
	echo "and drag the app onto the toolbar of any Finder window."
fi
