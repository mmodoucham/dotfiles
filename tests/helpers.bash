# Shared helpers for bats tests.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export REPO_ROOT

# Minimal PATH so tests never pick up optional tools like fzf or tmux.
minimal_path() {
    export PATH="/usr/bin:/bin:/usr/sbin:/sbin"
}

# Copy the theme directory into an isolated XDG config and replace switch.sh
# with a stub that records what it was called with.
setup_theme_sandbox() {
    export XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/xdg"
    mkdir -p "$XDG_CONFIG_HOME"
    cp -R "$REPO_ROOT/config/theme" "$XDG_CONFIG_HOME/theme"
    rm -f "$XDG_CONFIG_HOME/theme/current"
    cat >"$XDG_CONFIG_HOME/theme/switch.sh" <<'STUB'
#!/usr/bin/env bash
echo "switch:$1"
STUB
    chmod +x "$XDG_CONFIG_HOME/theme/switch.sh"
}
