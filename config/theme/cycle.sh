#!/usr/bin/env bash
# theme-cycle [next|prev] — switch to the next/previous theme in sorted order
set -euo pipefail

SCRIPT="${BASH_SOURCE[0]:-$0}"
while [ -L "$SCRIPT" ]; do SCRIPT="$(readlink "$SCRIPT")"; done
DIR="$(cd "$(dirname "$SCRIPT")" && pwd)"
THEME_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/theme"
THEMES_DIR="$THEME_DIR/themes"
DIRECTION="${1:-next}"

THEMES=()
while IFS= read -r line; do THEMES+=("$line"); done < <(
    find "$THEMES_DIR" -name '*.sh' -exec basename {} .sh \; | sort
)
COUNT=${#THEMES[@]}
[ "$COUNT" -eq 0 ] && {
    echo "no themes found"
    exit 1
}

CURRENT=""
[ -f "$THEME_DIR/current" ] && CURRENT="$(cat "$THEME_DIR/current")"

IDX=0
for i in "${!THEMES[@]}"; do
    [ "${THEMES[$i]}" = "$CURRENT" ] && {
        IDX=$i
        break
    }
done

case "$DIRECTION" in
    next) NEW=$(((IDX + 1) % COUNT)) ;;
    prev) NEW=$(((IDX - 1 + COUNT) % COUNT)) ;;
    *)
        echo "usage: theme-cycle [next|prev]"
        exit 1
        ;;
esac

exec "$DIR/switch.sh" "${THEMES[$NEW]}"
