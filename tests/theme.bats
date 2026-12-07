#!/usr/bin/env bats

load helpers

setup() {
    setup_theme_sandbox
    THEME="$XDG_CONFIG_HOME/theme"
    # Cycling depends on the exact set of themes; keep a fixed five so imported
    # Omarchy themes don't change the expected order.
    find "$THEME/themes" -name '*.sh' ! -name catppuccin-mocha.sh ! -name kanagawa.sh \
        ! -name rose-pine-moon.sh ! -name tokyo-night.sh ! -name warm-dark.sh -delete
}

@test "theme-list: lists every theme file" {
    run "$THEME/list.sh"
    [ "$status" -eq 0 ]
    for name in catppuccin-mocha kanagawa rose-pine-moon tokyo-night warm-dark; do
        [[ "$output" == *"$name"* ]]
    done
}

@test "theme-list: marks the current theme" {
    echo "kanagawa" >"$THEME/current"
    run "$THEME/list.sh"
    [ "$status" -eq 0 ]
    [[ "$output" == *"current: kanagawa"* ]]
}

@test "theme-cycle: next moves to the following theme in sorted order" {
    echo "kanagawa" >"$THEME/current"
    run "$THEME/cycle.sh" next
    [ "$status" -eq 0 ]
    [ "$output" = "switch:rose-pine-moon" ]
}

@test "theme-cycle: prev wraps around from the first theme" {
    echo "catppuccin-mocha" >"$THEME/current"
    run "$THEME/cycle.sh" prev
    [ "$status" -eq 0 ]
    [ "$output" = "switch:warm-dark" ]
}

@test "theme-cycle: defaults to next when no current theme is set" {
    run "$THEME/cycle.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "switch:kanagawa" ]
}

@test "theme-cycle: rejects an unknown direction" {
    run "$THEME/cycle.sh" sideways
    [ "$status" -eq 1 ]
    [[ "$output" == *"usage: theme-cycle"* ]]
}

@test "theme-switch: rejects an unknown theme" {
    run "$REPO_ROOT/config/theme/switch.sh" not-a-theme
    [ "$status" -eq 1 ]
    [[ "$output" == *"theme 'not-a-theme' not found"* ]]
}

@test "theme-switch: prints usage without fzf and no argument" {
    minimal_path
    run "$REPO_ROOT/config/theme/switch.sh"
    [ "$status" -eq 1 ]
    [[ "$output" == *"usage: theme-switch"* ]]
}
