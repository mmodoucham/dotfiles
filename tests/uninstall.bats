#!/usr/bin/env bats

load helpers

setup() {
    UNINSTALL="$REPO_ROOT/scripts/uninstall.sh"
    export BREWFILE="$BATS_TEST_TMPDIR/Brewfile"
    cat >"$BREWFILE" <<'BF'
tap "some/tap"
brew "git"        # vcs
brew "stow"
cask "ghostty"    # terminal
mas "Xcode", id: 497799835
BF
}

@test "uninstall: --help prints usage without touching anything" {
    run "$UNINSTALL" --help
    [ "$status" -eq 0 ]
    [[ "$output" == *"--dry-run"* ]]
    [[ "$output" == *"--all"* ]]
}

@test "uninstall: rejects unknown options" {
    run "$UNINSTALL" --nuke
    [ "$status" -eq 1 ]
    [[ "$output" == *"Unknown option: --nuke"* ]]
}

@test "uninstall: dry run lists only Brewfile packages by default" {
    run "$UNINSTALL" --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"  git"* ]]
    [[ "$output" == *"  stow"* ]]
    [[ "$output" == *"  ghostty"* ]]
    [[ "$output" != *"Xcode"* ]]
    [[ "$output" == *"Homebrew and packages outside the Brewfile would be kept"* ]]
}

@test "uninstall: dry run with --all reports a full wipe" {
    run "$UNINSTALL" --all --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"ALL Homebrew formulae and casks"* ]]
}
