#!/usr/bin/env bash
# Shared OS detection for dotfiles scripts. Source it; do not execute it.
# DOTFILES_OS (macos|linux) overrides detection, mainly for tests.

# Config directories under config/ that only make sense on macOS; they are
# left unstowed on Linux. The Linux (Omarchy) layer lives in linux/ instead.
MACOS_ONLY_CONFIGS=(aerospace borders brew hammerspoon karabiner raycast sketchybar)
LINUX_ONLY_CONFIGS=()

dotfiles_os() {
    case "${DOTFILES_OS:-$(uname -s)}" in
        Darwin | macos) echo macos ;;
        Linux | linux) echo linux ;;
        *) echo unknown ;;
    esac
}

# Print the stow --ignore regex for configs that do not belong on this OS,
# or nothing when every config applies.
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
            echo "${LINUX_ONLY_CONFIGS[*]:-}"
        )
    fi
    [ -z "$joined" ] || printf '^(%s)$' "$joined"
}
