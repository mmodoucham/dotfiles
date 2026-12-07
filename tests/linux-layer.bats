#!/usr/bin/env bats
# Cross-platform layer: OS detection, per-OS stowing, Hyprland helper scripts,
# and the Linux paths through project.sh and theme-switch.

load helpers

setup() {
    export STUB_LOG="$BATS_TEST_TMPDIR/calls"
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    : >"$STUB_LOG"
}

stub() {
    local name="$1" body="${2:-}"
    printf '#!/bin/bash\nprintf "%s %%s\\n" "$*" >>"$STUB_LOG"\n%s\n' "$name" "$body" >"$BATS_TEST_TMPDIR/bin/$name"
    chmod +x "$BATS_TEST_TMPDIR/bin/$name"
}

# --- OS detection ----------------------------------------------------------

@test "os: DOTFILES_OS overrides detection" {
    run env DOTFILES_OS=linux bash -c "source '$REPO_ROOT/scripts/lib/os.sh'; dotfiles_os"
    [ "$output" = linux ]
    run env DOTFILES_OS=macos bash -c "source '$REPO_ROOT/scripts/lib/os.sh'; dotfiles_os"
    [ "$output" = macos ]
}

@test "os: every platform-only config directory exists in the repo" {
    source "$REPO_ROOT/scripts/lib/os.sh"
    for dir in "${MACOS_ONLY_CONFIGS[@]}" "${LINUX_ONLY_CONFIGS[@]}"; do
        [ -d "$REPO_ROOT/config/$dir" ] || {
            echo "missing config/$dir"
            return 1
        }
    done
}

# --- stow ------------------------------------------------------------------

@test "stow: linux skips macOS-only configs" {
    stub stow
    export HOME="$BATS_TEST_TMPDIR/home"
    mkdir -p "$HOME/.local/bin"
    run env PATH="$BATS_TEST_TMPDIR/bin:$PATH" DOTFILES_OS=linux bash "$REPO_ROOT/scripts/stow.sh"
    [ "$status" -eq 0 ]
    grep -q -- '--ignore=^(aerospace|' "$STUB_LOG"
    run grep -E -- '--ignore=\^\([^)]*hypr' "$STUB_LOG"
    [ "$status" -eq 1 ]
    [ ! -e "$HOME/.hammerspoon" ]
}

@test "stow: macos stows every shared config and links Hammerspoon" {
    stub stow
    export HOME="$BATS_TEST_TMPDIR/home"
    mkdir -p "$HOME/.local/bin"
    run env PATH="$BATS_TEST_TMPDIR/bin:$PATH" DOTFILES_OS=macos bash "$REPO_ROOT/scripts/stow.sh"
    [ "$status" -eq 0 ]
    run grep -q -- '--ignore=^(' "$STUB_LOG"
    [ "$status" -eq 1 ]
    [ -L "$HOME/.hammerspoon" ]
}

# --- project.sh on Linux -----------------------------------------------------

@test "project: linux GUI handoff opens Ghostty instead of Terminal.app" {
    stub ghostty
    stub open 'exit 99'
    stub fzf
    export HOME="$BATS_TEST_TMPDIR/home"
    mkdir -p "$HOME"
    run env -u TMUX PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" DOTFILES_OS=linux \
        bash "$REPO_ROOT/scripts/project.sh" </dev/null
    [ "$status" -eq 0 ]
    # The terminal is launched in the background; give the stub a moment.
    for _ in $(seq 50); do
        grep -q '^ghostty ' "$STUB_LOG" && break
        sleep 0.1
    done
    grep -q '^ghostty -e .*project.command' "$STUB_LOG"
    run grep -q '^open ' "$STUB_LOG"
    [ "$status" -eq 1 ]
}

# --- theme-switch on Linux ---------------------------------------------------

theme_sandbox() {
    export HOME="$BATS_TEST_TMPDIR/home"
    export XDG_CONFIG_HOME="$HOME/.config"
    export DOTFILES_CONFIG="$BATS_TEST_TMPDIR/repo-config"
    mkdir -p "$XDG_CONFIG_HOME" "$DOTFILES_CONFIG"
    cp -R "$REPO_ROOT/config/theme" "$XDG_CONFIG_HOME/theme"
    for dir in ghostty btop bat yazi; do cp -R "$REPO_ROOT/config/$dir" "$DOTFILES_CONFIG/$dir"; done
    stub brew
    stub hyprctl
    stub pkill
}

@test "theme-switch: linux updates shared configs without Homebrew" {
    theme_sandbox
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" DOTFILES_OS=linux \
        bash "$REPO_ROOT/config/theme/switch.sh" catppuccin-mocha
    [ "$status" -eq 0 ]
    grep -q '^color_theme = "catppuccin_mocha"' "$DOTFILES_CONFIG/btop/btop.conf"
    run grep -q '^brew ' "$STUB_LOG"
    [ "$status" -eq 1 ]
    # Omarchy themes Hyprland and its bar itself.
    [ ! -e "$XDG_CONFIG_HOME/theme/generated/hyprland-colors.conf" ]
    [ ! -e "$XDG_CONFIG_HOME/theme/generated/waybar-colors.css" ]
}

@test "theme-switch: macos still restarts borders and sketchybar" {
    theme_sandbox
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" DOTFILES_OS=macos \
        bash "$REPO_ROOT/config/theme/switch.sh" kanagawa
    [ "$status" -eq 0 ]
    grep -q '^brew services restart borders' "$STUB_LOG"
    run grep -q '^hyprctl ' "$STUB_LOG"
    [ "$status" -eq 1 ]
}

