#!/usr/bin/env bash
# AeroSpace close-all-windows-but-current: close every other window on the
# focused window's workspace. Does nothing when no window is focused.
set -euo pipefail

window=$(hyprctl activewindow -j)
active=$(jq -r '.address // empty' <<<"$window")
[ -n "$active" ] || exit 0
workspace=$(jq -r '.workspace.id' <<<"$window")

hyprctl clients -j |
    jq -r --argjson ws "$workspace" --arg keep "$active" \
        '.[] | select(.workspace.id == $ws and .address != $keep) | .address' |
    while IFS= read -r address; do
        hyprctl dispatch closewindow "address:$address" >/dev/null
    done
