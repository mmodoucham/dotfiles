#!/bin/bash
# Scaffold a new project: create dir, init git, create tmux session, open editor.
# Usage: mkproject <project-name>

set -euo pipefail

if [ $# -ne 1 ]; then
    echo "Usage: mkproject <project-name>"
    exit 1
fi

PROJECT_NAME="$1"
case "$PROJECT_NAME" in
    '' | . | .. | -* | */* | *$'\n'*)
        echo "Project name must be a single folder name, without slashes or newlines." >&2
        exit 1
        ;;
esac
PROJECT_DIR="${PROJECT_NEW_ROOT:-$HOME/Documents/projects}/$PROJECT_NAME"
SOURCE=${BASH_SOURCE[0]}
while [ -L "$SOURCE" ]; do
    SOURCE_DIR=$(cd -P -- "$(dirname -- "$SOURCE")" && pwd)
    SOURCE=$(readlink "$SOURCE")
    [[ "$SOURCE" = /* ]] || SOURCE="$SOURCE_DIR/$SOURCE"
done
SCRIPT_DIR=$(cd -P -- "$(dirname -- "$SOURCE")" && pwd)

if [ -d "$PROJECT_DIR" ]; then
    echo "Project '$PROJECT_NAME' already exists at $PROJECT_DIR"
    exit 1
fi

mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"
PROJECT_DIR=$(pwd -P)

git init
echo "# $PROJECT_NAME" >README.md
echo "node_modules/" >.gitignore
echo ".env" >>.gitignore
echo ".DS_Store" >>.gitignore
git add -A
git commit -m "feat: initial project scaffold"

printf "Project '%s' created at %s\n" "$PROJECT_NAME" "$PROJECT_DIR"
exec "$SCRIPT_DIR/project.sh" -- "$PROJECT_DIR"
