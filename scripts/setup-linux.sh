#!/bin/bash
# Bootstrap the Omarchy (Arch + Hyprland) laptop so it works like the Mac:
#   - packages the shared configs rely on (zsh, ghostty, stow, delta, ...)
#   - keyd: Caps Lock -> Meh (Super+Ctrl+Alt), tap -> Escape   (Karabiner)
#   - Hyprland Mac layer + monitor layout                      (AeroSpace/Hammerspoon)
#   - stow the cross-platform configs into ~/.config and ~
#   - zsh as login shell, Ghostty as default terminal, tmux plugins
#
# Safe to re-run. Existing configs are moved to ~/.dotfiles-backup/<timestamp>.

set -euo pipefail

info() { printf "\n[INFO] %s\n" "$*"; }
ok() { printf "✅ %s\n" "$*"; }
warn() { printf "⚠️  %s\n" "$*"; }

REPO_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

if [ "$EUID" -eq 0 ]; then
    echo "Run as your normal user (sudo is requested when needed)." >&2
    exit 1
fi
command -v pacman >/dev/null || {
    echo "This script is for Arch/Omarchy. On macOS use scripts/setup.sh." >&2
    exit 1
}

# Mac-only tool configs: not linked on Linux (list shared with stow.sh).
# shellcheck source=lib/os.sh
source "$REPO_ROOT/scripts/lib/os.sh"
MAC_ONLY=$(DOTFILES_OS=linux dotfiles_foreign_configs_regex)

# -------- Packages --------
# The Brewfile, translated: linux/packages/{pacman,aur}.txt plus the apps below.
read_list() { sed -e 's/#.*//' -e '/^[[:space:]]*$/d' "$1" | awk '{print $1}'; }

info "Installing packages (linux/packages/pacman.txt)..."
mapfile -t PACMAN_PKGS < <(read_list "$REPO_ROOT/linux/packages/pacman.txt")
sudo pacman -S --needed --noconfirm "${PACMAN_PKGS[@]}"
if command -v yay >/dev/null; then
    info "Installing AUR packages (linux/packages/aur.txt)..."
    mapfile -t AUR_PKGS < <(read_list "$REPO_ROOT/linux/packages/aur.txt")
    yay -S --needed --noconfirm "${AUR_PKGS[@]}" || warn "Some AUR packages failed; re-run to retry"
fi
ok "Packages installed"

# Apps Omarchy has its own installers for (they also apply the Omarchy theme).
info "Installing apps via Omarchy..."
command -v google-chrome-stable >/dev/null || omarchy-install-browser chrome || warn "Chrome install failed"
command -v zen-browser >/dev/null || omarchy-install-browser zen || warn "Zen install failed"
# Zen is the Linux stand-in for Arc (vertical tabs, spaces, split view, peek).
omarchy default browser zen >/dev/null 2>&1 || warn "Could not make Zen the default browser"
command -v code >/dev/null || omarchy-install-editor-vscode || warn "VS Code install failed"
command -v node >/dev/null || omarchy-install-dev-env node || warn "Node install failed"
command -v gh >/dev/null || mise use -g gh@latest || warn "gh install failed"

# Casks without a native Linux build, as web apps (Omarchy already ships
# WhatsApp, Discord and Zoom ones).
install_webapp() {
    local name="$1" url="$2" icon="$3"
    [ -f "$HOME/.local/share/applications/$name.desktop" ] && return 0
    omarchy-webapp-install "$name" "$url" "$icon" >/dev/null || warn "Web app $name failed"
}
install_webapp Notion "https://www.notion.so/" "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png/notion.png"
install_webapp Figma "https://www.figma.com/" "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png/figma.png"
ok "Apps installed"

# -------- keyd (Caps Lock -> Meh) --------
info "Configuring keyd..."
sudo install -Dm644 "$REPO_ROOT/linux/keyd/default.conf" /etc/keyd/default.conf
sudo systemctl enable --now keyd
sudo keyd reload
ok "Caps Lock is now Meh (hold) / Escape (tap)"

# -------- Battery --------
# Docked all day: charge only below 75%, stop at 80%.
sudo install -Dm644 "$REPO_ROOT/linux/udev/90-battery-charge-limit.rules" /etc/udev/rules.d/90-battery-charge-limit.rules
sudo udevadm trigger --subsystem-match=power_supply --action=change

# -------- Clamshell --------
# On power, a closed lid doesn't suspend (keyboard/mouse wake the displays).
sudo install -Dm644 "$REPO_ROOT/linux/logind/30-clamshell-on-power.conf" /etc/systemd/logind.conf.d/30-clamshell-on-power.conf
sudo systemctl reload systemd-logind

