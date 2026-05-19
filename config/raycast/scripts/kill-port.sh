#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Kill Port
# @raycast.mode compact

# Optional parameters:
# @raycast.icon skull
# @raycast.packageName Workflow
# @raycast.argument1 { "type": "text", "placeholder": "Port number (e.g. 3000)" }

PORT="$1"

PIDS=$(lsof -ti :"$PORT" 2>/dev/null)

if [ -z "$PIDS" ]; then
    echo "No process on port $PORT"
    exit 0
fi

echo "$PIDS" | xargs kill -9 2>/dev/null
echo "Killed process(es) on port $PORT"
