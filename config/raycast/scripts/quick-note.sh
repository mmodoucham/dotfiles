#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Quick Note
# @raycast.mode silent

# Optional parameters:
# @raycast.icon note
# @raycast.packageName Workflow
# @raycast.argument1 { "type": "text", "placeholder": "Note content" }

VAULT="$HOME/Documents/Obsidian"
INBOX="$VAULT/Inbox"
DATE=$(date +"%Y-%m-%d")
TIME=$(date +"%H:%M")
FILE="$INBOX/$DATE-quick-note.md"

mkdir -p "$INBOX"

if [ -f "$FILE" ]; then
    echo -e "\n- **$TIME** $1" >>"$FILE"
else
    echo -e "# Quick Notes - $DATE\n\n- **$TIME** $1" >"$FILE"
fi

echo "Note saved to Inbox"
