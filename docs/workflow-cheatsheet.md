# Workflow Cheatsheet

A quick reference for navigating your setup: AeroSpace (window manager), tmux (terminal multiplexer), Zsh (shell), and Zed (editor).

**Modifier key:** Caps Lock is remapped to **Meh** (`Cmd+Ctrl+Alt`) via Karabiner-Elements.
Throughout this doc, **CapsLock** means holding Caps Lock (which sends Meh). Tapping Caps Lock alone sends **Escape**.

---

## Table of Contents

- [AeroSpace - Window Management](#aerospace---window-management)
- [tmux - Terminal Multiplexer](#tmux---terminal-multiplexer)
- [Zsh - Shell Shortcuts](#zsh---shell-shortcuts)
- [Putting It All Together](#putting-it-all-together)

---

## AeroSpace - Window Management

### Switching Workspaces

| Keys | Action |
|------|--------|
| `CapsLock + 1-4` | Switch to workspace 1-4 (left monitor) |
| `CapsLock + A` | Workspace A - Media (Spotify, VLC) |
| `CapsLock + B` | Workspace B - Docs (Obsidian, Notion, Apple Notes) |
| `CapsLock + C` | Workspace C - Comms (Discord, WhatsApp, Telegram, Zoom, Teams) |
| `CapsLock + D` | Workspace D - Misc (Figma) |
| `CapsLock + R` | Workspace R - Roam |
| `CapsLock + Tab` | Toggle back to previous workspace |

### Moving Windows

| Keys | Action |
|------|--------|
| `CapsLock + Shift + 1-4` | Move window to workspace 1-4 |
| `CapsLock + Shift + A/B/C/D/R` | Move window to named workspace |
| `CapsLock + Shift + Tab` | Move workspace to other monitor |

### Focus and Movement

| Keys | Action |
|------|--------|
| `CapsLock + H/J/K/L` | Focus left/down/up/right |
| `CapsLock + Shift + H/J/K/L` | Move window left/down/up/right |
| `CapsLock + M` | Focus next monitor |

### Layout

| Keys | Action |
|------|--------|
| `CapsLock + /` | Toggle tiles horizontal/vertical |
| `CapsLock + ,` | Toggle accordion horizontal/vertical |
| `CapsLock + S` | Vertical accordion |
| `CapsLock + W` | Horizontal accordion |
| `CapsLock + E` | Tiling layout |
| `CapsLock + F` | Native fullscreen |
| `CapsLock + Shift + Space` | Toggle floating/tiling |
| `CapsLock + Shift + -` | Shrink window |
| `CapsLock + Shift + =` | Grow window |

### Service Mode (`CapsLock + Shift + ;`)

| Keys | Action |
|------|--------|
| `Esc` | Reload config and exit service mode |
| `R` | Reset (flatten) workspace layout |
| `F` | Toggle floating/tiling |
| `H` | Split horizontal |
| `V` | Split vertical |
| `C` | Launch coding setup (Zed + Ghostty + Arc) |
| `D` | Launch docs setup (Obsidian + Notion) |
| `M` | Launch comms setup (Discord + WhatsApp + Teams) |
| `Backspace` | Close all windows except current |
| `Shift + Backspace` | Close ALL windows on workspace |
| `Up/Down` | Volume up/down |
| `Shift + Down` | Mute |

### Monitor Layout

| Monitor | Workspaces |
|---------|------------|
| DELL SE2725H (left, primary) | 1 (Browser/Arc), 2 (Ghostty), 3 (Code/Zed), 4 (OBS) |
| DELL S2721HS (right, vertical) | A (Media), B (Docs), C (Comms), D (Misc), R (Roam) |

---

## tmux - Terminal Multiplexer

The prefix key is **Ctrl + S**.

### Panes

| Keys | Action |
|------|--------|
| `Prefix + V` | Split vertical (side by side) |
| `Prefix + S` | Split horizontal (top/bottom) |
| `Prefix + H/J/K/L` | Navigate panes left/down/up/right |

### Windows and Sessions

| Keys | Action |
|------|--------|
| `Prefix + C` | New window (same directory) |
| `Prefix + 1-9` | Switch to window number |
| `Prefix + N / P` | Next / previous window |
| `Prefix + Shift + S` | Session switcher (tree view) |
| `Prefix + F` | Sessionizer (fzf project picker) |
| `Prefix + R` | Reload tmux config |

### Session Persistence

- **tmux-resurrect** saves and restores sessions (panes, layout, working dirs)
- **tmux-continuum** auto-saves every 10 minutes and restores on tmux start
- Sessions survive reboots -- just open tmux and everything is back

### General

- Mouse support is enabled (scroll, click to focus panes)
- Windows start numbering at 1
- Status bar is at the top (Catppuccin Mocha theme)

---

## Zsh - Shell Shortcuts

### Smart Navigation (Zoxide)

| Command | Action |
|---------|--------|
| `z <term>` | Jump to most-used matching directory |
| `zi <term>` | Interactive directory picker with fzf |
| `1d` to `5d` | Go up 1-5 directories |
| `dotfiles` | cd to ~/dotfiles |
| `onedrive` | cd to OneDrive |
| `github` | cd to GitHub folder |

### Projects

| Command | Action |
|---------|--------|
| `rb` | cd to Roasberry root |
| `rfe` | cd to Roasberry frontend |
| `rbe` | cd to Roasberry backend |
| `halo` | cd to halo |
| `projects` | cd to projects folder |
| `qc` | cd to quickchina |
| `ts` | tmux sessionizer (fzf project picker) |

### File Listing

| Command | Action |
|---------|--------|
| `ll` | Detailed list (long format) |
| `la` | List all including hidden |
| `lt` | List sorted by time |
| `lu` | List sorted by size (disk usage) |
| `lc` | Count files in current directory |
| `ld` | List directories only |

### Git

| Command | Action |
|---------|--------|
| `gs` | git status |
| `gb` | git branch |
| `gl` | git log (oneline) |
| `gd` | git diff |
| `gds` | git diff --staged |
| `gca` | git add all + commit |
| `gcm` | git commit -m |
| `gco` | git checkout |
| `gcb` | git checkout -b (new branch) |
| `gp` | git push |
| `gpl` | git pull |
| `gpom` | git push origin main |
| `gst` | git stash |
| `gstp` | git stash pop |
| `lg` | lazygit (full TUI) |

### Utilities

| Command | Action |
|---------|--------|
| `c` | Clear terminal |
| `h` | Show history |
| `hg <term>` | Search history for a term |
| `brewup` | Upgrade Homebrew packages |
| `take <dir>` | mkdir + cd in one command |
| `untar <file>` | Extract a .tar.gz |
| `mktar <files>` | Create a .tar.gz |

### Clipboard

| Command | Action |
|---------|--------|
| `copy` | Pipe into clipboard (`echo "hi" \| copy`) |
| `paste` | Paste clipboard contents |
| `copypath` | Copy current directory path |
| `copyfile <file>` | Copy file contents to clipboard |

### fzf (Fuzzy Finder)

| Command | Action |
|---------|--------|
| `Ctrl + R` | Fuzzy search command history |
| `Ctrl + T` | Fuzzy find files (with bat preview) |
| `Alt + C` | Fuzzy cd into directories |

### App Launchers

| Command | Action |
|---------|--------|
| `mrdp` | Microsoft Remote Desktop |
| `notion` | Notion |
| `postman` | Postman |
| `zoom` | Zoom |
| `burp` | Burp Suite |
| `cheat` | Open workflow cheatsheet |

### Claude Code

| Command | Action |
|---------|--------|
| `cc` | Claude in current directory |
| `ccc` | Continue last conversation |
| `ccr` | Claude in Roasberry root |
| `ccrf` | Claude in Roasberry frontend (file tools allowed) |
| `ccrb` | Claude in Roasberry backend (file tools allowed) |
| `cch` | Claude in halo |
| `ccqc` | Claude in quickchina |
| `ccd` | Claude in dotfiles |
| `ccplan` | Plan mode (read-only, no edits) |
| `ccauto` | Auto mode (accepts most actions) |
| `ccfast` | Use Sonnet (faster model) |
| `ccup` | Update Claude Code |

### Shell Features

- **Vi mode** is enabled (`bindkey -v`) -- use `Esc` to enter normal mode, `i` to insert
- **fzf** uses `fd` for speed and respects `.gitignore`, `bat` for file preview
- **Zoxide** replaces `cd` -- learns your habits, `z` jumps anywhere
- **Starship** prompt is active
- **zsh-autosuggestions** -- right arrow to accept suggestion
- **zsh-syntax-highlighting** -- commands highlight as you type

---

## Putting It All Together

### Common Flows

**Start coding (one key):**
Service mode (`CapsLock+Shift+;`) --> `C` launches Zed + Ghostty + Arc, each lands in the right workspace

**Jump to any project:**
`ts` or `Prefix+F` opens the sessionizer --> fuzzy-pick a project --> lands in a tmux session in that directory

**Quick comms check:**
`CapsLock+C` (Comms workspace) --> check messages --> `CapsLock+Tab` to jump back

**Research while coding:**
`CapsLock+1` (Browser) --> look something up --> `CapsLock+Tab` back

**Navigate without remembering paths:**
`z roas` jumps to Roasberry, `z front` jumps to frontend -- zoxide learns from usage

**Move a window:**
`CapsLock+Shift+<workspace>` moves the current window, e.g. `CapsLock+Shift+D` sends it to Misc

**Clean up a workspace:**
Service mode (`CapsLock+Shift+;`) --> `Shift+Backspace` closes all windows

**Copy a command's output:**
`some-command | copy` puts it in your clipboard

**Quick terminal split:**
`Ctrl+S, V` for side-by-side or `Ctrl+S, S` for top/bottom

---

## Tips

1. **CapsLock+Tab** is your best friend -- it toggles between your last two workspaces instantly
2. **CapsLock+M** hops between monitors without needing to remember workspace names
3. **Sessionizer** (`ts` or `Prefix+F`) is the fastest way to switch projects in tmux
4. **Zoxide** (`z`) replaces `cd` -- just type partial directory names and it figures it out
5. **Lazygit** (`lg`) is faster than individual git aliases for complex git operations
6. **fzf + Ctrl+R** is faster than `hg` for finding old commands
7. **fzf + Ctrl+T** finds files with a bat preview -- great for finding then opening files
8. Apps auto-assign to workspaces -- just open them and they land in the right place
9. Tapping **CapsLock alone** sends Escape -- useful for Vi mode in Zsh and Vim
10. tmux sessions **persist across reboots** thanks to resurrect + continuum
11. **Service mode combos** (`C`, `D`, `M`) launch full app setups with one key
