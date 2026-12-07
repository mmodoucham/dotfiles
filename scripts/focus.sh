#!/usr/bin/env bash
# Coordinate manual Focus requests and automatic call ownership.
set -euo pipefail

fail() {
    printf 'focus: %s\n' "$*" >&2
    exit 1
}
[ "$#" -eq 1 ] || fail 'Usage: dotfiles-focus {coding|off|call-start|call-end}'
action=$1
case "$action" in
    coding | off | call-start | call-end) ;;
    *) fail "Unknown action: $action" ;;
esac
case "${DOTFILES_OS:-$(uname -s)}" in
    Darwin | macos) FOCUS_OS=macos ;;
    *) FOCUS_OS=linux ;;
esac
if [ "$FOCUS_OS" = macos ]; then
    command -v shortcuts >/dev/null 2>&1 || fail 'The macOS shortcuts command is required.'
else
    command -v makoctl >/dev/null 2>&1 || fail 'makoctl is required (mako notification daemon).'
fi

umask 077
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/focus"
mkdir -p "$state_dir"
attempt=0
until mkdir "$state_dir/lock" 2>/dev/null; do
    attempt=$((attempt + 1))
    [ "$attempt" -lt 30 ] || fail "Controller busy or stale lock at $state_dir/lock; retry, or remove the lock after checking its pid."
    sleep 0.1
done
cleanup() {
    rm -f "$state_dir/lock/pid"
    rmdir "$state_dir/lock"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
printf '%s\n' "$$" >"$state_dir/lock/pid"

# Linux: macOS Focus shortcuts map onto mako's do-not-disturb mode.
run_shortcut_linux() {
    case "$1" in
        'Focus Coding' | 'DND On') makoctl mode -a do-not-disturb >/dev/null ;;
        'Focus Off' | 'DND Off') makoctl mode -r do-not-disturb >/dev/null ;;
        *) fail "Unknown Focus action: $1" ;;
    esac || fail "makoctl failed for '$1'."
}

run_shortcut() {
    if [ "$FOCUS_OS" = linux ]; then
        run_shortcut_linux "$1"
        return
    fi
    shortcuts run "$1" || fail "Shortcut '$1' failed. Check its definition in Shortcuts."
}

focus_status() {
    local current
    if [ "$FOCUS_OS" = linux ]; then
        if makoctl mode | grep -Fxq do-not-disturb; then printf 'do-not-disturb'; else printf 'off'; fi
        return
    fi
    current=$(shortcuts run 'Focus Status') || fail "Cannot read Focus. Create the 'Focus Status' shortcut; automatic changes were skipped."
    current=${current%$'\r'}
    [ -n "$current" ] && [[ "$current" != *$'\n'* ]] || fail "Focus Status must return a Focus name or the literal 'off'."
    printf '%s' "$current"
}

case "$action" in
    coding | off)
        # Manual intent takes precedence even if its Shortcut subsequently fails.
        rm -f "$state_dir/owner"
        : >"$state_dir/manual"
        if [ "$action" = coding ]; then
            run_shortcut 'Focus Coding'
            echo 'Coding Focus enabled'
        else
            run_shortcut 'Focus Off'
            echo 'Focus disabled'
        fi
        ;;
    call-start)
        # Polling is idempotent and cannot reverse a manual request mid-call.
        [ ! -e "$state_dir/call" ] && [ ! -e "$state_dir/manual" ] || exit 0
        current=$(focus_status)
        if [ "$current" != off ]; then
            : >"$state_dir/call"
            echo "Call Focus skipped: '$current' is already active"
            exit 0
        fi
        run_shortcut 'DND On'
        current=$(focus_status)
        [ "$current" != off ] || fail 'DND On did not enable Focus; ownership was not claimed.'
        printf '%s\n' "$current" >"$state_dir/owner"
        : >"$state_dir/call"
        echo 'Call Focus enabled'
        ;;
    call-end)
        if [ -f "$state_dir/owner" ]; then
            owned=$(cat "$state_dir/owner")
            current=$(focus_status)
            if [ "$current" = "$owned" ]; then
                # Leave ownership intact on failure so the next poll can retry.
                run_shortcut 'DND Off'
                echo 'Call Focus released'
            else
                echo 'Call Focus ownership released; current Focus was changed externally'
            fi
            rm -f "$state_dir/owner"
        fi
        rm -f "$state_dir/call" "$state_dir/manual"
        ;;
esac
