#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Focus: Off
# @raycast.mode silent

# Optional parameters:
# @raycast.icon bell
# @raycast.packageName Workflow

# Disable all Focus modes via shortcuts
# Requires: Create a Shortcut called "Focus Off" that turns off Focus
shortcuts run "Focus Off" 2>/dev/null || {
    echo "Create a Shortcut called 'Focus Off' that disables Focus mode"
}

echo "Focus disabled"
