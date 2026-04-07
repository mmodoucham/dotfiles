#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Brew Cleanup
# @raycast.mode compact

# Optional parameters:
# @raycast.icon package
# @raycast.packageName Workflow

eval "$(/opt/homebrew/bin/brew shellenv)"

BEFORE=$(du -sh "$(brew --cache)" 2>/dev/null | awk '{print $1}')
brew cleanup --prune=7 2>/dev/null
brew autoremove 2>/dev/null
AFTER=$(du -sh "$(brew --cache)" 2>/dev/null | awk '{print $1}')

echo "Cache: $BEFORE -> $AFTER"
