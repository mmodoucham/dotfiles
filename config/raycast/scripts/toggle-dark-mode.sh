#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Toggle Dark Mode
# @raycast.mode silent

# Optional parameters:
# @raycast.icon moon
# @raycast.packageName Workflow

osascript -e 'tell app "System Events" to tell appearance preferences to set dark mode to not dark mode'

# Reload sketchybar and borders to pick up theme change
sketchybar --reload 2>/dev/null &
brew services restart borders 2>/dev/null &
