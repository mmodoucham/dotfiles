#!/usr/bin/env bats

load helpers

setup() {
    export SETUP_LOG="$BATS_TEST_TMPDIR/commands"
    export TMPDIR="$BATS_TEST_TMPDIR/tmp"
    export XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/config"
    mkdir -p "$BATS_TEST_TMPDIR/bin" "$TMPDIR" "$XDG_CONFIG_HOME/tmux/plugins/tpm/bin"
    export PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin:/usr/sbin:/sbin"
    printf '# test config\n' >"$XDG_CONFIG_HOME/tmux/tmux.conf"
    cat >"$BATS_TEST_TMPDIR/bin/tmux" <<'STUB'
#!/bin/bash
printf '%s\n' "$*" >>"$SETUP_LOG"
[ "$1" = -S ] || exit 90
[ "$3" = source-file ] && [ "${FAIL_SOURCE:-0}" = 1 ] && exit 8
exit 0
STUB
    cat >"$XDG_CONFIG_HOME/tmux/plugins/tpm/bin/install_plugins" <<'STUB'
#!/bin/bash
tmux display-message -p '#S'
exit "${FAIL_INSTALL:-0}"
STUB
    chmod +x "$BATS_TEST_TMPDIR/bin/tmux" "$XDG_CONFIG_HOME/tmux/plugins/tpm/bin/install_plugins"
    export TMUX="/user/live/socket,123,0"
}

@test "tmux bootstrap and TPM use only an isolated socket and clean up" {
    run bash "$REPO_ROOT/scripts/setup-tmux.sh"
    [ "$status" -eq 0 ]
    grep -q 'display-message' "$SETUP_LOG"
    grep -q 'kill-server' "$SETUP_LOG"
    run grep -q '/user/live/socket' "$SETUP_LOG"
    [ "$status" -eq 1 ]
    [ "$(find "$TMPDIR" -mindepth 1 | wc -l | tr -d ' ')" -eq 0 ]
}

@test "tmux bootstrap cleans up and fails when plugin installation fails" {
    export FAIL_INSTALL=7
    run bash "$REPO_ROOT/scripts/setup-tmux.sh"
    [ "$status" -ne 0 ]
    grep -q 'kill-server' "$SETUP_LOG"
    [ "$(find "$TMPDIR" -mindepth 1 | wc -l | tr -d ' ')" -eq 0 ]
}

@test "tmux bootstrap stops and cleans up when config loading fails" {
    export FAIL_SOURCE=1
    run bash "$REPO_ROOT/scripts/setup-tmux.sh"
    [ "$status" -ne 0 ]
    grep -q 'kill-server' "$SETUP_LOG"
    run grep -q 'display-message' "$SETUP_LOG"
    [ "$status" -eq 1 ]
}

@test "tmux bootstrap parses config without executing plugin restore hooks" {
    run bash "$REPO_ROOT/scripts/setup-tmux.sh"
    [ "$status" -eq 0 ]
    grep -q 'source-file -n ' "$SETUP_LOG"
    grep -q "set-environment -g TMUX_PLUGIN_MANAGER_PATH $XDG_CONFIG_HOME/tmux/plugins" "$SETUP_LOG"
}

@test "SbarLua failure cleans its unique build directory" {
    cat >"$BATS_TEST_TMPDIR/bin/git" <<'STUB'
#!/bin/bash
printf '%s\n' "$*" >>"$SETUP_LOG"
mkdir -p "$3"
STUB
    printf '#!/bin/bash\nexit 7\n' >"$BATS_TEST_TMPDIR/bin/make"
    chmod +x "$BATS_TEST_TMPDIR/bin/git" "$BATS_TEST_TMPDIR/bin/make"
    run bash "$REPO_ROOT/scripts/setup-sbarlua.sh"
    [ "$status" -ne 0 ]
    grep -q "$TMPDIR" "$SETUP_LOG"
    [ "$(find "$TMPDIR" -mindepth 1 | wc -l | tr -d ' ')" -eq 0 ]
}

@test "setup stops after Brew bundle failure before building or changing configs" {
    local test_home="$BATS_TEST_TMPDIR/home"
    mkdir -p "$test_home/.config/tmux"
    echo original >"$test_home/.config/tmux/tmux.conf"
    cat >"$BATS_TEST_TMPDIR/bin/brew" <<'STUB'
#!/bin/bash
case "$*" in
    'bundle install '*) exit 7 ;;
esac
exit 0
STUB
    printf '#!/bin/bash\nexit 0\n' >"$BATS_TEST_TMPDIR/bin/sudo"
    printf '#!/bin/bash\necho git >>"$SETUP_LOG"; exit 1\n' >"$BATS_TEST_TMPDIR/bin/git"
    chmod +x "$BATS_TEST_TMPDIR/bin/brew" "$BATS_TEST_TMPDIR/bin/sudo" "$BATS_TEST_TMPDIR/bin/git"
    run env HOME="$test_home" DOTFILES_OS=macos bash "$REPO_ROOT/scripts/setup.sh"
    [ "$status" -ne 0 ]
    [[ "$output" == *"Brew bundle failed"* ]]
    [ "$(cat "$test_home/.config/tmux/tmux.conf")" = original ]
    [ ! -e "$SETUP_LOG" ]
}
