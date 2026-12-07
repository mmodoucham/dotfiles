#!/usr/bin/env bats

load helpers

setup() {
    # Pin the platform so CI on Ubuntu exercises the Hammerspoon link too.
    export DOTFILES_OS=macos
    COMMAND_LINKER="$REPO_ROOT/scripts/link-commands.sh"
    TEST_HOME="$BATS_TEST_TMPDIR/home with spaces"
    mkdir -p "$TEST_HOME/.local/bin"
}

@test "command links: install and rerun resolve project and theme entry points" {
    run env HOME="$TEST_HOME" bash "$COMMAND_LINKER"
    [ "$status" -eq 0 ]
    [ "$(readlink "$TEST_HOME/.local/bin/project")" = "$REPO_ROOT/scripts/project.sh" ]
    [ "$(readlink "$TEST_HOME/.local/bin/dotfiles-focus")" = "$REPO_ROOT/scripts/focus.sh" ]
    [ "$(readlink "$TEST_HOME/.hammerspoon")" = "$REPO_ROOT/config/hammerspoon" ]
    [ "$(readlink "$TEST_HOME/.local/bin/theme-switch")" = "$REPO_ROOT/config/theme/switch.sh" ]
    run env HOME="$TEST_HOME" bash "$COMMAND_LINKER"
    [ "$status" -eq 0 ]
}

@test "command links: preserve an existing Hammerspoon configuration" {
    mkdir -p "$TEST_HOME/.hammerspoon"
    printf 'personal config\n' >"$TEST_HOME/.hammerspoon/init.lua"
    run env HOME="$TEST_HOME" bash "$COMMAND_LINKER"
    [ "$status" -ne 0 ]
    [[ "$output" == *"Refusing to replace"* ]]
    [ "$(cat "$TEST_HOME/.hammerspoon/init.lua")" = 'personal config' ]
    [ ! -e "$TEST_HOME/.local/bin/project" ]
}

@test "command links: preserve existing regular files" {
    printf 'personal command\n' >"$TEST_HOME/.local/bin/project"
    run env HOME="$TEST_HOME" bash "$COMMAND_LINKER"
    [ "$status" -ne 0 ]
    [[ "$output" == *"Refusing to replace"* ]]
    [ ! -L "$TEST_HOME/.local/bin/project" ]
    [ "$(cat "$TEST_HOME/.local/bin/project")" = "personal command" ]
}

@test "command links: removal only unlinks commands owned by this checkout" {
    ln -s "$REPO_ROOT/scripts/project.sh" "$TEST_HOME/.local/bin/project"
    ln -s /other/theme-switch "$TEST_HOME/.local/bin/theme-switch"
    run env HOME="$TEST_HOME" bash "$COMMAND_LINKER" --remove
    [ "$status" -eq 0 ]
    [ ! -L "$TEST_HOME/.local/bin/project" ]
    [ "$(readlink "$TEST_HOME/.local/bin/theme-switch")" = /other/theme-switch ]
}

@test "command links: preserve unrelated and dangling symlinks" {
    printf 'other tool\n' >"$TEST_HOME/other-tool"
    ln -s "$TEST_HOME/other-tool" "$TEST_HOME/.local/bin/project"
    run env HOME="$TEST_HOME" bash "$COMMAND_LINKER"
    [ "$status" -ne 0 ]
    [[ "$output" == *"Refusing to replace"* ]]
    [ "$(readlink "$TEST_HOME/.local/bin/project")" = "$TEST_HOME/other-tool" ]
    rm "$TEST_HOME/other-tool"
    run env HOME="$TEST_HOME" bash "$COMMAND_LINKER"
    [ "$status" -ne 0 ]
    [ "$(readlink "$TEST_HOME/.local/bin/project")" = "$TEST_HOME/other-tool" ]
}

@test "command links: accept a link that reaches the same file through another path" {
    ln -s "$REPO_ROOT" "$BATS_TEST_TMPDIR/alias-checkout"
    ln -s "$BATS_TEST_TMPDIR/alias-checkout/config/theme/switch.sh" "$TEST_HOME/.local/bin/theme-switch"
    run env HOME="$TEST_HOME" bash "$COMMAND_LINKER"
    [ "$status" -eq 0 ]
    [ "$(readlink "$TEST_HOME/.local/bin/theme-switch")" = "$REPO_ROOT/config/theme/switch.sh" ]
    [ -L "$TEST_HOME/.local/bin/project" ]
}
