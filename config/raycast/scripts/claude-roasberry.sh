#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Claude in Roasberry
# @raycast.mode silent

# Optional parameters:
# @raycast.icon robot
# @raycast.packageName Workflow

osascript -e 'tell application "Ghostty" to activate'
sleep 0.5
osascript -e 'tell application "System Events" to keystroke "ccr\n"'
