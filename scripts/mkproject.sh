#!/bin/bash
# Scaffold a new project: create dir, init git, create tmux session, open editor.
# Usage: mkproject <project-name>

set -euo pipefail

if [ $# -eq 0 ]; then
    echo "Usage: mkproject <project-name>"
    exit 1
fi

PROJECT_NAME="$1"
PROJECT_DIR="$HOME/Documents/projects/$PROJECT_NAME"

if [ -d "$PROJECT_DIR" ]; then
    echo "Project '$PROJECT_NAME' already exists at $PROJECT_DIR"
    exit 1
fi

mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

git init
echo "# $PROJECT_NAME" >README.md
echo "node_modules/" >.gitignore
echo ".env" >>.gitignore
echo ".DS_Store" >>.gitignore
git add -A
git commit -m "feat: initial project scaffold"

SESSION_NAME=$(echo "$PROJECT_NAME" | tr '.' '_')

if command -v tmux >/dev/null 2>&1; then
    if ! tmux has-session -t="$SESSION_NAME" 2>/dev/null; then
        tmux new-session -ds "$SESSION_NAME" -c "$PROJECT_DIR"
    fi

    if [ -n "${TMUX:-}" ]; then
        tmux switch-client -t "$SESSION_NAME"
    else
        tmux attach-session -t "$SESSION_NAME"
    fi
fi

echo "Project '$PROJECT_NAME' created at $PROJECT_DIR"
