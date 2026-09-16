#!/bin/bash

set -euo pipefail

echo "[INFO] Restowing dotfiles..."

cd "$(dirname "$0")/.."

stow --restow --target="$HOME/.config" --ignore=automatic_backups config
stow --restow --target="$HOME" zsh

mkdir -p "$HOME/.local/bin"
for cmd in switch cycle list; do
    ln -sf "$PWD/config/theme/$cmd.sh" "$HOME/.local/bin/theme-$cmd"
done

echo "✅ Dotfiles symlinked"
echo "✅ Theme commands linked into ~/.local/bin"