@test "theme-switch: without DOTFILES_CONFIG edits the checkout it was run from" {
    theme_sandbox
    unset DOTFILES_CONFIG
    clone="$BATS_TEST_TMPDIR/src/my-dotfiles"
    mkdir -p "$clone/config" "$HOME/.local/bin"
    for dir in theme ghostty btop bat yazi; do cp -R "$REPO_ROOT/config/$dir" "$clone/config/$dir"; done
    ln -s "$clone/config/theme/switch.sh" "$HOME/.local/bin/theme-switch"
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" DOTFILES_OS=linux \
        bash "$HOME/.local/bin/theme-switch" catppuccin-mocha
    [ "$status" -eq 0 ]
    grep -q '^color_theme = "catppuccin_mocha"' "$clone/config/btop/btop.conf"
    [[ "$output" == *"ctrl+shift+,"* ]]
}

@test "theme-switch: picks the in-place sed syntax from the sed installed, not the OS" {
    theme_sandbox
    # A GNU-style sed: answers --version and treats -i '' as a missing file.
    cat >"$BATS_TEST_TMPDIR/bin/sed" <<'STUB'
#!/bin/bash
[ "$1" = --version ] && { echo "sed (GNU sed) 4.9"; exit 0; }
[ "$1" = -i ] && [ "$2" = "" ] && { echo "sed: can't read : No such file or directory" >&2; exit 4; }
if [ "$1" = -i ] && ! /usr/bin/sed --version >/dev/null 2>&1; then
    shift
    exec /usr/bin/sed -i '' "$@"
fi
exec /usr/bin/sed "$@"
STUB
    chmod +x "$BATS_TEST_TMPDIR/bin/sed"
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" DOTFILES_OS=macos \
        bash "$REPO_ROOT/config/theme/switch.sh" catppuccin-mocha
    [ "$status" -eq 0 ]
    grep -q '^color_theme = "catppuccin_mocha"' "$DOTFILES_CONFIG/btop/btop.conf"
}

@test "theme-switch: macos reload hint uses cmd" {
    theme_sandbox
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" DOTFILES_OS=macos \
        bash "$REPO_ROOT/config/theme/switch.sh" kanagawa
    [ "$status" -eq 0 ]
    [[ "$output" == *"cmd+shift+,"* ]]
}

# --- setup dispatch ------------------------------------------------------------

@test "setup: Linux hands off to the Omarchy installer" {
    run env PATH=/usr/bin:/bin DOTFILES_OS=linux bash "$REPO_ROOT/scripts/setup.sh"
    [ "$status" -ne 0 ]
    [[ "$output" == *"Arch/Omarchy"* ]]
}

# --- zsh -----------------------------------------------------------------------

@test "zshrc: linux uses wl-copy and xdg-open" {
    command -v zsh >/dev/null || skip "zsh not installed"
    export HOME="$BATS_TEST_TMPDIR/home"
    mkdir -p "$HOME"
    run env PATH=/usr/bin:/bin zsh -fc "OSTYPE=linux-gnu; source '$REPO_ROOT/config/zsh/.zshrc' >/dev/null 2>&1; alias copy; alias open"
    [[ "$output" == *"copy=wl-copy"* ]]
    [[ "$output" == *"open=xdg-open"* ]]
}

# --- dotfiles-focus on Linux uses mako do-not-disturb --------------------------

focus_linux() {
    stub makoctl 'case "$1" in mode) [ "$#" -eq 1 ] && cat "$STUB_LOG.mode" 2>/dev/null; [ "$2" = -a ] && echo "$3" >"$STUB_LOG.mode"; [ "$2" = -r ] && rm -f "$STUB_LOG.mode";; esac; exit 0'
    export XDG_STATE_HOME="$BATS_TEST_TMPDIR/state"
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" DOTFILES_OS=linux bash "$REPO_ROOT/scripts/focus.sh" "$@"
}

@test "focus: linux coding enables mako do-not-disturb" {
    focus_linux coding
    [ "$status" -eq 0 ]
    grep -q '^makoctl mode -a do-not-disturb' "$STUB_LOG"
}

@test "focus: linux off removes do-not-disturb" {
    focus_linux coding
    focus_linux off
    [ "$status" -eq 0 ]
    grep -q '^makoctl mode -r do-not-disturb' "$STUB_LOG"
}

@test "focus: linux call start and end round-trip" {
    focus_linux call-start
    [ "$status" -eq 0 ]
    [[ "$output" == *"Call Focus enabled"* ]]
    focus_linux call-end
    [ "$status" -eq 0 ]
    [[ "$output" == *"Call Focus released"* ]]
}

# --- project editor on Arch ----------------------------------------------------

@test "project: falls back to zeditor when zed is not installed" {
    # project.sh appends Homebrew dirs to PATH, so a real macOS zed would win.
    for dir in /opt/homebrew/bin /usr/local/bin; do
        [ ! -x "$dir/zed" ] || skip "real zed installed in $dir"
    done
    stub zeditor
    stub tmux 'exit 0'
    export HOME="$BATS_TEST_TMPDIR/home"
    mkdir -p "$HOME/proj"
    run env -u PROJECT_EDITOR TMUX=x PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" \
        bash "$REPO_ROOT/scripts/project.sh" --no-attach "$HOME/proj"
    [ "$status" -eq 0 ]
    grep -q '^zeditor ' "$STUB_LOG"
}
