#!/bin/bash

set -euo pipefail

echo "[INFO] Restowing dotfiles..."

cd "$(dirname "$0")/.."
# shellcheck source=lib/os.sh
source scripts/lib/os.sh

stow --restow --target="$HOME/.config" --ignore=automatic_backups \
    --ignore="$(dotfiles_foreign_configs_regex)" config
stow --restow --target="$HOME" zsh

bash "$PWD/scripts/link-commands.sh"

echo "✅ Dotfiles symlinked ($(dotfiles_os))"
echo "Project and theme commands linked into ~/.local/bin"
