#!/usr/bin/env bash
# Bootstrap Arch Linux + Hyprland from this repo: packages, keyd, services,
# stowed configs, theme, and tmux plugins. Safe to re-run.
#
# Start from a minimal archinstall (no desktop profile), log in as your user,
# clone this repo to ~/dotfiles-public, then run: bash scripts/setup-arch.sh
set -euo pipefail

info() { printf '\n[INFO] %s\n' "$*"; }
ok() { printf '[ OK ] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*"; }
err() { printf '[FAIL] %s\n' "$*" >&2; }

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(dirname "$SCRIPT_DIR")
ARCH_RELEASE_FILE="${ARCH_RELEASE_FILE:-/etc/arch-release}"

[ -f "$ARCH_RELEASE_FILE" ] || {
    err "This script is for Arch Linux ($ARCH_RELEASE_FILE not found). On macOS use scripts/setup.sh."
    exit 1
}
[ "$EUID" -ne 0 ] || {
    err "Run as your normal user, not root; sudo is requested when needed."
    exit 1
}

# shellcheck source=lib/os.sh
source "$SCRIPT_DIR/lib/os.sh"

read_list() {
    sed -E 's/#.*//' "$1" | awk 'NF { print $1 }'
}

info "Requesting sudo access..."
sudo -v

# -------- Packages --------
info "Installing official packages..."
mapfile -t pacman_pkgs < <(read_list "$REPO_ROOT/packages/arch/pacman.txt")
sudo pacman -Syu --needed --noconfirm "${pacman_pkgs[@]}"
ok "pacman packages installed."

if ! command -v paru >/dev/null 2>&1; then
    info "Installing paru (AUR helper)..."
    build_dir=$(mktemp -d)
    trap 'rm -rf "$build_dir"' EXIT
    git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$build_dir/paru-bin"
    (cd "$build_dir/paru-bin" && makepkg -si --noconfirm)
fi

info "Installing AUR packages..."
mapfile -t aur_pkgs < <(read_list "$REPO_ROOT/packages/arch/aur.txt")
if ! paru -S --needed --noconfirm --sudoloop "${aur_pkgs[@]}"; then
    warn "Some AUR packages failed; continuing. Re-run: paru -S --needed ${aur_pkgs[*]}"
fi

# -------- keyd: CapsLock -> Meh / Escape --------
info "Configuring keyd (Karabiner equivalent)..."
sudo install -Dm644 "$REPO_ROOT/system/keyd/default.conf" /etc/keyd/default.conf
sudo systemctl enable --now keyd
sudo keyd reload || true
ok "CapsLock is now Meh (hold) / Escape (tap)."

# -------- Stow dotfiles --------
info "Stowing dotfiles..."
mkdir -p "$HOME/.config"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
foreign_re=$(dotfiles_foreign_configs_regex)
backed_up=0
backup_target() {
    local target="$1"
    if [ -L "$target" ]; then
        rm -f "$target"
    elif [ -e "$target" ]; then
        mkdir -p "$BACKUP_DIR"
        mv "$target" "$BACKUP_DIR/"
        backed_up=$((backed_up + 1))
    fi
}
for dir in "$REPO_ROOT"/config/*/; do
    name=$(basename "$dir")
    [[ "$name" =~ $foreign_re ]] && continue
    backup_target "$HOME/.config/$name"
done
for file in "$REPO_ROOT"/zsh/.*; do
    name=$(basename "$file")
    { [ "$name" = . ] || [ "$name" = .. ]; } && continue
    backup_target "$HOME/$name"
done
[ "$backed_up" -eq 0 ] || warn "Moved $backed_up existing item(s) to $BACKUP_DIR"
bash "$SCRIPT_DIR/stow.sh"

# -------- Machine-local Hyprland files --------
if [ ! -f "$REPO_ROOT/config/hypr/monitors.local.conf" ]; then
    cp "$REPO_ROOT/config/hypr/monitors.example.conf" "$REPO_ROOT/config/hypr/monitors.local.conf"
    warn "Created hypr/monitors.local.conf; set \$main/\$secondary from 'hyprctl monitors all'."
fi

# -------- Theme (generates Hyprland/Waybar/fuzzel/mako colors) --------
info "Applying theme..."
theme=$(cat "$HOME/.config/theme/current" 2>/dev/null || echo catppuccin-mocha)
DOTFILES_CONFIG="$REPO_ROOT/config" bash "$REPO_ROOT/config/theme/switch.sh" "$theme"

# -------- tmux plugins --------
TPM_DIR="$HOME/.config/tmux/plugins/tpm"
[ -d "$TPM_DIR" ] || git clone --depth 1 https://github.com/tmux-plugins/tpm "$TPM_DIR"
bash "$SCRIPT_DIR/setup-tmux.sh" || warn "tmux plugin install failed; run prefix+I inside tmux."

# -------- Login shell --------
zsh_path=$(command -v zsh)
if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$zsh_path" ]; then
    info "Setting zsh as login shell..."
    chsh -s "$zsh_path"
fi

# -------- System services (last: switching network managers can drop Wi-Fi) --------
info "Enabling system services..."
sudo systemctl enable --now bluetooth docker
xdg-user-dirs-update || true
if systemctl is-active -q systemd-networkd || systemctl is-active -q iwd; then
    sudo systemctl enable NetworkManager
    warn "NetworkManager enabled for next boot; disable systemd-networkd/iwd before rebooting."
else
    sudo systemctl enable --now NetworkManager
fi
warn "Docker: add yourself to the docker group only if you accept root-equivalent access: sudo usermod -aG docker \$USER"

info "Done. Next steps:"
echo "  1. Log out and back in (or reboot), then start Hyprland from the TTY: Hyprland"
echo "     (or install a display manager such as greetd/sddm)."
echo "  2. Edit ~/.config/hypr/monitors.local.conf for your displays."
echo "  3. Check config errors: hyprctl configerrors"
echo "  4. Add project roots in ~/.config/projects/roots.local if paths differ from macOS."
