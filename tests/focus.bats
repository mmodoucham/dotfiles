#!/usr/bin/env bats

load helpers

setup() {
    # These cases cover macOS behaviour; pin it so CI on Ubuntu runs them too.
    export DOTFILES_OS=macos
    FOCUS="$REPO_ROOT/scripts/focus.sh"
    export XDG_STATE_HOME="$BATS_TEST_TMPDIR/state"
    export FOCUS_TEST_STATUS="$BATS_TEST_TMPDIR/status"
    export FOCUS_TEST_LOG="$BATS_TEST_TMPDIR/log"
    unset FOCUS_TEST_FAIL FOCUS_TEST_STATUS_FAIL FOCUS_TEST_BARRIER
    printf 'off\n' >"$FOCUS_TEST_STATUS"
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    cat >"$BATS_TEST_TMPDIR/bin/shortcuts" <<'STUB'
#!/bin/bash
printf '%s\n' "$2" >>"$FOCUS_TEST_LOG"
[ "${FOCUS_TEST_FAIL:-}" = "$2" ] && exit 7
case "$2" in
    'Focus Status')
        [ "${FOCUS_TEST_STATUS_FAIL:-0}" = 1 ] && exit 8
        cat "$FOCUS_TEST_STATUS" ;;
    'DND On')
        if [ -n "${FOCUS_TEST_BARRIER:-}" ]; then
            touch "$FOCUS_TEST_BARRIER.entered"
            for ((i=0; i<40; i++)); do
                [ ! -e "$FOCUS_TEST_BARRIER.release" ] || break
                sleep 0.05
            done
            [ -e "$FOCUS_TEST_BARRIER.release" ] || exit 10
        fi
        printf 'Do Not Disturb\n' >"$FOCUS_TEST_STATUS" ;;
    'Focus Coding') printf 'Coding\n' >"$FOCUS_TEST_STATUS" ;;
    'DND Off' | 'Focus Off') printf 'off\n' >"$FOCUS_TEST_STATUS" ;;
    *) exit 9 ;;
esac
STUB
    chmod +x "$BATS_TEST_TMPDIR/bin/shortcuts"
    export PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin:/usr/sbin:/sbin"
}

@test "focus: owned call Focus is released when the call ends" {
    run bash "$FOCUS" call-start
    [ "$status" -eq 0 ]
    [ "$(cat "$FOCUS_TEST_STATUS")" = 'Do Not Disturb' ]
    run bash "$FOCUS" call-end
    [ "$status" -eq 0 ]
    [ "$(cat "$FOCUS_TEST_STATUS")" = off ]
    [ ! -e "$XDG_STATE_HOME/dotfiles/focus/owner" ]
}

@test "focus: a pre-existing manual Focus survives a call" {
    printf 'Coding\n' >"$FOCUS_TEST_STATUS"
    run bash "$FOCUS" call-start
    [ "$status" -eq 0 ]
    run bash "$FOCUS" call-end
    [ "$status" -eq 0 ]
    [ "$(cat "$FOCUS_TEST_STATUS")" = Coding ]
    run grep -E 'DND On|DND Off' "$FOCUS_TEST_LOG"
    [ "$status" -eq 1 ]
}

@test "focus: manual coding during a call invalidates automatic ownership" {
    run bash "$FOCUS" call-start
    [ "$status" -eq 0 ]
    run bash "$FOCUS" coding
    [ "$status" -eq 0 ]
    run bash "$FOCUS" call-end
    [ "$status" -eq 0 ]
    [ "$(cat "$FOCUS_TEST_STATUS")" = Coding ]
}

@test "focus: manual off suppresses automatic reactivation until call end" {
    run bash "$FOCUS" call-start
    [ "$status" -eq 0 ]
    run bash "$FOCUS" off
    [ "$status" -eq 0 ]
    run bash "$FOCUS" call-start
    [ "$status" -eq 0 ]
    [ "$(cat "$FOCUS_TEST_STATUS")" = off ]
    run bash "$FOCUS" call-end
    [ "$status" -eq 0 ]
    run bash "$FOCUS" call-start
    [ "$status" -eq 0 ]
    [ "$(cat "$FOCUS_TEST_STATUS")" = 'Do Not Disturb' ]
}

