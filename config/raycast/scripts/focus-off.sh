#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Focus: Off
# @raycast.mode silent

# Optional parameters:
# @raycast.icon bell
# @raycast.packageName Workflow

set -euo pipefail
exec "$HOME/.local/bin/dotfiles-focus" off
