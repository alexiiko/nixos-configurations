#!/usr/bin/env bash
# toggle-app <window class> <name>  — toggle an app that lives on its own
# special workspace: start it if it is not running (the window rule drops it
# on special:<name>), then show/hide that workspace through the stack so other
# special workspaces underneath survive. <name> is also the desktop entry.
set -u
here=$(dirname "$(readlink -f "$0")")

hyprctl clients -j | grep -q "\"class\": \"$1\"" || "$here/launch-entry.sh" "$2"
exec "$here/special-stack.sh" "$2"
