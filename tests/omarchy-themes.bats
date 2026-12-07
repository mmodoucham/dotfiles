#!/usr/bin/env bats
# Importing Omarchy themes into theme-switch, and applying them on the Mac.

load helpers

setup() {
    IMPORTER="$REPO_ROOT/scripts/import-omarchy-themes.py"
    OMARCHY="$BATS_TEST_TMPDIR/omarchy"
    THEMES_OUT="$BATS_TEST_TMPDIR/out/themes"
    ASSETS_OUT="$BATS_TEST_TMPDIR/out/omarchy"
    mkdir -p "$OMARCHY/default/themed" "$THEMES_OUT" "$ASSETS_OUT"
    printf 'return { colors = { bg = "{{ background }}", accent = "{{ accent }}", brown = "{{ brown }}" }, colorscheme = "aether" }\n' \
        >"$OMARCHY/default/themed/neovim.lua.tpl"
    printf 'theme[main_bg]="{{ background }}"\ntheme[selected_bg]="{{ selection }}"\n' \
        >"$OMARCHY/default/themed/btop.theme.tpl"
    make_theme alpha
    cat >>"$OMARCHY/themes/alpha/colors.toml" <<'TOML'
orange = "#ff8800"
brown = "#884400"
hyprland_active_border = "rgba(26a269ee) rgba(2ec27eee) 45deg"
TOML
    printf 'return {\n  { "LazyVim/LazyVim", opts = { colorscheme = "alpha-night" } },\n}\n' >"$OMARCHY/themes/alpha/neovim.lua"
    printf '{ "name": "Alpha Theme", "extension": "me.alpha" }\n' >"$OMARCHY/themes/alpha/vscode.json"
    make_theme beta
}

# A theme with every core colour; orange and brown left for the importer to derive.
make_theme() {
    mkdir -p "$OMARCHY/themes/$1"
    cat >"$OMARCHY/themes/$1/colors.toml" <<'TOML'
mode = "dark"
accent = "#7aa2f7"
selection = "#292e42"
muted = "#414868"
background = "#1a1b26"
dark_background = "#13141c"
darker_background = "#0e0e14"
lighter_background = "#24283b"
foreground = "#a9b1d6"
dark_foreground = "#565f89"
light_foreground = "#b4bee6"
bright_foreground = "#c0caf5"
red = "#f7768e"
yellow = "#e0af68"
green = "#9ece6a"
cyan = "#449dab"
blue = "#7aa2f7"
magenta = "#ad8ee6"
bright_red = "#ff7a93"
bright_yellow = "#ff9e64"
bright_green = "#b9f27c"
bright_cyan = "#0db9d7"
bright_blue = "#7da6ff"
bright_magenta = "#bb9af7"
TOML
}

import_themes() {
    run python3 "$IMPORTER" --from "$OMARCHY" --themes-dir "$THEMES_OUT" --assets-dir "$ASSETS_OUT" "$@"
}

@test "import: writes a sourceable theme with palette, ANSI colours and gradient border" {
    import_themes
    [ "$status" -eq 0 ]
    run bash -c "set -u; source '$THEMES_OUT/alpha.sh'; echo \"\$THEME_BG \$THEME_ACCENT \$THEME_SURFACE \$THEME_SOURCE\"; echo \"\$THEME_BORDER_ACTIVE\"; echo \"\$THEME_ANSI\" | wc -w; echo \"\$THEME_VSCODE|\$THEME_NVIM_COLORSCHEME|\$THEME_ASSETS\""
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "1a1b26 7aa2f7 24283b omarchy" ]
    [ "${lines[1]}" = "gradient(top_left=0xee26a269,bottom_right=0xee2ec27e)" ]
    [ "$(echo "${lines[2]}" | tr -d ' ')" = 16 ]
    [ "${lines[3]}" = "Alpha Theme|alpha-night|omarchy/alpha" ]
    grep -q 'alpha-night' "$ASSETS_OUT/alpha/neovim.lua"
    grep -q 'theme\[main_bg\]="#1a1b26"' "$ASSETS_OUT/alpha/btop.theme"
}

@test "import: copied files end with a newline so refreshes stay clean" {
    printf 'return {}' >"$OMARCHY/themes/alpha/neovim.lua"
    import_themes
    [ "$status" -eq 0 ]
    [ "$(tail -c1 "$ASSETS_OUT/alpha/neovim.lua" | od -An -c | tr -d ' ')" = '\n' ]
}

