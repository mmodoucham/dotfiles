#!/usr/bin/env bash
# Shared OS detection for dotfiles scripts. Source it; do not execute it.
# DOTFILES_OS (macos|linux) overrides detection, mainly for tests.

# Config directories that only make sense on one platform. Each name is a
# directory under config/ and is left unstowed on the other platform.
MACOS_ONLY_CONFIGS=(aerospace borders brew hammerspoon karabiner raycast sketchybar)
LINUX_ONLY_CONFIGS=(hypr waybar fuzzel mako)

dotfiles_os() {
    case "${DOTFILES_OS:-$(uname -s)}" in
        Darwin | macos) echo macos ;;
        Linux | linux) echo linux ;;
        *) echo unknown ;;
    esac
}

# Print the stow --ignore regex for configs that do not belong on this OS.
dotfiles_foreign_configs_regex() {
    local joined
    if [ "$(dotfiles_os)" = linux ]; then
        joined=$(
            IFS='|'
            echo "${MACOS_ONLY_CONFIGS[*]}"
        )
    else
        joined=$(
            IFS='|'
            echo "${LINUX_ONLY_CONFIGS[*]}"
        )
    fi
    printf '^(%s)$' "$joined"
}
