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

@test "stow: linux skips macOS-only configs and links Hyprland configs" {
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

@test "stow: macos skips Linux-only configs" {
    stub stow
    export HOME="$BATS_TEST_TMPDIR/home"
    mkdir -p "$HOME/.local/bin"
    run env PATH="$BATS_TEST_TMPDIR/bin:$PATH" DOTFILES_OS=macos bash "$REPO_ROOT/scripts/stow.sh"
    [ "$status" -eq 0 ]
    grep -q -- '--ignore=^(hypr|' "$STUB_LOG"
    [ -L "$HOME/.hammerspoon" ]
}

# --- mac-key: Super acts like Cmd ----------------------------------------------

hyprctl_stub_for_class() {
    command -v jq >/dev/null || skip "jq not installed"
    stub hyprctl "[ \"\$1\" = activewindow ] && echo '{\"class\":\"$1\",\"address\":\"0xabc\"}'; exit 0"
}

mac_key() {
    run env PATH="$BATS_TEST_TMPDIR/bin:$PATH" bash "$REPO_ROOT/config/hypr/scripts/mac-key.sh" "$@"
}

@test "mac-key: regular apps receive Ctrl" {
    hyprctl_stub_for_class firefox
    mac_key "" C
    [ "$status" -eq 0 ]
    grep -q 'dispatch sendshortcut CTRL, C, address:0xabc' "$STUB_LOG"
}

@test "mac-key: extra modifiers are kept" {
    hyprctl_stub_for_class firefox
    mac_key SHIFT Z
    grep -q 'dispatch sendshortcut CTRL SHIFT, Z, address:0xabc' "$STUB_LOG"
}

@test "mac-key: Ghostty gets Ctrl+Shift, its Linux default copy/paste modifier" {
    hyprctl_stub_for_class com.mitchellh.ghostty
    mac_key "" C
    grep -q 'dispatch sendshortcut CTRL SHIFT, C, address:0xabc' "$STUB_LOG"
}

@test "mac-key: terminal plus Shift does not repeat SHIFT" {
    hyprctl_stub_for_class com.mitchellh.ghostty
    mac_key SHIFT T
    grep -q 'dispatch sendshortcut CTRL SHIFT, T, address:0xabc' "$STUB_LOG"
}

@test "mac-key: other terminals get Ctrl+Shift so Ctrl+C still interrupts" {
    hyprctl_stub_for_class kitty
    mac_key "" V
    grep -q 'dispatch sendshortcut CTRL SHIFT, V, address:0xabc' "$STUB_LOG"
}

@test "mac-key: rejects a missing key" {
    hyprctl_stub_for_class firefox
    mac_key ""
    [ "$status" -ne 0 ]
}

# --- toggle-app: Hammerspoon quake toggles ------------------------------------

toggle_stub() {
    command -v jq >/dev/null || skip "jq not installed"
    stub hyprctl "case \"\$1\" in clients) echo '$1';; activewindow) echo '$2';; activeworkspace) echo '{\"id\":3,\"name\":\"3\"}';; esac; exit 0"
    stub launched-app
}

toggle_app() {
    run env PATH="$BATS_TEST_TMPDIR/bin:$PATH" bash "$REPO_ROOT/config/hypr/scripts/toggle-app.sh" "$@"
}

@test "toggle-app: launches the app when no window exists" {
    toggle_stub '[]' '{}'
    toggle_app ghostty launched-app
    [ "$status" -eq 0 ]
    grep -q 'dispatch exec launched-app' "$STUB_LOG"
}

@test "toggle-app: hides the app when it is focused" {
    toggle_stub '[{"class":"com.mitchellh.ghostty","address":"0xabc"}]' '{"class":"com.mitchellh.ghostty","address":"0xabc"}'
    toggle_app com.mitchellh.ghostty ghostty
    [ "$status" -eq 0 ]
    grep -q 'dispatch movetoworkspacesilent special:hidden,address:0xabc' "$STUB_LOG"
}

@test "toggle-app: brings the app to the current workspace when not focused" {
    toggle_stub '[{"class":"com.mitchellh.ghostty","address":"0xabc"}]' '{"class":"firefox","address":"0xdef"}'
    toggle_app com.mitchellh.ghostty ghostty
    [ "$status" -eq 0 ]
    grep -q 'dispatch movetoworkspace name:3,address:0xabc' "$STUB_LOG"
    grep -q 'dispatch focuswindow address:0xabc' "$STUB_LOG"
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

@test "theme-switch: linux generates Hyprland and Waybar colors without Homebrew" {
    theme_sandbox
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" DOTFILES_OS=linux \
        bash "$REPO_ROOT/config/theme/switch.sh" catppuccin-mocha
    [ "$status" -eq 0 ]
    grep -q 'rgb(cba6f7)' "$XDG_CONFIG_HOME/theme/generated/hyprland-colors.conf"
    grep -q '#cba6f7' "$XDG_CONFIG_HOME/theme/generated/waybar-colors.css"
    grep -q '^color_theme = "catppuccin_mocha"' "$DOTFILES_CONFIG/btop/btop.conf"
    run grep -q '^brew ' "$STUB_LOG"
    [ "$status" -eq 1 ]
    grep -q '^hyprctl reload' "$STUB_LOG"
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

@test "theme-switch: macos reload hint uses cmd" {
    theme_sandbox
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" DOTFILES_OS=macos \
        bash "$REPO_ROOT/config/theme/switch.sh" kanagawa
    [ "$status" -eq 0 ]
    [[ "$output" == *"cmd+shift+,"* ]]
}

# --- Arch setup ----------------------------------------------------------------

@test "setup-arch: refuses to run outside Arch" {
    run env ARCH_RELEASE_FILE="$BATS_TEST_TMPDIR/nope" bash "$REPO_ROOT/scripts/setup-arch.sh"
    [ "$status" -ne 0 ]
    [[ "$output" == *"Arch Linux"* ]]
}

@test "setup-arch: package lists contain only package names" {
    for list in "$REPO_ROOT"/packages/arch/*.txt; do
        run bash -c "sed -E 's/#.*//' '$list' | awk 'NF' | grep -vE '^[a-z0-9@._+-]+[[:space:]]*\$'"
        [ "$status" -eq 1 ] || {
            echo "bad entries in $list: $output"
            return 1
        }
    done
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

# --- close-others ------------------------------------------------------------

@test "close-others: does nothing when no window is focused" {
    command -v jq >/dev/null || skip "jq not installed"
    stub hyprctl "case \"\$1\" in activewindow) echo '{}';; clients) echo '[{\"address\":\"0x1\",\"workspace\":{\"id\":1}}]';; esac; exit 0"
    run env PATH="$BATS_TEST_TMPDIR/bin:$PATH" bash "$REPO_ROOT/config/hypr/scripts/close-others.sh"
    [ "$status" -eq 0 ]
    run grep -q closewindow "$STUB_LOG"
    [ "$status" -eq 1 ]
}

@test "close-others: closes only other windows on the focused window's workspace" {
    command -v jq >/dev/null || skip "jq not installed"
    stub hyprctl "case \"\$1\" in activewindow) echo '{\"address\":\"0x1\",\"workspace\":{\"id\":1}}';; clients) echo '[{\"address\":\"0x1\",\"workspace\":{\"id\":1}},{\"address\":\"0x2\",\"workspace\":{\"id\":1}},{\"address\":\"0x3\",\"workspace\":{\"id\":2}}]';; esac; exit 0"
    run env PATH="$BATS_TEST_TMPDIR/bin:$PATH" bash "$REPO_ROOT/config/hypr/scripts/close-others.sh"
    [ "$status" -eq 0 ]
    grep -q 'dispatch closewindow address:0x2' "$STUB_LOG"
    [ "$(grep -c closewindow "$STUB_LOG")" -eq 1 ]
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
