#!/usr/bin/env bash
#
# Remove the Quick Actions shipped by this repo from ~/Library/Services.
# Only bundles whose names match those in this repo are touched.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICES_DIR="$HOME/Library/Services"

removed=0
while IFS= read -r -d '' wf; do
	name="$(basename "$wf")"
	dest="$SERVICES_DIR/$name"
	if [ -d "$dest" ]; then
		echo "Removing: $name"
		rm -rf "$dest"
		removed=$((removed + 1))
	fi
done < <(find "$SCRIPT_DIR" -maxdepth 2 -type d -name '*.workflow' -print0)

# Refresh the Services registry so the menu items disappear.
/System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true

echo
echo "Removed $removed Quick Action(s) from $SERVICES_DIR."
