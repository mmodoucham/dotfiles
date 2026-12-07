#!/usr/bin/env bats

load helpers

setup() {
    export MAINTENANCE_LOG="$BATS_TEST_TMPDIR/commands"
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    export PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin:/usr/sbin:/sbin"
}

stub() {
    printf '#!/bin/bash\n%s\n' "$2" >"$BATS_TEST_TMPDIR/bin/$1"
    chmod +x "$BATS_TEST_TMPDIR/bin/$1"
}

@test "check propagates a failed pre-commit run without claiming it is missing" {
    stub pre-commit 'exit 7'
    run make -C "$REPO_ROOT" check
    [ "$status" -ne 0 ]
    [[ "$output" != *"pre-commit not installed"* ]]
}

@test "check fails with actionable output when pre-commit is missing" {
    run make -C "$REPO_ROOT" check
    [ "$status" -ne 0 ]
    [[ "$output" == *"pre-commit"* ]]
}

@test "fmt propagates formatter failures" {
    stub shfmt 'exit 9'
    stub stylua 'exit 0'
    run make -C "$REPO_ROOT" fmt
    [ "$status" -ne 0 ]
}

@test "reload reports absent optional tools as skipped" {
    run make -C "$REPO_ROOT" reload
    [ "$status" -eq 0 ]
    [[ "$output" == *"skipped"* ]]
    [[ "$output" != *"reloaded:"* ]]
}

@test "reload attempts other components but returns failure for a failed reload" {
    stub sketchybar 'echo failed >&2; exit 4'
    stub tmux 'echo "tmux $*" >>"$MAINTENANCE_LOG"; exit 0'
    stub brew 'echo "brew $*" >>"$MAINTENANCE_LOG"; exit 0'
    run make -C "$REPO_ROOT" reload
    [ "$status" -ne 0 ]
    grep -q 'tmux source-file' "$MAINTENANCE_LOG"
    grep -q 'brew services restart borders' "$MAINTENANCE_LOG"
}

@test "reload refreshes Hyprland, Waybar and mako inside a Hyprland session" {
    stub hyprctl 'echo "hyprctl $*" >>"$MAINTENANCE_LOG"; exit 0'
    stub pgrep 'exit 0'
    stub pkill 'echo "pkill $*" >>"$MAINTENANCE_LOG"; exit 0'
    stub makoctl 'echo "makoctl $*" >>"$MAINTENANCE_LOG"; exit 0'
    run env HYPRLAND_INSTANCE_SIGNATURE=test make -C "$REPO_ROOT" reload
    [ "$status" -eq 0 ]
    grep -q 'hyprctl reload' "$MAINTENANCE_LOG"
    grep -q 'pkill -SIGUSR2 waybar' "$MAINTENANCE_LOG"
    grep -q 'makoctl reload' "$MAINTENANCE_LOG"
}

@test "syntax checker parses every supplied file with its own shell" {
    printf '#!/bin/bash\necho valid\n' >"$BATS_TEST_TMPDIR/first.sh"
    printf '#!/bin/bash\nif then\n' >"$BATS_TEST_TMPDIR/second.sh"
    run bash "$REPO_ROOT/scripts/check-shell.sh" "$BATS_TEST_TMPDIR/first.sh" "$BATS_TEST_TMPDIR/second.sh"
    [ "$status" -ne 0 ]
    [[ "$output" == *"second.sh"* ]]
    printf 'for item (one two) print $item\n' >"$BATS_TEST_TMPDIR/.zshrc"
    run bash "$REPO_ROOT/scripts/check-shell.sh" "$BATS_TEST_TMPDIR/.zshrc"
    [ "$status" -eq 0 ]
}

@test "syntax checker uses Zsh for login profiles" {
    printf 'for item (one two) print $item\n' >"$BATS_TEST_TMPDIR/.zprofile"
    run bash "$REPO_ROOT/scripts/check-shell.sh" "$BATS_TEST_TMPDIR/.zprofile"
    [ "$status" -eq 0 ]
}
