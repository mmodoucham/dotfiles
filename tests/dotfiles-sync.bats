#!/usr/bin/env bats

load helpers

setup() {
    SYNC="$REPO_ROOT/scripts/dotfiles-sync.sh"
    export GIT_AUTHOR_NAME="test" GIT_AUTHOR_EMAIL="test@example.com"
    export GIT_COMMITTER_NAME="test" GIT_COMMITTER_EMAIL="test@example.com"
    export GIT_CONFIG_GLOBAL=/dev/null

    REMOTE="$BATS_TEST_TMPDIR/remote.git"
    git init -q --bare -b main "$REMOTE"

    export DOTFILES="$BATS_TEST_TMPDIR/dotfiles"
    git init -q -b main "$DOTFILES"
    git -C "$DOTFILES" remote add origin "$REMOTE"
    echo "base" >"$DOTFILES/README.md"
    git -C "$DOTFILES" add -A
    git -C "$DOTFILES" commit -q -m "chore: base"
    git -C "$DOTFILES" push -q -u origin main
}

@test "dotfiles-sync: does nothing when the tree is clean" {
    run "$SYNC"
    [ "$status" -eq 0 ]
    [[ "$output" == *"already clean"* ]]
    [ "$(git -C "$REMOTE" rev-list --count main)" -eq 1 ]
}

@test "dotfiles-sync: commits with a dated default message and pushes" {
    echo "change" >>"$DOTFILES/README.md"
    run "$SYNC"
    [ "$status" -eq 0 ]
    local msg
    msg="$(git -C "$REMOTE" log --format=%s -n 1 main)"
    [[ "$msg" == "chore: sync dotfiles $(date +%Y-%m-%d)" ]]
    [ -z "$(git -C "$DOTFILES" status --porcelain)" ]
}

@test "dotfiles-sync: uses the commit message given as arguments" {
    echo "new" >"$DOTFILES/new.txt"
    run "$SYNC" feat: add new file
    [ "$status" -eq 0 ]
    [ "$(git -C "$REMOTE" log --format=%s -n 1 main)" = "feat: add new file" ]
    [[ "$output" == *"Dotfiles synced: feat: add new file"* ]]
}
