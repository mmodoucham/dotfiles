#!/usr/bin/env bats

load helpers

setup() {
    SYNC="$REPO_ROOT/scripts/sync-extensions.sh"
    export DOTFILES="$BATS_TEST_TMPDIR/dotfiles"
    mkdir -p "$DOTFILES/config/editors" "$BATS_TEST_TMPDIR/bin"
    printf '# comment\n\nms-python.python\nesbenp.prettier-vscode\n' >"$DOTFILES/config/editors/vscode.txt"
    printf '# zed list\nrust\ntoml\n' >"$DOTFILES/config/editors/zed.txt"

    # Stub `code` that logs installs and fails on a chosen extension id.
    export CLI_LOG="$BATS_TEST_TMPDIR/cli.log"
    cat >"$BATS_TEST_TMPDIR/bin/code" <<'STUB'
#!/usr/bin/env bash
echo "$*" >>"$CLI_LOG"
[ "$2" = "esbenp.prettier-vscode" ] && [ -n "${FAIL_PRETTIER:-}" ] && exit 1
exit 0
STUB
    chmod +x "$BATS_TEST_TMPDIR/bin/code"
    export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
}

@test "sync-extensions: rejects an unknown target" {
    run "$SYNC" emacs
    [ "$status" -eq 1 ]
    [[ "$output" == *"usage:"* ]]
}

@test "sync-extensions: installs each vscode id, skipping comments and blanks" {
    run "$SYNC" vscode
    [ "$status" -eq 0 ]
    [[ "$output" == *"+ ms-python.python"* ]]
    [[ "$output" == *"+ esbenp.prettier-vscode"* ]]
    [ "$(wc -l <"$CLI_LOG" | tr -d ' ')" -eq 2 ]
    grep -q -- '--install-extension ms-python.python --force' "$CLI_LOG"
}

@test "sync-extensions: reports a failed install and keeps going" {
    FAIL_PRETTIER=1 run "$SYNC" vscode
    [ "$status" -eq 0 ]
    [[ "$output" == *"+ ms-python.python"* ]]
    [[ "$output" == *"! failed: esbenp.prettier-vscode"* ]]
}

@test "sync-extensions: skips an editor whose CLI is not on PATH" {
    run "$SYNC" cursor
    [ "$status" -eq 0 ]
    [[ "$output" == *"cursor: skip (cursor CLI not on PATH)"* ]]
}

@test "sync-extensions: skips an editor with no manifest" {
    cp "$BATS_TEST_TMPDIR/bin/code" "$BATS_TEST_TMPDIR/bin/cursor"
    run "$SYNC" cursor
    [ "$status" -eq 0 ]
    [[ "$output" == *"cursor: skip (no manifest)"* ]]
}

@test "sync-extensions: zed prints the manifest instead of installing" {
    run "$SYNC" zed
    [ "$status" -eq 0 ]
    [[ "$output" == *"- rust"* ]]
    [[ "$output" == *"- toml"* ]]
    [ ! -f "$CLI_LOG" ]
}
