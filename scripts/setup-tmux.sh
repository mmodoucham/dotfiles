#!/usr/bin/env bash
# Install TPM plugins in a disposable server, including all TPM subprocesses.
set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/tmux"
installer="$config_dir/plugins/tpm/bin/install_plugins"
command -v tmux >/dev/null 2>&1 || {
    echo "tmux is required" >&2
    exit 1
}
[ -f "$config_dir/tmux.conf" ] || {
    echo "Missing $config_dir/tmux.conf" >&2
    exit 1
}
[ -x "$installer" ] || {
    echo "TPM installer missing: $installer" >&2
    exit 1
}

export DOTFILES_BOOTSTRAP_TMUX
DOTFILES_BOOTSTRAP_TMUX=$(command -v tmux)
bootstrap_dir=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-tmux.XXXXXX")
export DOTFILES_BOOTSTRAP_SOCKET="$bootstrap_dir/socket"
cleanup() {
    "$DOTFILES_BOOTSTRAP_TMUX" -S "$DOTFILES_BOOTSTRAP_SOCKET" kill-server >/dev/null 2>&1 || true
    rm -rf -- "$bootstrap_dir"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# TPM invokes plain `tmux`; constrain those calls as well as our own.
mkdir "$bootstrap_dir/bin"
cat >"$bootstrap_dir/bin/tmux" <<'WRAPPER'
#!/bin/bash
exec "$DOTFILES_BOOTSTRAP_TMUX" -S "$DOTFILES_BOOTSTRAP_SOCKET" "$@"
WRAPPER
chmod +x "$bootstrap_dir/bin/tmux"
export PATH="$bootstrap_dir/bin:$PATH"
unset TMUX TMUX_PANE
tmux -f /dev/null new-session -d -s bootstrap
# Parse only: running TPM/continuum from the config could restore saved sessions.
tmux source-file -n "$config_dir/tmux.conf"
# TPM reads the plugin declarations from tmux.conf itself, without sourcing it.
tmux set-environment -g TMUX_PLUGIN_MANAGER_PATH "$config_dir/plugins"
"$installer"
echo "Tmux plugins installed and configuration syntax checked in an isolated server"
