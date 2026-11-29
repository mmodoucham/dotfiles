#!/usr/bin/env bats

load helpers

setup() {
    SHORTCUTS="$REPO_ROOT/scripts/shortcuts.py"
    FIXTURE="$BATS_TEST_TMPDIR/repo"
    mkdir -p "$FIXTURE/config/aerospace" "$FIXTURE/config/tmux" "$FIXTURE/config/zed" "$FIXTURE/docs"
    cat >"$FIXTURE/config/aerospace/aerospace.toml" <<'CONFIG'
[mode.main.binding]
cmd-ctrl-alt-n = 'focus-monitor --wrap-around next'
[mode.service.binding]
c = ['exec-and-forget echo "a|b"', 'mode main']
CONFIG
    cat >"$FIXTURE/config/tmux/tmux.conf" <<'CONFIG'
set-option -g prefix C-s
bind-key f display-popup "project"
bind-key -n C-h select-pane -L
if-shell "test -f optional" \
    "source-file optional"
CONFIG
    printf '[{"context":"Workspace","bindings":{"cmd-shift-r":"command_palette::Toggle"}}]\n' >"$FIXTURE/config/zed/keymap.json"
}

@test "shortcuts: render configured modes, tmux prefix and Zed bindings" {
    run python3 "$SHORTCUTS" --root "$FIXTURE"
    [ "$status" -eq 0 ]
    [[ "$output" == *"AeroSpace: service"* ]]
    [[ "$output" == *"cmd-ctrl-alt-n"*"focus-monitor --wrap-around next"* ]]
    [[ "$output" == *"Prefix (C-s) + f"* ]]
    [[ "$output" == *"cmd-shift-r"*"command_palette::Toggle"* ]]
    [ ! -e "$FIXTURE/docs/shortcuts.md" ]
}

@test "shortcuts: escape commands that would break Markdown tables" {
    run python3 "$SHORTCUTS" --root "$FIXTURE"
    [ "$status" -eq 0 ]
    [[ "$output" == *'a&#124;b'* ]]
    [[ "$output" != *'a|b'* ]]
}

@test "shortcuts: check detects config drift and write repairs it" {
    run python3 "$SHORTCUTS" --root "$FIXTURE" --write
    [ "$status" -eq 0 ]
    run python3 "$SHORTCUTS" --root "$FIXTURE" --check
    [ "$status" -eq 0 ]
    printf '\nbind-key p previous-window\n' >>"$FIXTURE/config/tmux/tmux.conf"
    run python3 "$SHORTCUTS" --root "$FIXTURE" --check
    [ "$status" -eq 1 ]
    [[ "$output" == *"make shortcuts"* ]]
    run python3 "$SHORTCUTS" --root "$FIXTURE" --write
    [ "$status" -eq 0 ]
    run python3 "$SHORTCUTS" --root "$FIXTURE" --check
    [ "$status" -eq 0 ]
}

@test "shortcuts: missing reference fails check with repair command" {
    run python3 "$SHORTCUTS" --root "$FIXTURE" --check
    [ "$status" -eq 1 ]
    [[ "$output" == *"make shortcuts"* ]]
}

@test "shortcuts: optional Hammerspoon literal toggle bindings are included" {
    mkdir -p "$FIXTURE/config/hammerspoon"
    cat >"$FIXTURE/config/hammerspoon/toggle_apps.lua" <<'CONFIG'
local MEH_SHIFT = { "cmd", "ctrl", "alt", "shift" }
local bindings = {
    ["return"] = "Ghostty",
    z = "Zed",
}
CONFIG
    run python3 "$SHORTCUTS" --root "$FIXTURE"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Hammerspoon"*"CapsLock + Shift + return"*"Ghostty"* ]]
}

@test "shortcuts: Hammerspoon modifier changes affect the reference" {
    mkdir -p "$FIXTURE/config/hammerspoon"
    cat >"$FIXTURE/config/hammerspoon/toggle_apps.lua" <<'CONFIG'
local MEH_SHIFT = { "cmd", "shift" }
local bindings = {
    z = "Zed",
}
CONFIG
    run python3 "$SHORTCUTS" --root "$FIXTURE"
    [ "$status" -eq 0 ]
    [[ "$output" == *"cmd + shift + z"* ]]
    [[ "$output" != *"CapsLock + Shift + z"* ]]
}
