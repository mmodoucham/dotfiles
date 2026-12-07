#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Focus: Coding
# @raycast.mode silent

# Optional parameters:
# @raycast.icon lock
# @raycast.packageName Workflow

set -euo pipefail
exec "$HOME/.local/bin/dotfiles-focus" coding