@test "focus: external mode changes are preserved and clear ownership" {
    run bash "$FOCUS" call-start
    [ "$status" -eq 0 ]
    printf 'Personal\n' >"$FOCUS_TEST_STATUS"
    run bash "$FOCUS" call-end
    [ "$status" -eq 0 ]
    [ "$(cat "$FOCUS_TEST_STATUS")" = Personal ]
    [ ! -e "$XDG_STATE_HOME/dotfiles/focus/owner" ]
}

@test "focus: unavailable or empty status cannot enable automatic Focus" {
    export FOCUS_TEST_STATUS_FAIL=1
    run bash "$FOCUS" call-start
    [ "$status" -ne 0 ]
    unset FOCUS_TEST_STATUS_FAIL
    : >"$FOCUS_TEST_STATUS"
    run bash "$FOCUS" call-start
    [ "$status" -ne 0 ]
    run grep -Fx 'DND On' "$FOCUS_TEST_LOG"
    [ "$status" -eq 1 ]
}

@test "focus: failures are visible and never claim success" {
    export FOCUS_TEST_FAIL='Focus Coding'
    run bash "$FOCUS" coding
    [ "$status" -ne 0 ]
    [[ "$output" != *'Coding Focus enabled'* ]]
    [ ! -d "$XDG_STATE_HOME/dotfiles/focus/lock" ]
}

@test "focus: failed release retains ownership for a later retry" {
    run bash "$FOCUS" call-start
    [ "$status" -eq 0 ]
    export FOCUS_TEST_FAIL='DND Off'
    run bash "$FOCUS" call-end
    [ "$status" -ne 0 ]
    [ -f "$XDG_STATE_HOME/dotfiles/focus/owner" ]
    unset FOCUS_TEST_FAIL
    run bash "$FOCUS" call-end
    [ "$status" -eq 0 ]
    [ "$(cat "$FOCUS_TEST_STATUS")" = off ]
}

@test "focus: repeated call polls do not enable Focus repeatedly" {
    run bash "$FOCUS" call-start
    [ "$status" -eq 0 ]
    run bash "$FOCUS" call-start
    [ "$status" -eq 0 ]
    [ "$(grep -c '^DND On$' "$FOCUS_TEST_LOG")" -eq 1 ]
}

@test "focus: invalid actions do not create state" {
    run bash "$FOCUS" invalid
    [ "$status" -ne 0 ]
    [ ! -e "$XDG_STATE_HOME" ]
}

@test "focus: queued manual intent wins over an in-flight automatic change" {
    export FOCUS_TEST_BARRIER="$BATS_TEST_TMPDIR/barrier"
    bash "$FOCUS" call-start >"$BATS_TEST_TMPDIR/auto-output" 2>&1 &
    local auto_pid=$!
    for ((i = 0; i < 30; i++)); do
        [ ! -e "$FOCUS_TEST_BARRIER.entered" ] || break
        sleep 0.05
    done
    [ -e "$FOCUS_TEST_BARRIER.entered" ]
    bash "$FOCUS" coding >"$BATS_TEST_TMPDIR/manual-output" 2>&1 &
    local manual_pid=$!
    touch "$FOCUS_TEST_BARRIER.release"
    wait "$auto_pid"
    wait "$manual_pid"
    run bash "$FOCUS" call-end
    [ "$status" -eq 0 ]
    [ "$(cat "$FOCUS_TEST_STATUS")" = Coding ]
    [ ! -e "$XDG_STATE_HOME/dotfiles/focus/owner" ]
}

@test "focus: stale locks fail clearly without changing Focus" {
    mkdir -p "$XDG_STATE_HOME/dotfiles/focus/lock"
    run bash "$FOCUS" coding
    [ "$status" -ne 0 ]
    [[ "$output" == *'busy or stale lock'* ]]
    [ "$(cat "$FOCUS_TEST_STATUS")" = off ]
}
