#!/bin/bash
# Bootstrap a fresh Mac (Apple Silicon): install Homebrew + packages, stow dotfiles,
# run Aerospace setup, start services, and reload the shell cleanly.

# Exit immediately if a command exits with a non-zero status.
set -euo pipefail

# -------- Logging helpers --------
info() { printf "\n[INFO] %s\n" "$*"; }
ok() { printf "✅ %s\n" "$*"; }
warn() { printf "⚠️  %s\n" "$*"; }
err() { printf "❌ %s\n" "$*" >&2; }

# Find the absolute path of the directory where this script is located
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)

# Define the repository root as the parent directory of this script
REPO_ROOT=$(dirname "$SCRIPT_DIR")

# -------- Timing --------
START_TIME=$(date +%s)

# -------- Env (Homebrew non-interactive & quiet) --------
export HOMEBREW_NO_ENV_HINTS=1
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_ANALYTICS=1
export NONINTERACTIVE=1

echo
echo "=== 🚀 INITIALIZING SETUP SCRIPT ==="
echo "------------------------------------"

# -------- Safety: not root --------
if [ "$EUID" -eq 0 ]; then
    err "This script should not be run as root. Please run as a normal user."
    exit 1
fi

# -------- Optional: warm up sudo (you'll be prompted once) --------
info "Requesting sudo access (one prompt)..."
sudo -v || true

# -------- Homebrew install / init --------
info "--- CHECKING IF HOMEBREW IS INSTALLED ---"
if ! command -v brew &>/dev/null; then
    warn "Homebrew not found. Installing Homebrew..."
    if ! NONINTERACTIVE=1 /bin/bash -c \
        "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
        >"$HOME/setup.brew-install.log" 2>&1; then
        err "Homebrew install failed. See ~/setup.brew-install.log"
        exit 1
    fi
    eval "$(/opt/homebrew/bin/brew shellenv)"
    ok "Homebrew installed and environment loaded"
else
    ok "Homebrew already installed."
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# -------- Brew Bundle --------
info "--- INSTALLING BREW BUNDLE PACKAGES ---"
echo "==============================================================================================================="
warn "Some casks (e.g. Password Manager, VPNs, fonts, browsers) may trigger macOS password prompts."
warn "This happens because certain apps install into /Applications or /Library/Fonts and require elevated privileges."
warn "You may also see prompts for helper tools or Keychain access — this is normal."
echo "==============================================================================================================="
BREWFILE="$REPO_ROOT/config/brew/Brewfile"
[ -r "$BREWFILE" ] || {
    err "Brewfile not found at '$BREWFILE'."
    exit 1
}

# Newer Homebrew refuses casks from third-party taps until they are trusted.
for tap in $(brew bundle list --file="$BREWFILE" --taps); do
    brew tap "$tap" >/dev/null 2>&1 || warn "Could not tap $tap"
    brew trust "$tap" >/dev/null 2>&1 || true
done

set +e
brew bundle install --file="$BREWFILE" 2>&1 | tee -a "$HOME/setup.brew.log"
BUNDLE_RC=${PIPESTATUS[0]}
set -e

if [ "$BUNDLE_RC" -ne 0 ]; then
    warn "brew bundle reported failures (exit $BUNDLE_RC). Check ~/setup.brew.log. Continuing..."
else
    ok "Brewfile installed. (Details: ~/setup.brew.log)"
fi

# Syncthing: folder sync with the Linux laptop (web UI: http://localhost:8384).
command -v syncthing >/dev/null && brew services start syncthing >/dev/null 2>&1 || true

# -------- Install SbarLua --------
info "Installing Sbarlua"
# Install readline if it's missing, as it's a common dependency for SbarLua
if ! brew list --formula | grep -q 'readline'; then
    warn "readline not found. Installing..."
    if brew install readline &>/dev/null; then
        ok "readline installed."
    else
        err "Failed to install readline. Skipping SbarLua."
        exit 1
    fi
fi

