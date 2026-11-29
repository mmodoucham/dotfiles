#!/usr/bin/env bash
# Quake-style toggle (Hammerspoon toggle_apps.lua equivalent):
#   not running         -> launch
#   focused             -> hide (park on a special workspace)
#   running, not focused -> bring to the current workspace and focus
# Usage: toggle-app.sh <window-class-regex> <launch command>
set -euo pipefail

class_re="${1:?usage: toggle-app.sh <class-regex> <command>}"
launch="${2:?usage: toggle-app.sh <class-regex> <command>}"

address=$(hyprctl clients -j |
    jq -r --arg re "^(${class_re})$" '[.[] | select(.class | test($re))][0].address // empty')

if [ -z "$address" ]; then
    hyprctl dispatch exec "$launch" >/dev/null
    exit 0
fi

active=$(hyprctl activewindow -j | jq -r '.address // empty')
if [ "$active" = "$address" ]; then
    hyprctl dispatch movetoworkspacesilent "special:hidden,address:$address" >/dev/null
else
    current=$(hyprctl activeworkspace -j | jq -r '.name')
    hyprctl dispatch movetoworkspace "name:$current,address:$address" >/dev/null
    hyprctl dispatch focuswindow "address:$address" >/dev/null
fi
