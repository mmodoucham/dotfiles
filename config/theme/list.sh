#!/usr/bin/env bash
# theme-list — show available themes and mark the active one
set -euo pipefail

THEME_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/theme"
THEMES_DIR="$THEME_DIR/themes"
CURRENT=""
[ -f "$THEME_DIR/current" ] && CURRENT="$(cat "$THEME_DIR/current")"

# Color codes (auto-disabled when not a tty)
if [ -t 1 ]; then
    BOLD=$'\e[1m'
    DIM=$'\e[2m'
    ACCENT=$'\e[36m'
    RESET=$'\e[0m'
else
    BOLD=""
    DIM=""
    ACCENT=""
    RESET=""
fi

printf '%savailable themes%s\n' "$BOLD" "$RESET"
for f in "$THEMES_DIR"/*.sh; do
    name=$(basename "$f" .sh)
    # Source in a subshell to pull the comment header / accent for preview
    desc=$(head -2 "$f" | tail -1 | sed 's/^# *//')
    if [ "$name" = "$CURRENT" ]; then
        printf '  %s● %-20s%s %s%s%s\n' "$ACCENT" "$name" "$RESET" "$DIM" "$desc" "$RESET"
    else
        printf '    %-20s %s%s%s\n' "$name" "$DIM" "$desc" "$RESET"
    fi
done

if [ -n "$CURRENT" ]; then
    printf '\n%scurrent:%s %s\n' "$BOLD" "$RESET" "$CURRENT"
fi
