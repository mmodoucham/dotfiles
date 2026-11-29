#!/usr/bin/env bash
# sync-extensions.sh — install editor extensions from manifest files
# Usage: sync-extensions.sh [vscode|cursor|zed|all]
set -euo pipefail

DOTFILES="${DOTFILES:-$HOME/dotfiles-public}"
MANIFEST_DIR="$DOTFILES/config/editors"

extract_ids() {
    grep -vE '^[[:space:]]*(#|$)' "$1" 2>/dev/null || true
}

install_via_cli() {
    local editor="$1" cli="$2" manifest="$MANIFEST_DIR/$1.txt"
    if ! command -v "$cli" >/dev/null 2>&1; then
        echo "  $editor: skip ($cli CLI not on PATH)"
        return
    fi
    [ -f "$manifest" ] || {
        echo "  $editor: skip (no manifest)"
        return
    }
    echo "  $editor: installing from $manifest"
    while IFS= read -r ext; do
        [ -n "$ext" ] || continue
        "$cli" --install-extension "$ext" --force >/dev/null 2>&1 &&
            echo "    + $ext" ||
            echo "    ! failed: $ext"
    done < <(extract_ids "$manifest")
}

print_zed_list() {
    local manifest="$MANIFEST_DIR/zed.txt"
    [ -f "$manifest" ] || return
    echo "  zed: managed settings install these on startup; inspect with zed: extensions:"
    extract_ids "$manifest" | sed 's/^/    - /'
}

TARGET="${1:-all}"

case "$TARGET" in
    vscode) install_via_cli vscode code ;;
    cursor) install_via_cli cursor cursor ;;
    zed) print_zed_list ;;
    all)
        install_via_cli vscode code
        install_via_cli cursor cursor
        print_zed_list
        ;;
    *)
        echo "usage: $0 [vscode|cursor|zed|all]"
        exit 1
        ;;
esac
