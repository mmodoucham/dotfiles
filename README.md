# Mo's Dotfiles

Personal macOS configuration files for a keyboard-driven workflow. Built around tiling windows, tmux sessions, and muscle memory -- no mouse required.

> [!NOTE]
> This setup is opinionated and constantly evolving. Fork it and make it your own.

---

## Table of Contents

- [Key Features](#key-features)
- [Tools & Packages](#tools--packages)
- [Structure](#structure)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Post-Installation](#post-installation)
- [Workflow Overview](#workflow-overview)
- [Uninstallation](#uninstallation)
- [Screenshots](#screenshots)

---

## Key Features

- **CapsLock as Meh Key** -- Remapped via Karabiner to `Cmd+Ctrl+Alt`. All AeroSpace keybindings use CapsLock as the modifier, avoiding conflicts with app shortcuts. Tap alone for Escape.
- **Tiling Window Manager** -- AeroSpace manages workspaces across two monitors with auto-assignment of apps.
- **tmux Session Persistence** -- Sessions auto-save every 10 minutes and restore on reboot. Sessionizer fuzzy-picks projects and creates/attaches sessions.
- **Smart Navigation** -- Zoxide learns your directories, fzf fuzzy-finds everything with bat previews.
- **Claude Code Integration** -- Pre-configured aliases to launch Claude in specific project directories with tool permissions.
- **Catppuccin Macchiato** -- Consistent color theme across terminal, tmux, sketchybar, and borders.
- **Interactive Cheatsheet** -- A searchable HTML reference with a practice quiz (`cheat` to open).

---

## Tools & Packages

| Tool | Description | Config |
|:-----|:------------|:-------|
| [AeroSpace](https://github.com/nikitabobko/AeroSpace) | Tiling window manager | `aerospace.toml` |
| [Karabiner-Elements](https://karabiner-elements.pqrs.org/) | Keyboard remapping (Meh key) | `karabiner/` |
| [Ghostty](https://ghostty.org/) | Primary terminal emulator | `ghostty.conf` |
| [tmux](https://github.com/tmux/tmux) | Terminal multiplexer + session persistence | `tmux.conf` |
| [Sketchybar](https://github.com/FelixKratz/SketchyBar) | Custom macOS status bar (Lua) | `sketchybar/` |
| [JankyBorders](https://github.com/FelixKratz/JankyBorders) | Window border highlights | `bordersrc` |
| [Starship](https://starship.rs/) | Shell prompt | `starship.toml` |
| [Neovim](https://neovim.io/) | Editor (LazyVim) | `nvim/` |
| [Raycast](https://www.raycast.com/) | Launcher + script commands | `raycast/scripts/` |
| [Zoxide](https://github.com/ajeetdsouza/zoxide) | Smart cd that learns your habits | via `.zshrc` |
| [fzf](https://github.com/junegunn/fzf) | Fuzzy finder (fd + bat powered) | via `.zshrc` |
| [Lazygit](https://github.com/jesseduffield/lazygit) | Terminal UI for git | `lg` alias |
| [Zsh](https://www.zsh.org/) | Shell with vi mode, autosuggestions, syntax highlighting | `.zshrc` |

---

## Structure

```
dotfiles-public/
├── config/
│   ├── aerospace/       # Tiling WM config
│   ├── borders/         # Window borders
│   ├── brew/            # Brewfile (all packages)
│   ├── ghostty/         # Terminal emulator
│   ├── karabiner/       # Meh key remap
│   ├── kitty/           # Alt terminal
│   ├── neofetch/        # System info
│   ├── nvim/            # Neovim (LazyVim)
│   ├── raycast/scripts/ # Raycast script commands
│   ├── sketchybar/      # Status bar (Lua)
│   ├── starship/        # Prompt
│   ├── tmux/            # tmux + sessionizer
│   └── zsh/             # Shell config (single source of truth)
├── docs/
│   ├── site/            # Interactive cheatsheet (HTML)
│   └── workflow-cheatsheet.md
├── scripts/
│   ├── setup.sh         # Full automated setup
│   ├── aerospace-setup.sh
│   └── uninstall.sh
└── zsh/                 # Home-dir dotfiles (stowed to ~/)
```

Managed with **GNU Stow**. `config/` symlinks to `~/.config/`, `zsh/` symlinks to `~/`.

---

## Prerequisites

- macOS (Apple Silicon)
- [Homebrew](https://brew.sh/) (installed automatically by setup script if missing)

---

## Installation

1. **Fork and clone:**

```bash
git clone https://github.com/<your-username>/dotfiles-public.git ~/dotfiles-public
cd ~/dotfiles-public
```

2. **Review the Brewfile** -- comment/uncomment packages you want:

```bash
open config/brew/Brewfile
```

3. **Run setup:**

```bash
cd scripts
./setup.sh
```

The script handles: Homebrew install, `brew bundle`, SbarLua, GNU Stow symlinking, TPM + tmux plugins, AeroSpace setup, borders + sketchybar services.

---

## Post-Installation

### 1. Karabiner-Elements

Open Karabiner-Elements, grant accessibility permissions, and enable the "Caps Lock -> Meh Key" rule under Complex Modifications.

### 2. Raycast Scripts

1. Open Raycast > Settings > Extensions > Script Commands
2. Click "Add Directory..." and select `~/.config/raycast/scripts`

### 3. Raycast & Spotlight Hotkeys

1. System Settings > Keyboard > Keyboard Shortcuts > Spotlight -- change to `Alt+Space`
2. Raycast > Settings > General -- set hotkey to `Cmd+Space`

### 4. tmux Plugins

Open tmux and press `Ctrl+S` then `Shift+I` to install plugins (resurrect, continuum, etc.).

### 5. Install Extras

```bash
brew install zoxide bat
```

### 6. Verify

- New terminal loads Starship prompt and aliases
- `CapsLock+1` switches to workspace 1 (AeroSpace)
- `Cmd+Space` opens Raycast
- `tmux` starts with Catppuccin theme at the top
- `lg` opens lazygit, `z` works for directory jumping

---

## Workflow Overview

### Monitor Layout

| Monitor | Workspaces |
|---------|------------|
| DELL S2721HS (primary) | 1 (Browser), 2 (Terminal), 3 (Code), 4 (Creative), 5 (Dev Tools), 6-9 |
| DELL SE2725H (secondary) | A (Misc), C (Comms), D (Docs), M (Media), R (Roam) |

### Key Shortcuts

| Action | Shortcut |
|--------|----------|
| Switch workspace | `CapsLock + 1-9` or `A/B/C/D/R` |
| Move window to workspace | `CapsLock + Shift + key` |
| Focus left/down/up/right | `CapsLock + H/J/K/L` |
| Toggle previous workspace | `CapsLock + Tab` |
| Focus next monitor | `CapsLock + M` |
| Service mode (app combos, volume, splits) | `CapsLock + Shift + ;` |
| tmux split pane | `Ctrl+S, V` or `Ctrl+S, S` |
| tmux sessionizer | `Ctrl+S, F` or `ts` |
| Smart cd | `z <term>` |
| Lazygit | `lg` |
| Open cheatsheet | `cheat` |

Full reference: `open ~/dotfiles-public/docs/site/index.html` or run `cheat`.

---

## Uninstallation

```bash
cd ~/dotfiles-public/scripts
./uninstall.sh
```

Removes Homebrew, all packages, symlinks, and config files. Requires `sudo`.

> [!WARNING]
> This removes all Homebrew packages, including ones installed outside this setup. Back up first with `brew bundle dump`.

---

## Screenshots

![Primary Monitor](./primary-horizontal-monitor.png)
![Secondary Monitor](./second-vertical-monitor.png)
