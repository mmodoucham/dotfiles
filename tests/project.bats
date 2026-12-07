#!/usr/bin/env bats

load helpers

setup() {
    # These cases cover macOS behaviour; pin it so CI on Ubuntu runs them too.
    export DOTFILES_OS=macos
    PROJECT="$REPO_ROOT/scripts/project.sh"
    export PROJECT_TEST_HOME="$BATS_TEST_TMPDIR/home"
    export HOME="$PROJECT_TEST_HOME"
    export XDG_CONFIG_HOME="$HOME/.config"
    export PROJECT_LOG="$BATS_TEST_TMPDIR/commands"
    export PROJECT_OPEN_LOG="$BATS_TEST_TMPDIR/open-file"
    export PROJECT_EDITOR=zed
    export TMUX=test-session
    unset PROJECT_ROOTS_FILE PROJECT_TEST_EXISTS PROJECT_TEST_EDITOR_FAIL PROJECT_TEST_TMUX_FAIL PROJECT_TEST_PICK PROJECT_TEST_PICK_STATUS PROJECT_TEST_CLAUDE_EXISTS
    mkdir -p "$HOME/Documents/projects" "$BATS_TEST_TMPDIR/bin"
    HOME="$(cd "$HOME" && pwd -P)"
    cat >"$BATS_TEST_TMPDIR/bin/tmux" <<'STUB'
#!/bin/bash
printf 'tmux' >> "$PROJECT_LOG"
printf ' <%s>' "$@" >> "$PROJECT_LOG"
printf '\n' >> "$PROJECT_LOG"
case "$1" in
    has-session) exit "${PROJECT_TEST_EXISTS:-1}" ;;
    new-session) exit "${PROJECT_TEST_TMUX_FAIL:-0}" ;;
    list-windows) [ "${PROJECT_TEST_CLAUDE_EXISTS:-0}" = 1 ] && echo claude; exit 0 ;;
esac
STUB
    cat >"$BATS_TEST_TMPDIR/bin/zed" <<'STUB'
#!/bin/bash
printf 'zed <%s>\n' "$*" >> "$PROJECT_LOG"
exit "${PROJECT_TEST_EDITOR_FAIL:-0}"
STUB
    cat >"$BATS_TEST_TMPDIR/bin/fzf" <<'STUB'
#!/bin/bash
cat > "$PROJECT_LOG.picker"
printf '%s\n' "${PROJECT_TEST_PICK:-}"
exit "${PROJECT_TEST_PICK_STATUS:-0}"
STUB
    cat >"$BATS_TEST_TMPDIR/bin/open" <<'STUB'
#!/bin/bash
printf '%s\n' "${@: -1}" > "$PROJECT_OPEN_LOG"
STUB
    printf '#!/bin/bash\nexit 0\n' >"$BATS_TEST_TMPDIR/bin/claude"
    chmod +x "$BATS_TEST_TMPDIR/bin/"*
    export PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin:/usr/sbin:/sbin"
}

@test "project: distinct same-named directories get distinct sessions" {
    mkdir -p "$HOME/a/frontend" "$HOME/b/frontend"
    run bash "$PROJECT" --no-editor --no-attach "$HOME/a/frontend"
    [ "$status" -eq 0 ]
    run bash "$PROJECT" --no-editor --no-attach "$HOME/b/frontend"
    [ "$status" -eq 0 ]
    [ "$(grep '<new-session>' "$PROJECT_LOG" | sed -E 's/.*<-s> <([^>]+)>.*/\1/' | sort -u | wc -l | tr -d ' ')" -eq 2 ]
}

@test "project: canonical paths reuse exact sessions and open the editor" {
    mkdir -p "$HOME/my project"
    ln -s "$HOME/my project" "$HOME/shortcut"
    export PROJECT_TEST_EXISTS=0
    run bash "$PROJECT" "$HOME/shortcut"
    [ "$status" -eq 0 ]
    run grep -q '<new-session>' "$PROJECT_LOG"
    [ "$status" -eq 1 ]
    grep -Fq "zed <$HOME/my project>" "$PROJECT_LOG"
    grep -Eq '<switch-client> <-t> <=my_project-[a-f0-9]+>' "$PROJECT_LOG"
}

@test "project: shell metacharacters in paths remain data" {
    local path="$HOME/project \$(touch INJECTED); 'quote'"
    mkdir -p "$path"
    run bash "$PROJECT" --no-attach "$path"
    [ "$status" -eq 0 ]
    grep -Fq "<-c> <$path>" "$PROJECT_LOG"
    grep -Fq "zed <$path>" "$PROJECT_LOG"
    [ ! -e "$REPO_ROOT/INJECTED" ]
}

@test "project: local roots drive picker and ignore dependency directories" {
    mkdir -p "$XDG_CONFIG_HOME/projects" "$HOME/work/demo/node_modules/dependency"
    printf '# Local projects\n\n~/work\n' >"$XDG_CONFIG_HOME/projects/roots.local"
    export PROJECT_TEST_PICK="$HOME/work/demo"
    run bash "$PROJECT" --no-editor --no-attach
    [ "$status" -eq 0 ]
    grep -Fxq "$HOME/work/demo" "$PROJECT_LOG.picker"
    run grep -q node_modules "$PROJECT_LOG.picker"
    [ "$status" -eq 1 ]
}

@test "project: cancellation has no launch side effects" {
    export PROJECT_TEST_PICK_STATUS=130
    run bash "$PROJECT" --no-editor
    [ "$status" -eq 0 ]
    [ ! -e "$PROJECT_LOG" ]
}

