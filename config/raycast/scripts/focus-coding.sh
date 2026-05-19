#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Focus: Coding
# @raycast.mode silent

# Optional parameters:
# @raycast.icon lock
# @raycast.packageName Workflow

# Enable Do Not Disturb (Focus) via shortcuts
# Requires: Create a Shortcut called "Focus Coding" that enables your coding Focus mode
shortcuts run "Focus Coding" 2>/dev/null || {
    # Fallback: toggle DND via Control Center
    osascript -e 'tell application "System Events" to tell process "ControlCenter"
    click menu bar item "Focus" of menu bar 1
    delay 0.5
    click checkbox 1 of group 1 of window "Control Center"
  end tell' 2>/dev/null
}

echo "Coding Focus enabled"
