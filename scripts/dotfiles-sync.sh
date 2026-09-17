#!/bin/bash
# Quickly commit and push dotfiles changes.
# Usage: dotfiles-sync [optional commit message]

set -euo pipefail

DOTFILES="${DOTFILES:-$HOME/dotfiles-public}"
cd "$DOTFILES"

if [ -z "$(git status --porcelain)" ]; then
    echo "Dotfiles already clean. Nothing to sync."
    exit 0
fi

echo "Changed files:"
git status --short
echo ""

MSG="${*:-chore: sync dotfiles $(date +%Y-%m-%d)}"

git add -A
git commit -m "$MSG"
git push

echo ""
echo "Dotfiles synced: $MSG"
