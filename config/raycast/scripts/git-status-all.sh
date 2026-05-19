#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Git Status All Projects
# @raycast.mode fullOutput

# Optional parameters:
# @raycast.icon git
# @raycast.packageName Workflow

PROJECT_DIRS=(
    "$HOME/Documents/Roasberry"
    "$HOME/Documents/projects"
    "$HOME/dotfiles-public"
)

DIRTY=0
CLEAN=0

for base in "${PROJECT_DIRS[@]}"; do
    # Check the base dir itself
    if [ -d "$base/.git" ]; then
        STATUS=$(git -C "$base" status --porcelain 2>/dev/null)
        BRANCH=$(git -C "$base" branch --show-current 2>/dev/null)
        if [ -n "$STATUS" ]; then
            CHANGED=$(echo "$STATUS" | wc -l | tr -d ' ')
            echo "* $(basename "$base") ($BRANCH) - $CHANGED changed file(s)"
            DIRTY=$((DIRTY + 1))
        else
            CLEAN=$((CLEAN + 1))
        fi
    fi

    # Check subdirs
    for dir in "$base"/*/; do
        [ -d "$dir/.git" ] || continue
        STATUS=$(git -C "$dir" status --porcelain 2>/dev/null)
        BRANCH=$(git -C "$dir" branch --show-current 2>/dev/null)
        if [ -n "$STATUS" ]; then
            CHANGED=$(echo "$STATUS" | wc -l | tr -d ' ')
            echo "* $(basename "$dir") ($BRANCH) - $CHANGED changed file(s)"
            DIRTY=$((DIRTY + 1))
        else
            CLEAN=$((CLEAN + 1))
        fi
    done
done

echo ""
echo "---"
echo "$DIRTY dirty | $CLEAN clean"