@test "import: keeps Omarchy's licence next to the imported files" {
    printf 'MIT License\nCopyright (c) Omarchy\n' >"$OMARCHY/LICENSE"
    import_themes
    [ "$status" -eq 0 ]
    grep -q 'Copyright (c) Omarchy' "$ASSETS_OUT/LICENSE"
}

@test "import: derives missing colours and renders Omarchy's templates" {
    import_themes
    [ "$status" -eq 0 ]
    run bash -c "source '$THEMES_OUT/beta.sh'; echo \"\$THEME_BORDER_ACTIVE \$THEME_NVIM_COLORSCHEME\""
    [ "$output" = "0xff7aa2f7 aether" ]
    # brown = orange (= yellow e0af68) mixed 50% with black
    grep -q 'brown = "#705834"' "$ASSETS_OUT/beta/neovim.lua"
    run grep -q '{{' "$ASSETS_OUT/beta/neovim.lua" "$ASSETS_OUT/beta/btop.theme"
    [ "$status" -eq 1 ]
}

@test "import: never overwrites a hand-written theme but refreshes generated ones" {
    printf 'THEME_NAME="alpha"  # mine\n' >"$THEMES_OUT/alpha.sh"
    import_themes
    [ "$status" -eq 0 ]
    [[ "$output" == *"skip alpha"* ]]
    [ "$(cat "$THEMES_OUT/alpha.sh")" = 'THEME_NAME="alpha"  # mine' ]
    printf '# stale\n' >>"$THEMES_OUT/beta.sh"
    import_themes
    [ "$status" -eq 0 ]
    run grep -q stale "$THEMES_OUT/beta.sh"
    [ "$status" -eq 1 ]
}

@test "import: rejects a colour that is not a hex value and writes nothing for it" {
    sed -i.bak 's/^accent = .*/accent = "$(touch pwned)"/' "$OMARCHY/themes/beta/colors.toml"
    import_themes
    [ "$status" -ne 0 ]
    [[ "$output" == *"beta"* ]]
    [ ! -e "$THEMES_OUT/beta.sh" ]
    [ -f "$THEMES_OUT/alpha.sh" ]
}

@test "import: rejects a colorscheme name that could run shell code" {
    printf 'return { { "LazyVim/LazyVim", opts = { colorscheme = "x$(touch %s)" } } }\n' "$BATS_TEST_TMPDIR/pwned" \
        >"$OMARCHY/themes/alpha/neovim.lua"
    import_themes
    [ "$status" -ne 0 ]
    [[ "$output" == *"alpha"*"colorscheme"* ]]
    [ ! -e "$THEMES_OUT/alpha.sh" ]
    [ ! -e "$BATS_TEST_TMPDIR/pwned" ]
}

@test "import: VS Code theme names allow real names but no shell syntax" {
    printf '{ "name": "Rosé Pine Retro '"'"'82" }\n' >"$OMARCHY/themes/alpha/vscode.json"
    printf '{ "name": "Evil `id`" }\n' >"$OMARCHY/themes/beta/vscode.json"
    import_themes
    [ "$status" -ne 0 ]
    grep -q "THEME_VSCODE=\"Rosé Pine Retro '82\"" "$THEMES_OUT/alpha.sh"
    [ ! -e "$THEMES_OUT/beta.sh" ]
}

@test "make omarchy-themes: upstream clone is pinned to a reviewed commit" {
    grep -Eq '^OMARCHY_REF[[:space:]]*\?=[[:space:]]*[0-9a-f]{40}$' "$REPO_ROOT/Makefile"
    run grep -q 'checkout -q FETCH_HEAD' "$REPO_ROOT/Makefile"
    [ "$status" -eq 0 ]
}

@test "import: fails clearly when a template uses an unknown colour" {
    printf 'x = "{{ not_a_colour }}"\n' >"$OMARCHY/default/themed/btop.theme.tpl"
    import_themes
    [ "$status" -ne 0 ]
    [[ "$output" == *"not_a_colour"* ]]
}

# --- applying an imported theme ------------------------------------------------

apply_sandbox() {
    export HOME="$BATS_TEST_TMPDIR/home"
    export XDG_CONFIG_HOME="$HOME/.config"
    export DOTFILES_CONFIG="$BATS_TEST_TMPDIR/repo-config"
    mkdir -p "$XDG_CONFIG_HOME" "$DOTFILES_CONFIG" "$BATS_TEST_TMPDIR/bin"
    cp -R "$REPO_ROOT/config/theme" "$XDG_CONFIG_HOME/theme"
    for dir in ghostty btop bat yazi; do cp -R "$REPO_ROOT/config/$dir" "$DOTFILES_CONFIG/$dir"; done
    import_themes --themes-dir "$XDG_CONFIG_HOME/theme/themes" --assets-dir "$XDG_CONFIG_HOME/theme/omarchy"
    printf '#!/bin/sh\nexit 0\n' >"$BATS_TEST_TMPDIR/bin/brew"
    chmod +x "$BATS_TEST_TMPDIR/bin/brew"
}