@test "project: picker errors propagate" {
    export PROJECT_TEST_PICK_STATUS=2
    run bash "$PROJECT" --no-editor
    [ "$status" -ne 0 ]
    [ ! -e "$PROJECT_LOG" ]
}

@test "project: missing paths and extra arguments fail without launching" {
    run bash "$PROJECT" "$HOME/missing"
    [ "$status" -ne 0 ]
    run bash "$PROJECT" "$HOME" "$HOME"
    [ "$status" -ne 0 ]
    [ ! -e "$PROJECT_LOG" ]
}

@test "project: editor failure propagates without attaching" {
    export PROJECT_TEST_EDITOR_FAIL=7
    run bash "$PROJECT" "$HOME"
    [ "$status" -ne 0 ]
    run grep -q '<switch-client>' "$PROJECT_LOG"
    [ "$status" -eq 1 ]
}

@test "project: session creation failure stops editor and attach" {
    export PROJECT_TEST_TMUX_FAIL=8
    run bash "$PROJECT" "$HOME"
    [ "$status" -ne 0 ]
    run grep -q '^zed' "$PROJECT_LOG"
    [ "$status" -eq 1 ]
    run grep -q '<switch-client>' "$PROJECT_LOG"
    [ "$status" -eq 1 ]
}

@test "project: GUI launch creates a self-cleaning terminal handoff" {
    unset TMUX
    local path="$HOME/project 'quoted'"
    mkdir -p "$path"
    run bash "$PROJECT" "$path"
    [ "$status" -eq 0 ]
    local handoff
    handoff=$(cat "$PROJECT_OPEN_LOG")
    [ -x "$handoff" ]
    run bash "$handoff"
    [ "$status" -eq 0 ]
    [ ! -e "$handoff" ]
    grep -q '<attach-session>' "$PROJECT_LOG"
    [ "$(grep -c '^zed' "$PROJECT_LOG")" -eq 1 ]
}

@test "project: claude uses an explicit window and reuses it" {
    run bash "$PROJECT" --no-editor --no-attach --claude "$HOME"
    [ "$status" -eq 0 ]
    grep -q '<new-window>.*<-n> <claude>' "$PROJECT_LOG"
    run grep -q send-keys "$PROJECT_LOG"
    [ "$status" -eq 1 ]
    export PROJECT_TEST_EXISTS=0 PROJECT_TEST_CLAUDE_EXISTS=1
    : >"$PROJECT_LOG"
    run bash "$PROJECT" --no-editor --no-attach --claude "$HOME"
    [ "$status" -eq 0 ]
    run grep -q '<new-window>' "$PROJECT_LOG"
    [ "$status" -eq 1 ]
}

@test "project: installed symlink hands off picker options and local roots" {
    unset TMUX
    mkdir -p "$HOME/.local/bin" "$XDG_CONFIG_HOME/projects" "$HOME/work/demo"
    ln -s "$PROJECT" "$HOME/.local/bin/project"
    # Test literal tilde expansion by the launcher.
    # shellcheck disable=SC2088
    printf '~/work\n' >"$XDG_CONFIG_HOME/projects/roots.local"
    export PROJECT_TEST_PICK="$HOME/work/demo"
    run "$HOME/.local/bin/project" --no-editor --no-attach --claude
    [ "$status" -eq 0 ]
    local handoff
    handoff=$(cat "$PROJECT_OPEN_LOG")
    run env TMUX=terminal-test bash "$handoff"
    [ "$status" -eq 0 ]
    [ ! -e "$handoff" ]
    grep -q '<new-window>.*<-n> <claude>' "$PROJECT_LOG"
    run grep -q '^zed' "$PROJECT_LOG"
    [ "$status" -eq 1 ]
    run grep -q '<switch-client>' "$PROJECT_LOG"
    [ "$status" -eq 1 ]
}

@test "project: double dash accepts a leading dash directory" {
    mkdir -p "$HOME/-demo"
    run bash -c 'cd "$1" && exec bash "$2" --no-editor --no-attach -- -demo' _ "$HOME" "$PROJECT"
    [ "$status" -eq 0 ]
    grep -Fq "<-c> <$HOME/-demo>" "$PROJECT_LOG"
}

@test "project: missing explicit roots file fails clearly" {
    export PROJECT_ROOTS_FILE="$HOME/missing-roots"
    run bash "$PROJECT" --no-editor
    [ "$status" -ne 0 ]
    [[ "$output" == *"Roots file does not exist"* ]]
    [ ! -e "$PROJECT_LOG" ]
}

@test "project: Raycast and compatibility entry points use the shared launcher" {
    mkdir -p "$HOME/.local/bin" "$HOME/Documents/Roasberry"
    ln -s "$PROJECT" "$HOME/.local/bin/project"
    run bash "$REPO_ROOT/config/raycast/scripts/coding-setup.sh" "$HOME"
    [ "$status" -eq 0 ]
    grep -Fq "zed <$HOME>" "$PROJECT_LOG"
    : >"$PROJECT_LOG"
    run bash "$REPO_ROOT/config/raycast/scripts/claude-roasberry.sh"
    [ "$status" -eq 0 ]
    grep -Fq "<-c> <$HOME/Documents/Roasberry>" "$PROJECT_LOG"
    grep -q '<new-window>.*<-n> <claude>' "$PROJECT_LOG"
    : >"$PROJECT_LOG"
    run bash "$REPO_ROOT/config/tmux/sessionizer.sh" --no-editor --no-attach "$HOME"
    [ "$status" -eq 0 ]
    grep -Fq "<-c> <$HOME>" "$PROJECT_LOG"
}