# -------- ~/dotfiles-public alias --------
# Configs and aliases refer to ~/dotfiles-public (the Mac path).
if [ "$REPO_ROOT" != "$HOME/dotfiles-public" ] && [ ! -e "$HOME/dotfiles-public" ]; then
    ln -s "$REPO_ROOT" "$HOME/dotfiles-public"
    ok "Linked ~/dotfiles-public -> $REPO_ROOT"
fi

# -------- Stow --------
info "Stowing dotfiles..."
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
backup_target() {
    local target="$1"
    if [ -L "$target" ]; then
        # Already ours? Leave it for stow --restow.
        [[ "$(readlink -f "$target")" == "$REPO_ROOT"/* ]] && return
        rm -f "$target"
    elif [ -e "$target" ]; then
        mkdir -p "$BACKUP_DIR"
        mv "$target" "$BACKUP_DIR/"
        warn "Backed up $target"
    fi
}
for dir in "$REPO_ROOT"/config/*/; do
    name=$(basename "$dir")
    [[ "$name" =~ $MAC_ONLY ]] && continue
    backup_target "$HOME/.config/$name"
done
for file in "$REPO_ROOT"/zsh/.[!.]*; do
    backup_target "$HOME/$(basename "$file")"
done
stow --dir="$REPO_ROOT" --target="$HOME/.config" --restow \
    --ignore=automatic_backups --ignore="$MAC_ONLY" config
stow --dir="$REPO_ROOT" --target="$HOME" --restow zsh
mkdir -p "$HOME/.local/bin"
# project, dotfiles-focus and theme-* (same links as on the Mac).
bash "$REPO_ROOT/scripts/link-commands.sh" ||
    warn "Some commands in ~/.local/bin point elsewhere; move them aside and re-run"
for cmd in "$REPO_ROOT"/linux/bin/*; do
    ln -sf "$cmd" "$HOME/.local/bin/$(basename "$cmd")"
done
ok "Dotfiles stowed"

# Claude desktop: use GNOME Keyring instead of plain-text secrets
backup_target "$HOME/.config/claude-desktop-flags.conf"
ln -sf "$REPO_ROOT/linux/claude/claude-desktop-flags.conf" "$HOME/.config/claude-desktop-flags.conf"

# -------- Hyprland --------
info "Linking Hyprland Mac layer..."
HYPR="$HOME/.config/hypr"
for f in monitors.lua mac-layer.lua hyprsunset.conf; do
    backup_target "$HYPR/$f"
    ln -sf "$REPO_ROOT/linux/hypr/$f" "$HYPR/$f"
done
if ! grep -q 'require("hypr.mac-layer")' "$HYPR/hyprland.lua"; then
    sed -i 's|^require("hypr.autostart")$|&\n\n-- Mac workflow parity (CapsLock layer, workspaces, app rules). Lives in ~/dotfiles/linux/hypr.\nrequire("hypr.mac-layer")|' "$HYPR/hyprland.lua"
fi
if pgrep -x Hyprland >/dev/null; then
    hyprctl reload >/dev/null
    errors=$(hyprctl configerrors)
    [ -z "$errors" ] && ok "Hyprland reloaded cleanly" || warn "Hyprland config errors: $errors"
fi

# -------- Omarchy bar: Mac workspace names --------
info "Linking bar workspace widget..."
PLUGINS="$HOME/.config/omarchy/plugins"
mkdir -p "$PLUGINS"
for plugin in mo.workspaces mo.github mo.calendar mo.desktop; do
    backup_target "$PLUGINS/$plugin"
    ln -sfn "$REPO_ROOT/linux/omarchy/plugins/$plugin" "$PLUGINS/$plugin"
done
# Bar layout (widgets, world clock cities) and idle timings live in
# linux/omarchy/shell.json; the rest of shell.json (dock etc.) stays as it is.
SHELL_JSON="$HOME/.config/omarchy/shell.json"
[ -f "$SHELL_JSON" ] || echo '{}' >"$SHELL_JSON"
if ! jq -e --slurpfile want "$REPO_ROOT/linux/omarchy/shell.json" \
    '.bar.layout == $want[0].bar.layout and .idle == $want[0].idle' "$SHELL_JSON" >/dev/null; then
    cp "$SHELL_JSON" "$SHELL_JSON.bak.$(date +%s)"
    jq --slurpfile want "$REPO_ROOT/linux/omarchy/shell.json" \
        '.bar.layout = $want[0].bar.layout | .idle = $want[0].idle' "$SHELL_JSON" >"$SHELL_JSON.tmp" &&
        mv "$SHELL_JSON.tmp" "$SHELL_JSON"
    ok "Bar layout and idle timings applied"
fi
# Calendar widget: private iCal links, one per line (never in the repo).
CALENDARS="$HOME/.config/mo/calendars"
if [ ! -f "$CALENDARS" ]; then
    mkdir -p "$(dirname "$CALENDARS")"
    printf '%s\n' '# iCal links for the next-event widget in the bar, one per line.' \
        '# Google Calendar > Settings > (calendar) > Secret address in iCal format' >"$CALENDARS"
    chmod 600 "$CALENDARS"
fi
# App icons in the bar use the Mac's sketchybar-app-font (not packaged for Arch).
APP_FONT="$HOME/.local/share/fonts/sketchybar-app-font.ttf"
if [ ! -f "$APP_FONT" ]; then
    curl -fsSL --create-dirs -o "$APP_FONT" \
        https://github.com/kvndrsslr/sketchybar-app-font/releases/latest/download/sketchybar-app-font.ttf &&
        fc-cache -f "$(dirname "$APP_FONT")" >/dev/null || warn "Could not download sketchybar-app-font"
fi
omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
# Desktop widgets (clock, world clocks, agenda, system) are a service plugin.
omarchy plugin enable mo.desktop >/dev/null 2>&1 || true

# Same font as Ghostty everywhere (bar, menus, other terminals). font set also
# rewrites kitty.conf, which lives in this repo: keep the Mac's value.
if [ "$(omarchy font current 2>/dev/null)" != "FiraCode Nerd Font" ]; then
    omarchy font set "FiraCode Nerd Font" >/dev/null 2>&1 || warn "Could not set font"
    git -C "$REPO_ROOT" checkout -- config/kitty/kitty.conf 2>/dev/null || true
fi

# -------- Shell + terminal --------
if [ "$(getent passwd "$USER" | cut -d: -f7)" != "/usr/bin/zsh" ]; then
    info "Switching login shell to zsh..."
    chsh -s /usr/bin/zsh
fi
# -------- Audio --------
# Brio mic preferred whenever it's plugged in (desk-audio handles speakers).
WP_CONF="$HOME/.config/wireplumber/wireplumber.conf.d"
mkdir -p "$WP_CONF"
for f in "$REPO_ROOT"/linux/wireplumber/*.conf; do
    ln -sf "$f" "$WP_CONF/$(basename "$f")"
done

omarchy-default-terminal ghostty >/dev/null 2>&1 || warn "Could not set Ghostty as default terminal"
GHOSTTY_LOCAL="$REPO_ROOT/config/ghostty/local"
[ -f "$GHOSTTY_LOCAL" ] || printf '%s\n' '# Omarchy: Hyprland already applies window opacity to terminals.' 'background-opacity = 0.95' 'font-size = 12' \
    '# Colours follow the Omarchy theme (overrides the Mac'"'"'s Tomorrow Night).' \
    'config-file = ?"~/.local/state/omarchy/current/theme/ghostty.conf"' >"$GHOSTTY_LOCAL"

# -------- Syncthing --------
# Folder sync with the Mac (web UI: http://localhost:8384).
systemctl --user enable --now syncthing.service >/dev/null 2>&1 || warn "Could not start Syncthing"

# -------- Dock monitors --------
# Resets the Dells when they stay black after the lock screen (MST error).
mkdir -p "$HOME/.config/systemd/user"
ln -sf "$REPO_ROOT/linux/systemd/dock-display-recover.service" "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
systemctl --user enable --now dock-display-recover.service >/dev/null 2>&1 || warn "Could not start dock-display-recover"
# Sound follows Bluetooth headphones (AirPods) in and out.
ln -sf "$REPO_ROOT/linux/systemd/audio-follow.service" "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
systemctl --user enable --now audio-follow.service >/dev/null 2>&1 || warn "Could not start audio-follow"

# -------- Claude Code status line --------
"$REPO_ROOT/claude/install.sh" || warn "Could not set up the Claude status line"

# -------- tmux plugins --------
TPM_DIR="$HOME/.config/tmux/plugins/tpm"
if [ ! -d "$TPM_DIR" ]; then
    info "Installing tmux plugins..."
    git clone -q https://github.com/tmux-plugins/tpm "$TPM_DIR"
    tmux start-server \; source-file "$HOME/.config/tmux/tmux.conf" 2>/dev/null || true
    "$TPM_DIR/bin/install_plugins" >/dev/null 2>&1 || warn "Run 'Ctrl-s I' in tmux to install plugins"
fi

info "Done. Log out and back in for zsh to become your login shell."