@test "theme-switch: an Omarchy theme writes its palette into Ghostty, btop and Neovim" {
    apply_sandbox
    yazi_before=$(cat "$DOTFILES_CONFIG/yazi/theme.toml")
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" DOTFILES_OS=macos \
        bash "$XDG_CONFIG_HOME/theme/switch.sh" alpha
    [ "$status" -eq 0 ]
    block=$(sed -n '/# >>> theme >>>/,/# <<< theme <<</p' "$DOTFILES_CONFIG/ghostty/config")
    [[ "$block" == *"palette = 0=#1a1b26"* ]]
    [[ "$block" == *"palette = 15=#c0caf5"* ]]
    [[ "$block" != *"theme = "* ]]
    grep -q '^color_theme = "omarchy"' "$DOTFILES_CONFIG/btop/btop.conf"
    grep -q 'theme\[main_bg\]="#1a1b26"' "$DOTFILES_CONFIG/btop/themes/omarchy.theme"
    grep -q 'alpha-night' "$DOTFILES_CONFIG/nvim/lua/plugins/active-theme.lua"
    [ "$(cat "$DOTFILES_CONFIG/yazi/theme.toml")" = "$yazi_before" ]
}

@test "theme-switch: a hand-written theme still uses Ghostty's named theme" {
    apply_sandbox
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" DOTFILES_OS=macos \
        bash "$XDG_CONFIG_HOME/theme/switch.sh" warm-dark
    [ "$status" -eq 0 ]
    grep -q '^theme = Tomorrow Night' "$DOTFILES_CONFIG/ghostty/config"
    run grep -q '^palette = ' "$DOTFILES_CONFIG/ghostty/config"
    [ "$status" -eq 1 ]
}

# --- borders ---------------------------------------------------------------------

run_borders() {
    mkdir -p "$BATS_TEST_TMPDIR/bin" "$BATS_TEST_TMPDIR/xdg/theme/generated"
    printf '#!/bin/sh\nprintf "%%s\\n" "$@"\n' >"$BATS_TEST_TMPDIR/bin/borders"
    chmod +x "$BATS_TEST_TMPDIR/bin/borders"
    run env PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin" XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/xdg" \
        bash "$REPO_ROOT/config/borders/bordersrc"
}

@test "borders: thin Omarchy-style border using the theme's gradient" {
    import_themes
    mkdir -p "$BATS_TEST_TMPDIR/xdg/theme/generated"
    cp "$THEMES_OUT/alpha.sh" "$BATS_TEST_TMPDIR/xdg/theme/generated/active.sh"
    run_borders
    [ "$status" -eq 0 ]
    [[ "$output" == *"width=2.0"* ]]
    [[ "$output" == *"active_color=gradient(top_left=0xee26a269,bottom_right=0xee2ec27e)"* ]]
    [[ "$output" == *"inactive_color=0xaa595959"* ]]
}

@test "borders: hand-written themes fall back to their accent colour" {
    mkdir -p "$BATS_TEST_TMPDIR/xdg/theme/generated"
    cp "$REPO_ROOT/config/theme/themes/warm-dark.sh" "$BATS_TEST_TMPDIR/xdg/theme/generated/active.sh"
    run_borders
    [ "$status" -eq 0 ]
    [[ "$output" == *"active_color=0xFFe8b563"* ]]
}

# --- vendored themes ---------------------------------------------------------------

@test "vendored themes: every theme file sources cleanly and defines the core palette" {
    for theme in "$REPO_ROOT"/config/theme/themes/*.sh; do
        run bash -c "set -u; source '$theme'; for v in THEME_NAME THEME_BG THEME_FG THEME_ACCENT THEME_SURFACE THEME_OVERLAY THEME_MUTED THEME_SUBTLE THEME_RED THEME_GREEN THEME_YELLOW THEME_BLUE THEME_MAGENTA THEME_CYAN; do [[ \${!v} =~ ^[0-9a-f]{6}\$ ]] || [ \$v = THEME_NAME ] || { echo \"\$v bad in \$THEME_NAME\"; exit 1; }; done"
        [ "$status" -eq 0 ] || {
            echo "$theme: $output"
            return 1
        }
    done
}
