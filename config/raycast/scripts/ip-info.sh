#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title IP Info
# @raycast.mode compact

# Optional parameters:
# @raycast.icon globe
# @raycast.packageName Workflow

LOCAL_IP=$(ipconfig getifaddr en0 2>/dev/null || echo "N/A")
PUBLIC_IP=$(curl -s --max-time 3 ifconfig.me 2>/dev/null || echo "N/A")

echo "Local: $LOCAL_IP | Public: $PUBLIC_IP"
