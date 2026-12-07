#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Claude in Roasberry
# @raycast.mode silent

# Optional parameters:
# @raycast.icon robot
# @raycast.packageName Workflow

set -euo pipefail
exec "$HOME/.local/bin/project" --claude -- "${ROASBERRY_PROJECT:-$HOME/Documents/Roasberry}"
