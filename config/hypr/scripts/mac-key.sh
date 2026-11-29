#!/usr/bin/env bash
# Make Super behave like macOS Cmd: Super+<key> is re-sent to the focused
# window with the modifier that app expects.
#   terminals       -> Ctrl+Shift (Ghostty/kitty Linux defaults; Ctrl+C still interrupts)
#   everything else -> Ctrl
# Usage: mac-key.sh "<extra mods, e.g. SHIFT or empty>" <key>
set -euo pipefail

extra="${1:-}"
key="${2:-}"
[ -n "$key" ] || {
    echo "usage: mac-key.sh <extra-mods> <key>" >&2
    exit 2
}

read -r address class < <(hyprctl activewindow -j | jq -r '"\(.address // "-") \(.class // "")"')
[ "${address:--}" != - ] || exit 0

case "$class" in
    com.mitchellh.ghostty | kitty | foot | Alacritty | org.wezfurlong.wezterm) mods="CTRL SHIFT" ;;
    *) mods="CTRL" ;;
esac
# A terminal already holding Shift keeps it once; avoid "SHIFT SHIFT".
if [ -n "$extra" ] && [[ " $mods " != *" $extra "* ]]; then
    mods="$mods $extra"
fi

hyprctl dispatch sendshortcut "$mods, $key, address:$address" >/dev/null
