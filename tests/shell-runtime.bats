#!/usr/bin/env bats

load helpers

setup() {
    export RUNTIME="$REPO_ROOT/config/zsh/runtime.zsh"
    export RUNTIME_LOG="$BATS_TEST_TMPDIR/runtime.log"
    export NVM_DIR="$BATS_TEST_TMPDIR/nvm"
    export HOMEBREW_PREFIX="$BATS_TEST_TMPDIR/brew"
    export RUNTIME_PROJECT="$BATS_TEST_TMPDIR/project"
    export HOME="$BATS_TEST_TMPDIR/home"
    export ZDOTDIR="$HOME"
    mkdir -p "$HOME"
    mkdir -p "$NVM_DIR" "$RUNTIME_PROJECT/nested/deep" "$BATS_TEST_TMPDIR/elsewhere"
    printf '22\n' >"$RUNTIME_PROJECT/.nvmrc"
    cat >"$NVM_DIR/nvm.sh" <<'STUB'
printf 'loaded:%s\n' "$*" >>"$RUNTIME_LOG"
nvm() {
    printf 'nvm:%s\n' "$*" >>"$RUNTIME_LOG"
    if [[ "${NVM_TEST_FAIL:-0}" = 1 ]]; then return 3; fi
    # Arch system nodejs: NVM installed but no default alias configured.
    if [[ "${NVM_TEST_NO_DEFAULT:-0}" = 1 ]]; then
        [[ "$1 $2" = "version default" ]] && { print N/A; return 0; }
        [[ "$1" = use && "$*" = *default* ]] && return 3
    fi
    export RUNTIME_SELECTED="$*"
}
STUB
}

@test "runtime: startup in nested project selects Node once and leaving restores default" {
    run zsh -f -c 'cd "$RUNTIME_PROJECT/nested"; source "$RUNTIME"; cd deep; cd "$RUNTIME_PROJECT"; cd ../elsewhere; print -r -- "$RUNTIME_SELECTED"'
    [ "$status" -eq 0 ]
    [ "$(grep -c '^loaded:' "$RUNTIME_LOG")" -eq 1 ]
    [ "$(grep -c '^nvm:' "$RUNTIME_LOG")" -eq 2 ]
    [[ "$output" == *"use --silent default"* ]]
}

@test "runtime: shell outside projects stays lazy until NVM is requested" {
    run zsh -f -c 'cd "$1"; source "$RUNTIME"; [[ ! -e "$RUNTIME_LOG" ]] || exit 9; nvm current' _ "$BATS_TEST_TMPDIR/elsewhere"
    [ "$status" -eq 0 ]
    grep -q 'nvm:current' "$RUNTIME_LOG"
}

@test "runtime: missing NVM fails clearly without recursive calls" {
    rm "$NVM_DIR/nvm.sh"
    run zsh -f -c 'cd "$1"; source "$RUNTIME"; nvm current' _ "$BATS_TEST_TMPDIR/elsewhere"
    [ "$status" -ne 0 ]
    [[ "$output" == *"NVM is not installed"* ]]
    [[ "$output" != *"maximum nested function"* ]]
}

@test "runtime: missing project version reports install guidance and does not install" {
    export NVM_TEST_FAIL=1
    run zsh -f -c 'cd "$RUNTIME_PROJECT"; source "$RUNTIME"'
    [ "$status" -eq 0 ]
    [[ "$output" == *"nvm install"* ]]
    run grep -q '^nvm:install' "$RUNTIME_LOG"
    [ "$status" -eq 1 ]
}

@test "runtime: changing a version file triggers selection again" {
    run zsh -f -c 'cd "$RUNTIME_PROJECT"; source "$RUNTIME"; print 24 >.nvmrc; cd nested'
    [ "$status" -eq 0 ]
    [ "$(grep -c '^nvm:use' "$RUNTIME_LOG")" -eq 2 ]
}

@test "runtime: Homebrew NVM fallback is supported" {
    mkdir -p "$HOMEBREW_PREFIX/opt/nvm"
    mv "$NVM_DIR/nvm.sh" "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
    run zsh -f -c 'cd "$RUNTIME_PROJECT"; source "$RUNTIME"'
    [ "$status" -eq 0 ]
    grep -q '^nvm:use' "$RUNTIME_LOG"
}

@test "runtime: first Node command outside projects selects default lazily" {
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    printf '#!/bin/sh\nprintf "selected:%%s\\n" "$RUNTIME_SELECTED"\n' >"$BATS_TEST_TMPDIR/bin/node"
    chmod +x "$BATS_TEST_TMPDIR/bin/node"
    run env PATH="$BATS_TEST_TMPDIR/bin:$PATH" zsh -f -c 'cd "$1"; source "$RUNTIME"; node --version' _ "$BATS_TEST_TMPDIR/elsewhere"
    [ "$status" -eq 0 ]
    [[ "$output" == *"selected:use --silent default"* ]]
}

@test "runtime: sourcing twice preserves the real NVM function" {
    run zsh -f -c 'cd "$RUNTIME_PROJECT"; source "$RUNTIME"; source "$RUNTIME"; nvm current'
    [ "$status" -eq 0 ]
    [ "$(grep -c '^loaded:' "$RUNTIME_LOG")" -eq 1 ]
    grep -q '^nvm:current' "$RUNTIME_LOG"
}

@test "runtime: Node falls back to PATH when NVM is not installed" {
    rm "$NVM_DIR/nvm.sh"
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    printf '#!/bin/sh\necho native-node\n' >"$BATS_TEST_TMPDIR/bin/node"
    chmod +x "$BATS_TEST_TMPDIR/bin/node"
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" zsh -f -c 'cd "$1"; source "$RUNTIME"; node --version' _ "$BATS_TEST_TMPDIR/elsewhere"
    [ "$status" -eq 0 ]
    [ "$output" = native-node ]
}

@test "runtime: leaving a project without an NVM default restores system Node quietly" {
    export NVM_TEST_NO_DEFAULT=1
    run zsh -f -c 'cd "$RUNTIME_PROJECT"; source "$RUNTIME"; cd ../elsewhere; cd /; cd "$1"' _ "$BATS_TEST_TMPDIR/elsewhere"
    [ "$status" -eq 0 ]
    [[ "$output" != *"Could not restore"* ]]
    [ "$(grep -c '^nvm:deactivate' "$RUNTIME_LOG")" -eq 1 ]
}

@test "runtime: entering a project without NVM stays quiet (mise on Omarchy)" {
    rm "$NVM_DIR/nvm.sh"
    run env PATH=/usr/bin:/bin zsh -f -c 'cd "$RUNTIME_PROJECT"; source "$RUNTIME"; cd nested; cd ../../elsewhere'
    [ "$status" -eq 0 ]
    [ -z "$output" ]
}

@test "profile-shell: rejects invalid repetition count without starting a shell" {
    run bash "$REPO_ROOT/scripts/profile-shell.sh" nope
    [ "$status" -ne 0 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "profile-shell: reports each requested startup and its average" {
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    printf '#!/bin/sh\nprintf "started\\n" >>"$RUNTIME_LOG"\n' >"$BATS_TEST_TMPDIR/bin/zsh"
    chmod +x "$BATS_TEST_TMPDIR/bin/zsh"
    run env PATH="$BATS_TEST_TMPDIR/bin:$PATH" bash "$REPO_ROOT/scripts/profile-shell.sh" 2
    [ "$status" -eq 0 ]
    [ "$(wc -l <"$RUNTIME_LOG" | tr -d ' ')" -eq 2 ]
    [[ "$output" == *"Average startup:"* ]]
}
