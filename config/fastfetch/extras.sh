#!/bin/bash
# Playful lines for the fastfetch greeting (config/fastfetch/config.jsonc):
#   extras.sh greeting   "Good morning, Mo ☕" by time of day
#   extras.sh meeting    next calendar event with a countdown (Linux)
#   extras.sh tip        a random shortcut from tips.txt for this OS

DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
NAME=${FASTFETCH_NAME:-Mo}

greeting() {
    local h
    h=$(date +%H)
    h=${h#0}
    if ((h < 5)); then
        echo "Burning the midnight oil, $NAME 🌙"
    elif ((h < 12)); then
        echo "Good morning, $NAME ☕"
    elif ((h < 17)); then
        echo "Good afternoon, $NAME ☀️"
    elif ((h < 21)); then
        echo "Good evening, $NAME 🌆"
    else
        echo "Late shift, $NAME? 🦉"
    fi
}

meeting() {
    local next="$HOME/.local/bin/next-event" line t now mins
    [ -x "$next" ] || return 0
    line=$(timeout 3 "$next" 2>/dev/null) || return 0
    [ -n "$line" ] || return 0
    t=${line%% *}
    now=$(date +%s)
    mins=$((($(date -d "$t" +%s 2>/dev/null || echo "$now") - now) / 60))
    if ((mins < 0)); then
        mins=$((mins + 1440))
    fi
    if ((mins < 60)); then
        echo "$line (in ${mins}m)"
    else
        echo "$line"
    fi
}

tip() {
    local os=mac
    [[ $OSTYPE == darwin* ]] || os=linux
    awk -F'|' -v os="$os" 'BEGIN { srand() }
        /^[[:space:]]*(#|$)/ { next }
        $1 == "all" || $1 == os { tips[n++] = $2 }
        END { if (n) print tips[int(rand() * n)] }' "$DIR/tips.txt"
}

case "${1:-}" in
    greeting) greeting ;;
    meeting) meeting ;;
    tip) tip ;;
esac
