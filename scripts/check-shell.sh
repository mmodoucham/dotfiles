#!/usr/bin/env bash
# Parse each script separately; additional bash -n arguments are not scripts.
set -euo pipefail

check_file() {
    case "$1" in
        */.zsh* | */.zprofile | */.zlogin | *.zsh) zsh -n "$1" ;;
        *) bash -n "$1" ;;
    esac
}

if [ "$#" -gt 0 ]; then
    for file in "$@"; do
        check_file "$file"
    done
else
    repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
    while IFS= read -r -d '' file; do
        check_file "$file"
    done < <(find "$repo_root/scripts" "$repo_root/config/theme" "$repo_root/config/raycast/scripts" \
        -type f -name '*.sh' ! -path '*/generated/*' -print0)
    for file in "$repo_root/config/tmux/sessionizer.sh" "$repo_root"/zsh/.zsh* \
        "$repo_root"/zsh/.zprofile "$repo_root"/config/zsh/.zshrc "$repo_root"/config/zsh/.zprofile "$repo_root"/config/zsh/*.zsh; do
        [ -f "$file" ] && check_file "$file"
    done
fi
