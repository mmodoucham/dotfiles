#!/usr/bin/env bash
# Reload available components and preserve failures in the exit status.
set -uo pipefail

failed=0
reload_component() {
    local name="$1"
    shift
    if "$@"; then
        printf '%s: reloaded\n' "$name"
    else
        printf '%s: reload failed\n' "$name" >&2
        failed=1
    fi
}

if command -v sketchybar >/dev/null 2>&1; then
    reload_component sketchybar sketchybar --reload
else
    echo "sketchybar: skipped (not installed)"
fi

if ! command -v tmux >/dev/null 2>&1; then
    echo "tmux: skipped (not installed)"
elif tmux list-sessions >/dev/null 2>&1; then
    reload_component tmux tmux source-file "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf"
else
    echo "tmux: skipped (no accessible running server)"
fi

if ! command -v brew >/dev/null 2>&1; then
    echo "borders: skipped (Homebrew not installed)"
elif brew list --versions borders >/dev/null 2>&1; then
    reload_component borders brew services restart borders
else
    echo "borders: skipped (not installed)"
fi

if command -v hyprctl >/dev/null 2>&1 && [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    reload_component hyprland hyprctl reload
    if pgrep -x waybar >/dev/null 2>&1; then
        reload_component waybar pkill -SIGUSR2 waybar
    fi
    if command -v makoctl >/dev/null 2>&1 && pgrep -x mako >/dev/null 2>&1; then
        reload_component mako makoctl reload
    fi
fi

exit "$failed"
