#!/bin/bash

set -euo pipefail

echo "[INFO] Restowing dotfiles..."

cd "$(dirname "$0")/.."

if [[ "$(uname)" == "Darwin" ]]; then
    stow --restow --target="$HOME/.config" --ignore=automatic_backups config
else
    # Mac-only tools are skipped on Linux (see scripts/setup-linux.sh)
    stow --restow --target="$HOME/.config" --ignore=automatic_backups \
        --ignore='^(aerospace|borders|brew|hammerspoon|karabiner|raycast|sketchybar)$' config
fi
stow --restow --target="$HOME" zsh

mkdir -p "$HOME/.local/bin"
for cmd in switch cycle list; do
    ln -sf "$PWD/config/theme/$cmd.sh" "$HOME/.local/bin/theme-$cmd"
done

echo "✅ Dotfiles symlinked"
echo "✅ Theme commands linked into ~/.local/bin"
