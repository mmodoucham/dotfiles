#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Launch Coding Setup
# @raycast.mode silent

# Optional parameters:
# @raycast.icon computer
# @raycast.packageName Workflow

# @raycast.argument1 {"type":"text","placeholder":"Project path (optional)","optional":true}

set -euo pipefail
if [ -n "${1:-}" ]; then
    exec "$HOME/.local/bin/project" -- "$1"
fi
exec "$HOME/.local/bin/project"
