#!/bin/bash

set -euo pipefail

echo "[INFO] Restowing dotfiles..."

cd "$(dirname "$0")/.."
# shellcheck source=lib/os.sh
source scripts/lib/os.sh

stow_args=(--ignore=automatic_backups)
foreign_re=$(dotfiles_foreign_configs_regex)
[ -z "$foreign_re" ] || stow_args+=("--ignore=$foreign_re")
stow --restow --target="$HOME/.config" "${stow_args[@]}" config
stow --restow --target="$HOME" zsh

bash "$PWD/scripts/link-commands.sh"

echo "✅ Dotfiles symlinked ($(dotfiles_os))"
echo "Project and theme commands linked into ~/.local/bin"
