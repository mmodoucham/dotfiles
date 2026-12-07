# Mo's Dotfiles

Personal macOS and Omarchy (Arch + Hyprland) configuration files for a keyboard-driven workflow. One repo, same keys on both machines; see [Linux (Omarchy)](#linux-omarchy) for the Linux side. Built around tiling windows, tmux sessions, and muscle memory -- no mouse required.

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
- [Linux (Omarchy)](#linux-omarchy)
- [Uninstallation](#uninstallation)
- [Screenshots](#screenshots)

---

## Key Features

- **CapsLock as Meh Key** -- Remapped via Karabiner to `Cmd+Ctrl+Alt`. All AeroSpace keybindings use CapsLock as the modifier, avoiding conflicts with app shortcuts. Tap alone for Escape.
- **Tiling Window Manager** -- AeroSpace manages workspaces across two monitors with auto-assignment of apps.
- **tmux Session Persistence** -- Sessions auto-save every 10 minutes and restore on reboot. Sessionizer fuzzy-picks projects and creates/attaches sessions.
- **Smart Navigation** -- Zoxide learns your directories, fzf fuzzy-finds everything with bat previews.
- **Claude Code Integration** -- Pre-configured aliases to launch Claude in specific project directories with tool permissions.
- **Theme Switcher** -- One command (`theme-switch`) applies a palette across Ghostty, tmux, sketchybar, borders, btop, bat, and Neovim. Ships with all 24 Omarchy themes (same names as on the Omarchy laptop) plus catppuccin-mocha, rose-pine-moon, and warm-dark.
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
| [Zed](https://zed.dev/) | Primary project editor, Vim mode, maintenance tasks | `zed/` ([docs](config/zed/README.md)) |
| [Hammerspoon](https://www.hammerspoon.org/) | macOS automation (app toggles, monitors, DND) | `hammerspoon/` ([docs](config/hammerspoon/README.md)) |
| Project launcher | Shared project picker, Zed opener, and tmux sessions | `scripts/project.sh` |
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

`setup.sh` links `project`, `theme-switch`, `theme-cycle`, and `theme-list` into `~/.local/bin` (run `scripts/stow.sh` to redo this later).

```bash
theme-switch
```

No arguments opens an fzf picker; `theme-switch <name>` applies one directly. The active theme is stored in `config/theme/current`.

**Omarchy themes.** `config/theme/themes/` includes Omarchy's themes, generated from Omarchy's own palettes by `scripts/import-omarchy-themes.py`. Ghostty gets the theme's full 16-colour palette, btop and Neovim get Omarchy's generated colours, and the window border uses the theme's Hyprland border colour (gradients included). Refresh them when Omarchy adds or changes themes:

```bash
make omarchy-themes                                  # latest from github.com/basecamp/omarchy
make omarchy-themes OMARCHY=~/.local/share/omarchy   # on the Omarchy laptop
```

The importer never overwrites a theme file you wrote by hand. Window spacing follows Omarchy too: 5px between windows, 10px around the edges, and a 2px border. Omarchy's window animations and square corners can't be reproduced on macOS: AeroSpace doesn't animate windows, and macOS always rounds window corners.

### 6. Set Up Your Monitors

The shipped `config/aerospace/aerospace.toml` uses the `main` and `secondary` aliases, so a one- or two-monitor setup works with no edits. Workspaces `1-9` live on the main display (the one with the menu bar). Workspaces `A C D M R` live on the secondary display and fall back to main when only one monitor is connected.

Edit the config only if you want a different split, more than two monitors, or per-model rules.

**Step 1: Find your monitor names.** With all your displays connected:

```bash
aerospace list-monitors
```

```
1 | DELL S2721HS
2 | DELL SE2725H
```

The name is the second column. It is the same string macOS shows in System Settings > Displays.

**Step 2: Choose how to refer to each monitor.** AeroSpace accepts a name, a regex, or one of these aliases anywhere the config takes a monitor:

| Pattern | Matches | Use when |
|---------|---------|----------|
| `main` | The primary display (the one with the menu bar) | You want it to work with any model (default) |
| `secondary` | The non-primary display (only with exactly two monitors) | Two-monitor setups (default) |
| `built-in` | The laptop's built-in screen | MacBook plus external |
| `'^DELL S27'` | Any name matching the regex | One rule for a family of models |
| `'LG ULTRAWIDE'` | Exact name from `list-monitors` | Three or more monitors, or you need to tell them apart |

**Step 3: Edit `config/aerospace/aerospace.toml`.** Stow symlinks it, so edits apply to `~/.config/aerospace/aerospace.toml` directly.

1. `[workspace-to-monitor-force-assignment]` decides which workspaces live on which monitor. A list gives a fallback order, and the first monitor that is connected wins:

   ```toml
   [workspace-to-monitor-force-assignment]
   1 = 'main'
   A = ['secondary', 'main']   # falls back to main when only one monitor is connected
   ```

2. `[gaps]` sets per-monitor spacing. The last entry is the fallback for any monitor not listed:

   ```toml
   [gaps]
   outer.top = [{ monitor.main = 40 }, { monitor.secondary = 40 }, 5]   # room for sketchybar
   ```

Then reload with `CapsLock + Shift + ;` then `Esc` (or run `aerospace reload-config`) and confirm:

```bash
aerospace list-workspaces --monitor all --format '%{workspace} -> %{monitor-name}'
```

**Common setups**

| Setup | What to do |
|-------|-----------|
| One monitor (e.g. laptop only) | Nothing. Every workspace falls back to the one screen. |
| Laptop + one external | Nothing if the external is your menu-bar display. To give the laptop screen its own workspaces, assign them to `'built-in'`. |
| Two identical monitors | Nothing. `main` and `secondary` do not depend on model names. |
| Three or more monitors | `secondary` no longer applies. Use exact names or regexes from `list-monitors`. |
| Docking and undocking | Nothing. Hammerspoon (`monitors.lua`) reloads AeroSpace on every display change so the assignments re-apply, and sketchybar refreshes. |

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

## Linux (Omarchy)

The same repo drives an Omarchy (Arch + Hyprland) laptop, so muscle memory carries over:

```bash
~/dotfiles/scripts/setup-linux.sh
```

| Mac | Linux | Where |
|:----|:------|:------|
| Karabiner: CapsLock -> Meh (Cmd+Ctrl+Alt), tap = Esc | keyd: CapsLock -> Super+Ctrl+Alt, tap = Esc | `linux/keyd/default.conf` |
| AeroSpace bindings, service mode, app -> workspace rules | Hyprland "Mac layer" (same keys) | `linux/hypr/mac-layer.lua` |
| Hammerspoon app toggles (`CapsLock+Shift` + `Enter`, `\`, `O`, `S`, `Z`) | Launch-or-focus binds | `linux/hypr/mac-layer.lua` |
| Hammerspoon monitor hotplug | Hyprland + Omarchy (built in) | `linux/hypr/monitors.lua` |
| Sketchybar (workspace names, app icons, GitHub PRs) | Omarchy bar + `mo.workspaces` / `mo.github` widgets | `linux/omarchy/plugins/` |
| Raycast | Omarchy menu (`Super+Space`) | Omarchy |

Workspaces use Omarchy's per-monitor numbering. `CapsLock+1-9` go to slots 1-9 on the
main (horizontal) monitor. `CapsLock+A B C D M R` go to slots 1-6 on the vertical monitor,
which is what its bar shows. Monitors are matched by model in `linux/hypr/monitors.lua`.

Apps: the Brewfile's Linux equivalent is `linux/packages/pacman.txt` (official repos) and
`linux/packages/aur.txt`. Chrome, Zen, VS Code and Node go through Omarchy's own installers,
and Notion and Figma are installed as web apps. Mac-only casks (AeroSpace, Raycast, Karabiner,
AltTab, Stats, TopNotch, SF fonts, Sketchybar, borders) have Omarchy equivalents built in.
Add an app to the matching list and re-run `scripts/setup-linux.sh`.

Shared configs (zsh, tmux, nvim, ghostty, git, starship, lazygit, yazi, bat, btop, sesh)
are stowed the same way as on the Mac. `scripts/stow.sh` skips the Mac-only ones on Linux.

---

## Workflow Overview

### Open a project

The shell, tmux picker, Raycast coding setup, and `mkproject` use the same launcher:

```bash
project                         # pick a directory, open Zed, resume tmux
project ~/Documents/projects/app
project --no-editor /path/to/app # terminal-only
project --no-attach /path/to/app # open editor and prepare a detached session
project --claude /path/to/app    # also open/resume a dedicated Claude window
ts                              # shell shortcut for project
ze                              # open the current directory in Zed
```

`z` remains reserved for zoxide navigation. The launcher defaults to the `zed`
executable; set `PROJECT_EDITOR` to another executable name or absolute path
(not a command containing arguments). Install the chosen editor's CLI first.
Claude is optional and is only required with `--claude`.

Copy `config/projects/roots.local.example` to `config/projects/roots.local` to
customize picker roots. This local file is gitignored. It accepts one absolute
or `~/` path per line, with blank lines and `#` comments. Set
`PROJECT_ROOTS_FILE` to use a different file. Without a local file, the defaults
are `~/Documents/Roasberry`, `~/Documents/projects`, and `~/dotfiles-public`.

Sessions use a canonical directory path and a hash suffix, so same-named
repositories and worktrees remain separate. Existing sessions with the old
basename-only names are left intact; the first launch creates a new session.
From Raycast, a Terminal window hosts the picker/attachment when there is no
interactive terminal. No keystrokes are sent to other applications.

`mkproject <name>` creates projects under `~/Documents/projects`; set
`PROJECT_NEW_ROOT` to choose another root. The Raycast Claude shortcut uses
`ROASBERRY_PROJECT` when set, otherwise `~/Documents/Roasberry`.

After pulling these changes, run `make link` to install the `project` command,
then reload your shell and tmux configuration. Linking refuses to overwrite an
existing command or a symlink owned by another checkout; move it aside explicitly
if you intend to replace it.

### Verify and maintain

Run `make check` before publishing changes. It returns failure when a check
fails or a required verification tool is missing. `make fmt` formats supported
files and also reports tool failures. Verification tools are included in the
Brewfile. Install Git hooks separately with `make hooks-install`.

`make reload` reports which components reloaded, were skipped, or failed.
Bootstrap uses a separate temporary tmux server for plugin installation so
existing sessions are preserved. A failed package installation stops setup
before configuration migration; fix the reported failure and rerun setup.

`make doctor` performs read-only dependency and link checks, reports missing
Focus shortcuts, and lists manual macOS permission checks. Missing core tools
or incorrect links produce a nonzero exit; optional features produce warnings.
It never runs a Focus action, installs packages, or reloads services.

`make shortcuts` regenerates [the shortcut reference](docs/shortcuts.md) from
the actual configurations. `make check-shortcuts` and pre-commit catch stale
generated documentation. Python 3.11 or newer is required for these commands.

### Zed and shell startup

The managed [Zed baseline](config/zed/README.md) enables Vim mode, installs the
listed extensions, and maps `Cmd+Shift+R` to the command palette and `Cmd+Alt+T`
to the task picker. This repository's `.zed/tasks.json` provides check, test,
doctor, and shortcut-drift tasks. Existing Zed settings should be reviewed and
merged before linking; `make link` does not overwrite conflicting files.

NVM selects the nearest ancestor `.nvmrc`, including when opening a terminal
inside a project. It avoids repeated selection within the same project and
restores the default version when leaving. Missing versions are reported;
installation remains explicit. Set `nvm alias default <version>` once.

Fastfetch is opt-in: set `DOTFILES_FASTFETCH=1` in `~/.zshrc.local` to show it
once per inherited shell session. Optional pnpm completions can be generated
with `pnpm completion zsh > ~/.config/zsh/pnpm-completion.zsh`; this file is
gitignored and is loaded without regenerating it on every shell startup.

`make profile-shell` measures five normal login-shell startups. It runs your
machine-local shell configuration, so use it deliberately; it disables the
optional greeting and does not rewrite configuration. For another sample count,
run `bash scripts/profile-shell.sh 10`.

### Focus ownership

`dotfiles-focus coding` and `dotfiles-focus off` are the manual controls used by
Raycast. Hammerspoon uses the same controller for call transitions. Automation
preserves a pre-existing Focus and only releases a Focus it recorded as its own.
Requests are serialized, and failed operations are reported and retried by the
watcher. External changes to the same Focus name cannot be distinguished;
use the shared controls during calls when ownership matters.

Create the five Shortcuts described in the [Hammerspoon setup guide](config/hammerspoon/README.md)
before enabling automatic Focus. `make link` installs the controller and a safe
`~/.hammerspoon` link; an existing Hammerspoon configuration must be merged or
moved aside explicitly. Accessibility and login-item permissions remain manual.

### Monitor Layout

| Monitor | Workspaces |
|---------|------------|
| Main | 1 (Browser), 2 (Terminal), 3 (Code), 4 (Creative), 5 (Dev Tools), 6-9 |
| Secondary | A (Misc), C (Comms), D (Docs), M (Media), R (Roam) |

Main and secondary are resolved at runtime, so this works with any monitor models. To change the split, see [Set Up Your Monitors](#6-set-up-your-monitors).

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
