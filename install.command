#!/usr/bin/env bash
#
# Install every *.workflow bundle in this repo as a macOS Quick Action
# (Services menu item) by copying it into ~/Library/Services.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICES_DIR="$HOME/Library/Services"

mkdir -p "$SERVICES_DIR"

installed=0
while IFS= read -r -d '' wf; do
	name="$(basename "$wf")"
	dest="$SERVICES_DIR/$name"
	echo "Installing: $name"
	rm -rf "$dest"
	cp -R "$wf" "$dest"
	installed=$((installed + 1))
done < <(find "$SCRIPT_DIR" -maxdepth 2 -type d -name '*.workflow' -print0)

if [ "$installed" -eq 0 ]; then
	echo "No .workflow bundles found next to this script." >&2
	exit 1
fi

# Refresh the Services registry so the new items appear in the menu.
/System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true

echo
echo "Installed $installed Quick Action(s) into $SERVICES_DIR."
echo "If they don't show up in the right-click menu yet, relaunch Finder:"
echo "    killall Finder"
