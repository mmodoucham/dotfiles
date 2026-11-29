#!/usr/bin/env bats

load helpers

setup() {
    MKPROJECT="$REPO_ROOT/scripts/mkproject.sh"
    export HOME="$BATS_TEST_TMPDIR/home"
    mkdir -p "$HOME/Documents/projects"
    export GIT_AUTHOR_NAME="test" GIT_AUTHOR_EMAIL="test@example.com"
    export GIT_COMMITTER_NAME="test" GIT_COMMITTER_EMAIL="test@example.com"
    export GIT_CONFIG_GLOBAL=/dev/null

    # Stub tmux so the script never attaches to a real server.
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    cat >"$BATS_TEST_TMPDIR/bin/tmux" <<'STUB'
#!/usr/bin/env bash
echo "tmux $*" >>"$TMUX_LOG"
[ "$1" = "has-session" ] && exit 1
exit 0
STUB
    chmod +x "$BATS_TEST_TMPDIR/bin/tmux"
    export TMUX_LOG="$BATS_TEST_TMPDIR/tmux.log"
    export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
    export TMUX=test-session
    cat >"$BATS_TEST_TMPDIR/bin/zed" <<'STUB'
#!/bin/bash
printf 'zed <%s>\n' "$*" >> "$TMUX_LOG"
STUB
    chmod +x "$BATS_TEST_TMPDIR/bin/zed"
    export PROJECT_EDITOR=zed
}

@test "mkproject: prints usage and fails without arguments" {
    run "$MKPROJECT"
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage: mkproject"* ]]
}

@test "mkproject: refuses to overwrite an existing project" {
    mkdir -p "$HOME/Documents/projects/demo"
    run "$MKPROJECT" demo
    [ "$status" -eq 1 ]
    [[ "$output" == *"already exists"* ]]
}

@test "mkproject: scaffolds directory, gitignore, and initial commit" {
    run "$MKPROJECT" demo
    [ "$status" -eq 0 ]
    local dir="$HOME/Documents/projects/demo"
    [ -d "$dir/.git" ]
    [ "$(cat "$dir/README.md")" = "# demo" ]
    grep -q '^node_modules/$' "$dir/.gitignore"
    grep -q '^\.env$' "$dir/.gitignore"
    [ "$(git -C "$dir" log --format=%s -n 1)" = "feat: initial project scaffold" ]
    [ -z "$(git -C "$dir" status --porcelain)" ]
}

@test "mkproject: opens the editor and a path-specific project session" {
    run "$MKPROJECT" my.app
    [ "$status" -eq 0 ]
    grep -Eq "new-session -d -s my_app-[a-f0-9]+" "$TMUX_LOG"
    grep -q "zed <" "$TMUX_LOG"
    grep -Eq "switch-client -t =my_app-[a-f0-9]+" "$TMUX_LOG"
}

@test "mkproject: rejects traversal and multiple names" {
    run "$MKPROJECT" ../outside
    [ "$status" -ne 0 ]
    [ ! -d "$HOME/Documents/outside" ]
    run "$MKPROJECT" one two
    [ "$status" -ne 0 ]
    [ ! -d "$HOME/Documents/projects/one" ]
}

@test "mkproject: resolves relative project roots before launching" {
    mkdir -p "$BATS_TEST_TMPDIR/workspace"
    run bash -c 'cd "$1" && PROJECT_NEW_ROOT=projects exec "$2" demo' _ "$BATS_TEST_TMPDIR/workspace" "$MKPROJECT"
    [ "$status" -eq 0 ]
    local project_dir
    project_dir=$(cd "$BATS_TEST_TMPDIR/workspace/projects/demo" && pwd -P)
    [ -d "$project_dir/.git" ]
    grep -Fq "zed <$project_dir>" "$TMUX_LOG"
}