# Install Lua if it's missing, as it's required for SbarLua
if ! brew list --formula lua &>/dev/null; then
    warn "Lua not found. Installing..."
    if ! brew install lua >/dev/null 2>&1; then
        err "Failed to install Lua. Skipping SbarLua."
        exit 1
    fi
else
    ok "Lua already installed."
fi

# Clone, build, and install SbarLua
if (git clone https://github.com/FelixKratz/SbarLua.git /tmp/SbarLua && cd /tmp/SbarLua/ && make install && rm -rf /tmp/SbarLua/) >"$HOME/setup.sbarlua.log" 2>&1; then
    ok "SbarLua installed successfully. (Details: ~/setup.sbarlua.log)"
else
    err "SbarLua installation failed. Check ~/setup.sbarlua.log for details."
    exit 1
fi

# -------- Stow dotfiles --------
info "Stowing dotfiles..."
mkdir -p "$HOME/.config"

# Move existing targets out of the way instead of deleting them. Symlinks are
# dropped (stow recreates them); real files and directories go to a backup.
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
BACKED_UP=0

backup_target() {
    local target="$1"
    if [ -L "$target" ]; then
        rm -f "$target"
    elif [ -e "$target" ]; then
        mkdir -p "$BACKUP_DIR"
        mv "$target" "$BACKUP_DIR/"
        BACKED_UP=$((BACKED_UP + 1))
    fi
}

for dir in "$REPO_ROOT"/config/*/; do
    backup_target "$HOME/.config/$(basename "$dir")"
done

for file in "$REPO_ROOT"/zsh/.*; do
    name=$(basename "$file")
    [ "$name" = "." ] || [ "$name" = ".." ] && continue
    backup_target "$HOME/$name"
done

if [ "$BACKED_UP" -gt 0 ]; then
    warn "Moved $BACKED_UP existing config item(s) to $BACKUP_DIR"
fi

stow --dir="$REPO_ROOT" --target="$HOME/.config" --ignore=automatic_backups config
stow --dir="$REPO_ROOT" --target="$HOME" zsh
ok "Dotfiles stowed."

# -------- Theme commands --------
info "Linking theme commands into ~/.local/bin..."
mkdir -p "$HOME/.local/bin"
for cmd in switch cycle list; do
    ln -sf "$REPO_ROOT/config/theme/$cmd.sh" "$HOME/.local/bin/theme-$cmd"
done
ok "theme-switch, theme-cycle, theme-list linked."

# -------- Tmux Plugin Manager (TPM) ---------
info "Installing Tmux Plugin Manager (TPM)..."
TPM_DIR="$HOME/.config/tmux/plugins/tpm"

# Ensure base directories exist
mkdir -p "$(dirname "$TPM_DIR")"

# Install TPM if missing
if [ ! -d "$TPM_DIR" ]; then
    git clone https://github.com/tmux-plugins/tpm "$TPM_DIR" >"$HOME/setup.tpm.log" 2>&1 &&
        ok "TPM installed successfully." ||
        err "TPM installation failed. Check ~/setup.tpm.log"
else
    ok "TPM already installed."
fi

# Ensure tmux itself is installed before continuing
if ! command -v tmux >/dev/null 2>&1; then
    err "tmux not found in PATH. Check your Brewfile installation."
    exit 1
fi

# Initialize tmux environment (needed for TPM to install plugins)
info "Installing Tmux plugins via TPM..."
if [ -f "$HOME/.config/tmux/tmux.conf" ]; then
    tmux start-server
    tmux new-session -d -s bootstrap
    tmux source-file "$HOME/.config/tmux/tmux.conf"
    if [ -x "$TPM_DIR/bin/install_plugins" ]; then
        "$TPM_DIR/bin/install_plugins" >"$HOME/setup.tpm-plugins.log" 2>&1
        ok "Tmux plugins installed. (Details: ~/setup.tpm-plugins.log)"
    else
        warn "TPM installer missing; plugins not auto-installed. Run 'Ctrl-s + I' inside tmux."
    fi
    tmux kill-server
else
    warn "tmux.conf not found. Skipping plugin installation."
fi

# Reload tmux config so plugins take effect
tmux new-session -d
tmux source-file ~/.config/tmux/tmux.conf
tmux kill-server
ok "Tmux configuration loaded and verified"

# -------- macOS Defaults --------
info "Applying macOS defaults..."
DEFAULTS_SCRIPT="$SCRIPT_DIR/macos-defaults.sh"
if [ -r "$DEFAULTS_SCRIPT" ]; then
    # shellcheck source=macos-defaults.sh
    source "$DEFAULTS_SCRIPT"
    ok "macOS defaults applied."
else
    warn "macOS defaults script not found: $DEFAULTS_SCRIPT"
fi

# -------- Git config migration --------
info "Setting up git config..."
if [ -f "$HOME/.gitconfig" ]; then
    warn "Migrating ~/.gitconfig to ~/.config/git/config (stow-managed)"
    # Backup and remove so stow's config/git/config takes over
    cp "$HOME/.gitconfig" "$HOME/.gitconfig.backup"
    rm -f "$HOME/.gitconfig"
    ok "Old .gitconfig backed up to ~/.gitconfig.backup"
fi

# -------- Aerospace setup --------
info "Running Aerospace setup..."
AERO_SCRIPT="$SCRIPT_DIR/aerospace-setup.sh"
if [ -r "$AERO_SCRIPT" ]; then
    # shellcheck source=./aerospace-setup.sh
    source "$AERO_SCRIPT"
    ok "Aerospace setup script executed."
else
    warn "Aerospace setup script not found or not readable: $AERO_SCRIPT."
fi

# Ensure AeroSpace is in macOS Login Items (adds it to "Open at Login")
if command -v osascript >/dev/null 2>&1; then
    # remove existing, then add cleanly
    osascript -e 'tell application "System Events" to if exists login item "AeroSpace" then delete login item "AeroSpace"' 2>/dev/null || true
    osascript -e 'tell application "System Events" to make login item at end with properties {name:"AeroSpace", path:"/Applications/AeroSpace.app", hidden:true}' >/dev/null 2>&1
fi

# -------- Services --------
info "Starting borders service..."
if brew services start borders >/dev/null 2>&1; then
    ok "borders started successfully."
else
    err "borders failed to start."
    exit 1
fi

info "Reloading Sketchybar..."
if sketchybar --reload >/dev/null 2>&1; then
    ok "Sketchybar reloaded."
else
    warn "Sketchybar reload failed or not running."
fi
sleep 2

# -------- Final Instructions & Reload --------
info "--- 🦾 MANUAL STEPS REQUIRED ---"
echo ""
echo "💡 Raycast Setup:"
echo "   1. Open Raycast → Settings → Extensions → Add Script Directory"
echo "   2. Choose: ~/.config/raycast/scripts"
echo ""
echo "💡 (Recommended) Remap Hotkeys:"
echo "   • Set Raycast Hotkey to ⌘ + Space (in Raycast Settings)"
echo "   • Set Spotlight Hotkey to ⌥ + Space (in System Settings → Keyboard → Keyboard Shortcuts → Spotlight)"
echo ""

# -------- Done + Shell reload --------
# -------- Claude Code status line --------
"$REPO_ROOT/claude/install.sh" || echo "⚠️  Could not set up the Claude status line"

END_TIME=$(date +%s)
ELAPSED=$((END_TIME - START_TIME))
MIN=$((ELAPSED / 60))
SEC=$((ELAPSED % 60))

info "Setup complete. Shell will reload in 5 seconds..."
printf "Reloading in"
for i in 5 4 3 2 1; do
    printf " %s" "$i"
    sleep 1
done
printf "…\n"

ok "$(printf "Total elapsed: %dm %02ds\n" "${MIN}" "${SEC}")"
exec "$SHELL" -l
