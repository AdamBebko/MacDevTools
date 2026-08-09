#!/usr/bin/env bash
#
# Remove the Quick Actions shipped by this repo from ~/Library/Services and
# clear their Finder context-menu toggle from the `pbs` Services preferences,
# plus any toolbar apps built into ~/Applications. Only bundles whose names
# match those in this repo are touched.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICES_DIR="$HOME/Library/Services"
APPS_DIR="$HOME/Applications"
PBS_PLIST="$HOME/Library/Preferences/pbs.plist"
PB="/usr/libexec/PlistBuddy"

# Make sure cfprefsd has flushed the prefs to disk before we edit them.
defaults read pbs >/dev/null 2>&1 || true

# Remove this workflow's entry from NSServicesStatus (the right-click toggle).
disable_in_context_menu() {
	local info="$1" name msg bid key
	name="$("$PB" -c "Print :NSServices:0:NSMenuItem:default" "$info" 2>/dev/null || true)"
	[ -z "$name" ] && return 0
	msg="$("$PB" -c "Print :NSServices:0:NSMessage" "$info" 2>/dev/null || true)"
	[ -z "$msg" ] && msg="runWorkflowAsService"
	bid="$("$PB" -c "Print :CFBundleIdentifier" "$info" 2>/dev/null || true)"
	[ -z "$bid" ] && bid="(null)"
	key="${bid} - ${name} - ${msg}"
	[ -f "$PBS_PLIST" ] && plutil -remove "NSServicesStatus.${key}" "$PBS_PLIST" >/dev/null 2>&1 || true
}

removed=0
while IFS= read -r -d '' wf; do
	name="$(basename "$wf")"
	dest="$SERVICES_DIR/$name"
	# Clear the toggle using the copy still in the repo (paths/names match).
	disable_in_context_menu "$wf/Contents/Info.plist"
	if [ -d "$dest" ]; then
		echo "Removing: $name"
		rm -rf "$dest"
		removed=$((removed + 1))
	fi
done < <(find "$SCRIPT_DIR" -maxdepth 2 -type d -name '*.workflow' -print0)

deleted=0
while IFS= read -r -d '' src; do
	app="$APPS_DIR/$(basename "$src" .applescript).app"
	if [ -d "$app" ]; then
		echo "Removing: $(basename "$app")"
		rm -rf "$app"
		deleted=$((deleted + 1))
	fi
done < <(find "$SCRIPT_DIR" -maxdepth 2 -type f -name '*.applescript' -print0)

# Drop cfprefsd's cache, refresh the Services registry, relaunch Finder.
killall cfprefsd >/dev/null 2>&1 || true
/System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true
killall Finder >/dev/null 2>&1 || true

echo
echo "Removed $removed Quick Action(s) from $SERVICES_DIR."
if [ "$deleted" -gt 0 ]; then
	echo "Removed $deleted toolbar app(s) from $APPS_DIR."
	echo "Any leftover toolbar button: right-click the Finder toolbar -> Customize Toolbar..."
fi
