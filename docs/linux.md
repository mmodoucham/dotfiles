# Arch Linux + Hyprland

The same repo drives both machines. Shared configs (nvim, tmux, zsh, Ghostty,
starship, lazygit, yazi, btop, bat, zed, theme) are stowed on both; platform-only
directories are skipped by `scripts/lib/os.sh`.

| macOS | Arch / Hyprland | Config |
|:--|:--|:--|
| AeroSpace | Hyprland | `config/hypr/` |
| Karabiner (CapsLock = Meh) | keyd | `system/keyd/default.conf` -> `/etc/keyd/` |
| Sketchybar | Waybar | `config/waybar/` |
| JankyBorders | Hyprland borders | `hyprland.conf` |
| Raycast | fuzzel (`Super+Space`) | `config/fuzzel/` |
| Hammerspoon app toggles | `hypr/scripts/toggle-app.sh` | `keybinds.conf` |
| Hammerspoon swipe | `gesture = 3, horizontal, workspace` | `hyprland.conf` |
| Focus / DND (`dotfiles-focus`) | mako `do-not-disturb` mode | `scripts/focus.sh` |
| Brewfile | `packages/arch/{pacman,aur}.txt` | |
| Maccy | cliphist (`Super+Shift+V`) | |
| `Cmd+Shift+3/4/5` screenshots | grim + slurp, same keys on Super | |

## Install

1. Run `archinstall` with a minimal profile (no desktop), PipeWire audio and
   NetworkManager.
2. As your user: `git clone <this repo> ~/dotfiles-public`
3. `bash ~/dotfiles-public/scripts/setup.sh` (dispatches to `setup-arch.sh`).
4. Edit `~/.config/hypr/monitors.local.conf`, log out, run `Hyprland`.
5. `hyprctl configerrors` should print nothing, and `make doctor` should report 0 failures.

## Keys

- **CapsLock (hold)**: identical to macOS. Every AeroSpace and Hammerspoon
  binding exists on the same keys (`config/hypr/keybinds.conf`).
- **CapsLock (tap)**: Escape.
- **Super = Cmd**: `Super+C/V/X/Z/A/S/F/T/W/N/L/R/...` work like on the Mac.
  `hypr/scripts/mac-key.sh` re-sends them as `Ctrl+key` to normal apps and
  as `Ctrl+Shift+key` to terminals (Ghostty, kitty, foot, Alacritty, WezTerm),
  matching their Linux defaults, so `Ctrl+C` still interrupts.
  A Cmd shortcut missing from `keybinds.conf` reaches the app as plain Super.

## Known differences

- Accordion layouts are Hyprland groups (tabbed), toggled with the same keys.
- Window rules match Wayland classes (`hyprctl clients`), not macOS app names.
- Rule syntax targets Hyprland 0.53+ (`windowrule = <effect>, match:<prop> <regex>`). Hyprland changes config syntax between
  releases; if `hyprctl configerrors` reports problems after an upgrade, fix
  `rules.conf` first.
