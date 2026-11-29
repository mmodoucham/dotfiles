#!/usr/bin/env bats

load helpers

setup() {
    DOCTOR="$REPO_ROOT/scripts/doctor.py"
    PYTHON=$(command -v python3)
    FIXTURE="$BATS_TEST_TMPDIR/repo"
    DOCTOR_HOME="$BATS_TEST_TMPDIR/home"
    DOCTOR_BIN="$BATS_TEST_TMPDIR/bin"
    mkdir -p "$FIXTURE/config/zsh" "$FIXTURE/zsh" "$FIXTURE/scripts" "$DOCTOR_HOME/.config/zsh" "$DOCTOR_HOME/.local/bin" "$DOCTOR_BIN"
    printf 'fixture\n' >"$FIXTURE/config/zsh/.zshrc"
    ln -s "$FIXTURE/config/zsh/.zshrc" "$DOCTOR_HOME/.config/zsh/.zshrc"
    for tool in brew stow zsh git tmux fzf zed pre-commit bats shellcheck shfmt stylua luacheck python3; do
        printf '#!/bin/sh\nexit 0\n' >"$DOCTOR_BIN/$tool"
        chmod +x "$DOCTOR_BIN/$tool"
    done
}

@test "doctor: reports missing dependencies and repair commands without modifying home" {
    rm "$DOCTOR_BIN/stow"
    run env HOME="$DOCTOR_HOME" PATH="$DOCTOR_BIN" "$PYTHON" "$DOCTOR" --root "$FIXTURE"
    [ "$status" -eq 1 ]
    [[ "$output" == *"FAIL tool stow"* ]]
    [[ "$output" == *"brew install stow"* ]]
    [ ! -d "$DOCTOR_HOME/.local/state" ]
}

@test "doctor: checks link destination rather than merely file existence" {
    rm "$DOCTOR_HOME/.config/zsh/.zshrc"
    printf 'personal config\n' >"$DOCTOR_HOME/.config/zsh/.zshrc"
    run env HOME="$DOCTOR_HOME" PATH="$DOCTOR_BIN" "$PYTHON" "$DOCTOR" --root "$FIXTURE"
    [ "$status" -eq 1 ]
    [[ "$output" == *"FAIL link"* ]]
    [[ "$output" == *"make link"* ]]
    [ "$(cat "$DOCTOR_HOME/.config/zsh/.zshrc")" = 'personal config' ]
}

@test "doctor: optional tools and manual checks do not fail a healthy core" {
    run env HOME="$DOCTOR_HOME" PATH="$DOCTOR_BIN" "$PYTHON" "$DOCTOR" --root "$FIXTURE"
    [ "$status" -eq 0 ]
    [[ "$output" == *"WARN optional"* ]]
    [[ "$output" == *"MANUAL"* ]]
    [[ "$output" == *"0 failure(s)"* ]]
}

@test "doctor: checks shortcut names without running them" {
    cat >"$DOCTOR_BIN/shortcuts" <<'STUB'
#!/bin/sh
[ "$1" = list ] || exit 99
printf 'Focus Status\nDND On\nDND Off\nFocus Coding\nFocus Off\n'
STUB
    chmod +x "$DOCTOR_BIN/shortcuts"
    run env HOME="$DOCTOR_HOME" PATH="$DOCTOR_BIN" "$PYTHON" "$DOCTOR" --root "$FIXTURE"
    [ "$status" -eq 0 ]
    [[ "$output" == *"OK Focus shortcuts"* ]]
}
