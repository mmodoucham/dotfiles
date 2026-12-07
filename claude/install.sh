#!/bin/bash
# Link the Claude Code status line and turn it on in ~/.claude/settings.json,
# keeping every other setting. Run by scripts/setup.sh and setup-linux.sh.
set -euo pipefail
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
mkdir -p "$HOME/.claude"
ln -sf "$DIR/statusline.sh" "$HOME/.claude/statusline.sh"
SETTINGS="$HOME/.claude/settings.json"
[ -s "$SETTINGS" ] || echo '{}' >"$SETTINGS"
jq '.statusLine = {"type": "command", "command": "~/.claude/statusline.sh", "padding": 0}' \
    "$SETTINGS" >"$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
