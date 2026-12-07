#!/usr/bin/env bash
# Install repository command links, or remove only links owned by this checkout.
set -euo pipefail

REPO_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
BIN_DIR="$HOME/.local/bin"
MODE="${1:-install}"
case "$MODE" in
    install | --remove) ;;
    *)
        echo "Usage: link-commands.sh [--remove]" >&2
        exit 1
        ;;
esac

# shellcheck source=lib/os.sh
source "$REPO_ROOT/scripts/lib/os.sh"

targets=("$BIN_DIR/project" "$BIN_DIR/dotfiles-focus" "$BIN_DIR/theme-switch" "$BIN_DIR/theme-cycle" "$BIN_DIR/theme-list")
sources=(scripts/project.sh scripts/focus.sh config/theme/switch.sh config/theme/cycle.sh config/theme/list.sh)
# Hammerspoon is macOS-only; removal still checks it so a shared checkout cleans up.
if [ "$(dotfiles_os)" = macos ] || [ "$MODE" = --remove ]; then
    targets+=("$HOME/.hammerspoon")
    sources+=(config/hammerspoon)
fi

if [ "$MODE" = install ]; then
    mkdir -p "$BIN_DIR"
    # Preflight all links before changing any of them.
    for index in "${!targets[@]}"; do
        target="${targets[$index]}"
        source_path="$REPO_ROOT/${sources[$index]}"
        # -ef compares the files links resolve to, so a link reaching this
        # checkout through another path (e.g. ~/dotfiles-public) is ours too.
        if { [ -L "$target" ] && [ "$(readlink "$target")" != "$source_path" ] &&
            ! [ "$target" -ef "$source_path" ]; } ||
            { [ -e "$target" ] && [ ! -L "$target" ]; }; then
            echo "Refusing to replace $target; move it aside first." >&2
            exit 1
        fi
    done
fi

for index in "${!targets[@]}"; do
    target="${targets[$index]}"
    source_path="$REPO_ROOT/${sources[$index]}"
    if [ "$MODE" = --remove ]; then
        if [ -L "$target" ] && [ "$(readlink "$target")" = "$source_path" ]; then
            rm -- "$target"
        fi
    else
        # Remove symlinks explicitly so ln cannot follow a link to a directory.
        if [ -L "$target" ]; then rm -- "$target"; fi
        ln -s "$source_path" "$target"
    fi
done
