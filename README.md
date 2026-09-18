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
- **Theme Switcher** -- One command (`theme-switch`) applies a palette across Ghostty, tmux, sketchybar, borders, btop, bat, and Neovim. Ships with catppuccin-mocha, kanagawa, rose-pine-moon, tokyo-night, and warm-dark.
- **Hammerspoon Automations** -- Quake-style app toggles, monitor hotplug handling, and auto Do-Not-Disturb on calls.
- **Interactive Cheatsheet** -- A searchable HTML reference with a practice quiz (`cheat` to open).

---

## Tools & Packages

| Tool | Description | Config |
|:-----|:------------|:-------|
| [AeroSpace](https://github.com/nikitabobko/AeroSpace) | Tiling window manager | `aerospace.toml` |
| [Karabiner-Elements](https://karabiner-elements.pqrs.org/) | Keyboard remapping (Meh key) | `karabiner/` |
| [Ghostty](https://ghostty.org/) | Primary terminal emulator | `ghostty.conf` |
| [tmux](https://github.com/tmux/tmux) | Terminal multiplexer + session persistence | `tmux.conf` |
| [Sketchybar](https://github.com/FelixKratz/SketchyBar) | Custom macOS status bar (Lua) | `sketchybar/` ([docs](config/sketchybar/README.md)) |
| [JankyBorders](https://github.com/FelixKratz/JankyBorders) | Window border highlights | `bordersrc` |
| [Starship](https://starship.rs/) | Shell prompt | `starship.toml` |
| [Neovim](https://neovim.io/) | Editor (LazyVim) | `nvim/` ([docs](config/nvim/README.md)) |
| [Hammerspoon](https://www.hammerspoon.org/) | macOS automation (app toggles, monitors, DND) | `hammerspoon/` ([docs](config/hammerspoon/README.md)) |
| [sesh](https://github.com/joshmedeski/sesh) | tmux session manager | `sesh/sesh.toml` |
| [btop](https://github.com/aristocratos/btop) | Resource monitor | `btop/` |
| [bat](https://github.com/sharkdp/bat) | cat with syntax highlighting | `bat/` |
| [fastfetch](https://github.com/fastfetch-cli/fastfetch) | System info on shell start | `fastfetch/` |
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
│   ├── bat/             # bat config + themes
│   ├── borders/         # Window borders
│   ├── brew/            # Brewfile (all packages)
│   ├── btop/            # Resource monitor + themes
│   ├── editors/         # Extension manifests (VS Code, Cursor, Zed)
│   ├── fastfetch/       # System info on shell start
│   ├── ghostty/         # Terminal emulator
│   ├── git/             # Git config
│   ├── hammerspoon/     # macOS automation (Lua)
│   ├── karabiner/       # Meh key remap
│   ├── kitty/           # Alt terminal
│   ├── lazygit/         # Lazygit config
│   ├── neofetch/        # System info (legacy)
│   ├── nvim/            # Neovim (LazyVim)
│   ├── raycast/scripts/ # Raycast script commands
│   ├── sesh/            # tmux session manager
│   ├── sketchybar/      # Status bar (Lua)
│   ├── starship/        # Prompt
│   ├── theme/           # Theme switcher + palettes
│   ├── tmux/            # tmux + sessionizer
│   └── zsh/             # Shell config (single source of truth)
├── docs/
│   ├── site/            # Interactive cheatsheet (HTML)
│   └── workflow-cheatsheet.md
├── scripts/
│   ├── setup.sh         # Full automated setup
│   ├── uninstall.sh     # Tear everything down
│   ├── stow.sh          # Re-symlink after adding configs
│   ├── aerospace-setup.sh
│   ├── macos-defaults.sh    # System defaults for a keyboard-driven workflow
│   ├── sync-extensions.sh   # Install editor extensions from config/editors/
│   ├── dotfiles-sync.sh     # Commit and push dotfiles changes
│   ├── mkproject.sh         # Scaffold a project + tmux session
│   └── extract.sh           # Universal archive extractor
├── tests/               # bats tests for the shell scripts
└── zsh/                 # Home-dir dotfiles (stowed to ~/)
```

Managed with **GNU Stow**. `config/` symlinks to `~/.config/`, `zsh/` symlinks to `~/`.

Component docs: [Neovim](config/nvim/README.md), [Sketchybar](config/sketchybar/README.md), [Hammerspoon](config/hammerspoon/README.md).

Linting and tests run through pre-commit (`pre-commit run --all-files`) and in CI. Shell scripts are tested with [bats](https://github.com/bats-core/bats-core): `bats tests`.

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

### 5. Pick a Theme

`setup.sh` links `theme-switch`, `theme-cycle`, and `theme-list` into `~/.local/bin` (run `scripts/stow.sh` to redo this later).

```bash
theme-switch
```

No arguments opens an fzf picker; `theme-switch <name>` applies one directly. The active theme is stored in `config/theme/current`.

### 6. Set Up Your Monitors

The shipped config is pinned to the author's two Dell monitors (`DELL S2721HS` and `DELL SE2725H`). On any other hardware those names match nothing, so AeroSpace falls back to its defaults and your workspaces will not land where you expect. Adapt it in three steps.

**Step 1: Find your monitor names.** With all your displays connected:

```bash
aerospace list-monitors
```

```
1 | DELL S2721HS
2 | DELL SE2725H
```

The name is the second column. It is the same string macOS shows in System Settings > Displays, and the same one Hammerspoon logs when the layout changes.

**Step 2: Choose how to refer to each monitor.** AeroSpace accepts a name, a regex, or one of these aliases anywhere the config takes a monitor:

| Pattern | Matches | Use when |
|---------|---------|----------|
| `main` | The primary display (the one with the menu bar) | You want it to work with any model |
| `secondary` | The non-primary display (only with exactly two monitors) | Two-monitor setups |
| `built-in` | The laptop's built-in screen | MacBook plus external |
| `'^DELL S27'` | Any name matching the regex | One rule for a family of models |
| `'LG ULTRAWIDE'` | Exact name from `list-monitors` | You need to tell identical-role monitors apart |

Aliases are the most portable choice: nothing in the config needs to change when you swap monitors.

**Step 3: Update both places in `config/aerospace/aerospace.toml`.** Because the config is symlinked by Stow, edits apply to `~/.config/aerospace/aerospace.toml` directly.

1. `[workspace-to-monitor-force-assignment]` decides which workspaces live on which monitor. A list gives a fallback order, and the first monitor that is connected wins:

   ```toml
   [workspace-to-monitor-force-assignment]
   1 = 'main'
   2 = 'main'
   # ...
   A = ['secondary', 'main']   # falls back to main when only one monitor is connected
   C = ['secondary', 'main']
   ```

2. `[gaps]` sets per-monitor spacing. The last entry is the fallback for any monitor not listed, so you can delete the named entries and keep only the plain number:

   ```toml
   [gaps]
   outer.top = [{ monitor.main = 40 }, 5]   # extra top gap on the main display for sketchybar
   inner.horizontal = 7
   inner.vertical = 5
   ```

Then reload with `CapsLock + Shift + ;` then `Esc` (or run `aerospace reload-config`) and confirm:

```bash
aerospace list-workspaces --monitor all --format '%{workspace} -> %{monitor-name}'
```

**Common setups**

| Setup | What to do |
|-------|-----------|
| One monitor (e.g. laptop only) | Delete the `[workspace-to-monitor-force-assignment]` section. All workspaces live on the one screen. |
| Laptop + one external | Use `main` for the workspaces you want on your primary display and `['secondary', 'main']` for the rest. Use `built-in` if you want the laptop screen to have its own set. |
| Two identical monitors | Names collide, so use `main` and `secondary` rather than model names. |
| Three or more monitors | `secondary` no longer applies. Use exact names or regexes from `list-monitors`. |
| Docking and undocking | Nothing to do. Hammerspoon (`monitors.lua`) reloads AeroSpace on every display change so the assignments re-apply, and sketchybar refreshes. Fallback lists keep workspaces reachable while a monitor is unplugged. |

**Tip:** if a workspace opens on the wrong screen, run `aerospace list-monitors` again. Monitor names can change slightly between cables or macOS versions, which is another reason to prefer `main` and `secondary`.

The `on-window-detected` rules that send apps to workspaces refer to workspace names only, so they need no changes.

### 7. Machine-Local Overrides

Project shortcuts, client paths, and secrets belong in `~/.zshrc.local`, which is sourced at the end of `.zshrc` and never committed:

```bash
cp ~/.config/zsh/.zshrc.local.example ~/.zshrc.local
```

### 8. Verify

- New terminal loads Starship prompt and aliases
- `CapsLock+1` switches to workspace 1 (AeroSpace)
- `Cmd+Space` opens Raycast
- `tmux` starts with the active theme applied
- `theme-list` shows the available themes and marks the active one
- `lg` opens lazygit, `z` works for directory jumping

---

## Workflow Overview

### Monitor Layout

The default config assumes two monitors and splits workspaces between them. To match your own hardware, see [Set Up Your Monitors](#6-set-up-your-monitors).

| Monitor | Workspaces |
|---------|------------|
| Primary (`DELL S2721HS` in the shipped config) | 1 (Browser), 2 (Terminal), 3 (Code), 4 (Creative), 5 (Dev Tools), 6-9 |
| Secondary (`DELL SE2725H` in the shipped config) | A (Misc), C (Comms), D (Docs), M (Media), R (Roam) |

### Key Shortcuts

| Action | Shortcut |
|--------|----------|
| Switch workspace | `CapsLock + 1-9` or `A/B/C/D/R` |
| Move window to workspace | `CapsLock + Shift + key` |
| Focus left/down/up/right | `CapsLock + H/J/K/L` |
| Toggle previous workspace | `CapsLock + Tab` |
| Focus next monitor | `CapsLock + N` |
| Service mode (app combos, volume, splits) | `CapsLock + Shift + ;` |
| tmux split pane | `Ctrl+S, V` or `Ctrl+S, S` |
| tmux sessionizer | `Ctrl+S, F` or `ts` |
| Smart cd | `z <term>` |
| Lazygit | `lg` |
| Open cheatsheet | `cheat` |
| Switch theme | `theme-switch [name]` |
| Cycle theme | `theme-cycle [next\|prev]` |

Full reference: `open ~/dotfiles-public/docs/site/index.html` or run `cheat`.

---

## Uninstallation

```bash
cd ~/dotfiles-public/scripts
./uninstall.sh --dry-run   # show what would be removed
./uninstall.sh             # remove Brewfile packages, symlinks, and services
./uninstall.sh --all       # also remove every other Homebrew package and Homebrew itself
```

The default keeps Homebrew and any packages you installed outside this setup. Requires `sudo`.

> [!WARNING]
> `--all` removes every Homebrew package on the machine. Back up first with `brew bundle dump`.

---

## Screenshots

![Primary Monitor](./primary-horizontal-monitor.png)
![Secondary Monitor](./second-vertical-monitor.png)
