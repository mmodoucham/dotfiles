# Workflow Cheatsheet

A quick reference for navigating your setup: AeroSpace (window manager), tmux (terminal multiplexer), Zsh (shell), and Zed (editor).

See the [generated shortcut reference](shortcuts.md) for exact, case-sensitive bindings from configuration. Regenerate it with `make shortcuts`; `make check-shortcuts` detects drift.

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
| `CapsLock + 1-9` | Switch to workspace 1-9 (primary monitor) |
| `CapsLock + A` | Workspace A - Misc (Figma) |
| `CapsLock + B` | Workspace B - Spare (no app or monitor assignment) |
| `CapsLock + C` | Workspace C - Comms (Discord, WhatsApp, Telegram, Zoom, Teams) |
| `CapsLock + D` | Workspace D - Docs (Obsidian, Notion, Apple Notes) |
| `CapsLock + M` | Workspace M - Media (Spotify, VLC) |
| `CapsLock + R` | Workspace R - Roam |
| `CapsLock + Tab` | Toggle back to previous workspace |

### Moving Windows

| Keys | Action |
|------|--------|
| `CapsLock + Shift + 1-9` | Move window to workspace 1-9 |
| `CapsLock + Shift + A/B/C/D/M/R` | Move window to named workspace |
| `CapsLock + Shift + Tab` | Move workspace to other monitor |

### Focus and Movement

| Keys | Action |
|------|--------|
| `CapsLock + H/J/K/L` | Focus left/down/up/right |
| `CapsLock + Shift + H/J/K/L` | Move window left/down/up/right |
| `CapsLock + N` | Focus next monitor |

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
| `C` | Open project picker, Zed, and tmux |
| `D` | Launch docs setup (Obsidian + Notion) |
| `M` | Launch comms setup (Discord + WhatsApp + Teams + Slack) |
| `E` | Launch creative setup (Photoshop + Premiere + OBS) |
| `T` | Launch dev tools setup (Postman + MongoDB + Docker) |
| `Backspace` | Close all windows except current |
| `Shift + Backspace` | Close ALL windows on workspace |
| `Up/Down` | Volume up/down |
| `Shift + Down` | Mute |

### Monitor Layout

| Monitor | Workspaces |
|---------|------------|
| Main | 1 (Browser), 2 (Terminal), 3 (Code), 4 (Creative), 5 (Dev Tools), 6-9 |
| Secondary (falls back to main) | A (Misc), C (Comms), D (Docs), M (Media), R (Roam) |

---

## tmux - Terminal Multiplexer

The prefix key is **Ctrl + S**.

### Panes

| Keys | Action |
|------|--------|
| `Prefix + V` | Split vertical (side by side) |
| `Prefix + S` | Split horizontal (top/bottom) |
| `Ctrl + H/J/K/L` | Navigate panes (seamless with nvim splits) |
| `Prefix + H/J/K/L` | Navigate panes (fallback) |
| `Alt + H/J/K/L` | Resize pane left/down/up/right (no prefix) |

### Windows and Sessions

| Keys | Action |
|------|--------|
| `Prefix + C` | New window (same directory) |
| `Prefix + 1-9` | Switch to window number |
| `Prefix + N / P` | Next / previous window |
| `Prefix + Shift + S` | Session switcher (tree view) |
| `Prefix + F` / `Prefix + Shift + T` | Shared project picker |
| `Prefix + Shift + X` | Kill current session (with confirmation) |
| `Prefix + \`` | Scratch popup terminal (throwaway shell) |
| `Prefix + G` | Claude Code popup (current directory) |
| `Prefix + Shift + G` | Claude Code continue conversation |
| `Prefix + R` | Reload tmux config |

### Session Persistence

- **tmux-resurrect** saves and restores sessions (panes, layout, working dirs)
- **tmux-continuum** auto-saves every 10 minutes and restores on tmux start
- Layouts and working directories can be restored after reboot; running processes are not guaranteed to resume

### General

- Mouse support is enabled (scroll, click to focus panes)
- Windows start numbering at 1
- Status bar is at the top (Catppuccin Macchiato theme)

---

## Neovim

Leader key is **Space**. Plugins auto-install on first launch via lazy.nvim.

### Navigation

| Keys | Action |
|------|--------|
| `Ctrl + H/J/K/L` | Move between splits AND tmux panes seamlessly |
| `Shift + H` | Previous buffer |
| `Shift + L` | Next buffer |
| `<leader>bd` | Delete buffer |
| `-` | Open parent directory (oil.nvim inline) |
| `<leader>e` | File explorer (oil.nvim float) |
| `<leader>E` | File explorer (oil.nvim full) |
| `<C-d>` / `<C-u>` | Scroll down/up (smooth, centered) |
| `Ctrl + Arrow keys` | Resize splits |
| `<leader>a` | Select all |
| `<leader>q` | Quit |
| `<leader>L` | Open Lazy plugin manager |
| `<leader>M` | Open Mason LSP manager |

### File Finding (Telescope)

| Keys | Action |
|------|--------|
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fb` | Buffers |
| `<leader>fh` | Help tags |
| `<leader>fr` | Recent files |
| `<leader>fw` | Grep word under cursor |
| `<leader>fd` | Find diagnostics |
| `<leader>ft` | Find TODOs |

### LSP

| Keys | Action |
|------|--------|
| `gd` | Go to definition |
| `gr` | Go to references |
| `gI` | Go to implementation |
| `gy` | Go to type definition |
| `K` | Hover documentation |
| `<leader>ca` | Code action |
| `<leader>cr` | Rename symbol |
| `<leader>cd` | Line diagnostics |
| `[d` / `]d` | Prev/next diagnostic |

### Git (gitsigns)

| Keys | Action |
|------|--------|
| `]h` / `[h` | Next/prev hunk |
| `<leader>gs` | Stage hunk |
| `<leader>gr` | Reset hunk |
| `<leader>gS` | Stage buffer |
| `<leader>gu` | Undo stage hunk |
| `<leader>gp` | Preview hunk |
| `<leader>gb` | Blame line |
| `<leader>gB` | Toggle inline blame |
| `<leader>gd` | Diff this |
| `<leader>gc` | Git commits (Telescope) |
| `<leader>gf` | Git changed files (Telescope) |

### Editing

| Keys | Action |
|------|--------|
| `gcc` | Toggle line comment |
| `gc` (visual) | Toggle comment selection |
| `ys{motion}{char}` | Add surround (e.g. `ysiw"`) |
| `ds{char}` | Delete surround |
| `cs{old}{new}` | Change surround |
| `Alt + J/K` | Move line(s) up/down |
| `<` / `>` (visual) | Indent and stay in visual mode |
| `<leader>p` (visual) | Paste without yanking |
| `<leader>d` | Delete without yanking |
| `<leader>rw` | Replace word under cursor (project-wide) |
| `]t` / `[t` | Next/prev TODO comment |

### Windows

| Keys | Action |
|------|--------|
| `<leader>wv` | Split vertical |
| `<leader>ws` | Split horizontal |
| `<leader>wc` | Close split |
| `<leader>wo` | Close other splits |
| `<leader>w` | Save file |
| `Esc Esc` (terminal) | Exit terminal mode |

### File Explorer (oil.nvim)

| Keys | Action |
|------|--------|
| `-` | Open parent directory |
| `<CR>` | Open file/directory |
| `Ctrl + V` | Open in vertical split |
| `Ctrl + S` | Open in horizontal split |
| `Ctrl + P` | Preview file |
| `g.` | Toggle hidden files |
| `g\` | Toggle trash view |
| `gs` | Change sort |
| `q` or `Esc` | Close explorer |

### Claude Code (from Neovim)

| Keys | Action |
|------|--------|
| `<leader>cc` | Open Claude in tmux pane (right split) |
| `<leader>cC` | Open Claude in tmux popup (85%) |
| `<leader>cR` | Continue last Claude conversation |

### Completion (blink.cmp)

| Keys | Action |
|------|--------|
| `Tab` / `Shift+Tab` | Cycle completions |
| `Enter` | Accept completion |
| `Ctrl + Space` | Trigger completion menu |
| `Ctrl + E` | Dismiss completion |
| `Ctrl + B/F` | Scroll documentation |

### Plugins Summary

| Plugin | Purpose |
|--------|---------|
| blink.cmp | LSP completion + snippets |
| gitsigns | Inline git hunks, blame, staging |
| oil.nvim | File explorer as editable buffer |
| vim-tmux-navigator | Seamless nvim/tmux pane navigation |
| nvim-autopairs | Auto-close brackets and quotes |
| nvim-surround | Add/change/delete surroundings |
| Comment.nvim | Toggle comments |
| indent-blankline | Vertical indent guides |
| todo-comments | Highlight and find TODOs |
| neoscroll | Smooth animated scrolling |
| dressing.nvim | Better UI for prompts and selects |
| nvim-colorizer | Inline hex color preview |
| nvim-bqf | Enhanced quickfix list |
| vim-illuminate | Highlight word under cursor |
| Telescope | Fuzzy finder for everything |
| Treesitter | Syntax highlighting |
| Trouble | Diagnostics panel |
| which-key | Keymap discovery |

### Automatic Behaviors

- Trailing whitespace stripped on save
- Cursor position restored when reopening files
- Splits auto-resize when terminal resizes
- Help/quickfix/lspinfo close with `q`
- Terminal buffers have no line numbers
- Parent directories auto-created on save
- Hex colors shown inline in CSS/JS/HTML/Lua

---

## Zsh - Shell Shortcuts

### Smart Navigation (Zoxide)

| Command | Action |
|---------|--------|
| `z <term>` | Jump to most-used matching directory |
| `zi <term>` | Interactive directory picker with fzf |
| `1d` to `5d` | Go up 1-5 directories |
| `dotfiles` | cd to ~/dotfiles-public |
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
| `project` / `ts` | Pick a project, open Zed, and resume tmux |

### File Listing (eza)

| Command | Action |
|---------|--------|
| `ls` | List with icons, directories first |
| `ll` | Detailed list with git status |
| `la` | List all including hidden |
| `lt` | List sorted by modification time |
| `ld` | List directories only |
| `tree` | Tree view (3 levels deep) |
| `lu` | List sorted by size (disk usage) |
| `lc` | Count files in current directory |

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
| `rm <file>` | Move to Trash (recoverable via Finder) |
| `tldr <cmd>` | Quick practical examples for a command |
| `extract <archive>` | Universal archive extractor (zip, tar, 7z, rar, etc.) |
| `mkproject <name>` | Scaffold new project, then open Zed and tmux |
| `dotfiles-sync` | Commit and push dotfiles changes |
| `macos-defaults` | Apply all macOS system defaults |
| `port <number>` | Check what's running on a port |
| `weather` | Quick weather in terminal |
| `y` | yazi file manager (cd into dir on quit) |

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

### Raycast Scripts

| Command | Action |
|---------|--------|
| Launch Creative Setup | Open Photoshop + Premiere + OBS |
| Launch Dev Tools | Open Postman + MongoDB Compass + Docker |
| Toggle Dark Mode | Switch macOS light/dark + reload sketchybar/borders |
| Quick Note | Create timestamped note in Obsidian Inbox |
| Kill Port | Kill process on a given port |
| IP Info | Show local + public IP |
| Brew Cleanup | Clean brew cache and autoremove |
| Git Status All | Scan all projects for uncommitted changes |
| Focus: Coding | Enable coding Focus mode (DND) |
| Focus: Off | Disable all Focus modes |

### Shell Features

- **Vi mode** is enabled (`bindkey -v`) -- use `Esc` to enter normal mode, `i` to insert
- **fzf** uses `fd` for speed and respects `.gitignore`, `bat` for file preview
- **Zoxide** learns your directory history; use `z` to jump by name
- **Starship** prompt shows git branch and status in-line
- **zsh-autosuggestions** -- right arrow to accept suggestion
- **zsh-syntax-highlighting** -- commands highlight as you type
- **eza** replaces `ls` -- adds icons, git status, and tree view
- **trash** replaces `rm` -- files go to Trash instead of being deleted
- **tldr** (`tldr <cmd>`) -- practical command examples, faster than `man`
- **NVM/az/gcloud lazy-loaded** -- shell starts fast, tools load on first use
- **Auto .nvmrc** -- NVM auto-switches node version when you cd into a project
- **Ghostty shell integration** -- Cmd+Up/Down jumps between prompts
- **Now Playing** -- sketchybar shows current Spotify/Music track in the bar
- **yazi** -- terminal file manager with Catppuccin theme (`y` to launch, cd on quit)
- **delta** -- beautiful side-by-side git diffs with syntax highlighting
- **Maccy** -- clipboard manager (floats over tiling windows)
- **macOS defaults** -- dock auto-hide, fast key repeat, no animations, Finder tweaks
- **Git config** -- rebase by default, auto-stash, histogram diff, delta pager, useful aliases
- **Focus modes** -- Raycast scripts to toggle coding DND on/off
- **History prefix search** -- type a prefix then Up/Down to cycle matching commands

---

## Putting It All Together

### Common Flows

**Start coding (one key):**
Service mode (`CapsLock+Shift+;`) --> `C` opens the shared project picker in Terminal, then opens Zed and resumes the selected tmux session

**Jump to any project:**
`project`, `ts`, or `Prefix+F` opens the shared picker --> fuzzy-pick a project --> Zed opens that directory and tmux resumes its session

**Quick comms check:**
`CapsLock+C` (Comms workspace) --> check messages --> `CapsLock+Tab` to jump back

**Research while coding:**
`CapsLock+1` (Browser) --> look something up --> `CapsLock+Tab` back

**Navigate without remembering paths:**
`z roas` jumps to Roasberry, `z front` jumps to frontend -- zoxide learns from usage

**Move a window:**
`CapsLock+Shift+<workspace>` moves the current window, e.g. `CapsLock+Shift+A` sends it to Misc

**Clean up a workspace:**
Service mode (`CapsLock+Shift+;`) --> `Shift+Backspace` closes all windows

**Copy a command's output:**
`some-command | copy` puts it in your clipboard

**Quick terminal split:**
`Ctrl+S, V` for side-by-side or `Ctrl+S, S` for top/bottom

**Scratch popup for quick command:**
`Ctrl+S, `` ` opens a floating popup shell -- runs a command and closes, no pane clutter

**Start a new project:**
`mkproject myapp` creates the dir, inits git, and drops you into a tmux session

**Sync your dotfiles:**
`dotfiles-sync "updated zshrc"` commits and pushes in one command

---

## Tips

1. **CapsLock+Tab** is your best friend -- it toggles between your last two workspaces instantly
2. **CapsLock+N** hops between monitors without needing to remember workspace names
3. **Sessionizer** (`ts` or `Prefix+F`) is the fastest way to switch projects in tmux
4. **Zoxide** (`z`) complements `cd` -- type partial directory names to jump
5. **Lazygit** (`lg`) is faster than individual git aliases for complex git operations
6. **fzf + Ctrl+R** is faster than `hg` for finding old commands
7. **fzf + Ctrl+T** finds files with a bat preview -- great for finding then opening files
8. Apps auto-assign to workspaces -- just open them and they land in the right place
9. Tapping **CapsLock alone** sends Escape -- useful for Vi mode in Zsh and Vim
10. tmux sessions **persist across reboots** thanks to resurrect + continuum
11. **Service mode combos** (`C`, `D`, `M`) launch full app setups with one key
12. **`rm` is safe** -- files go to Trash, recoverable from Finder
13. **`Alt+H/J/K/L`** resizes tmux panes without needing the prefix key
14. **`tree`** shows a 3-level directory tree with icons (via eza)
15. **`Ctrl+S, `` `** opens a scratch popup terminal for quick throwaway commands
16. **`mkproject`** scaffolds a new project with git + tmux session in one command
17. **`dotfiles-sync`** commits and pushes dotfiles changes without leaving the terminal
18. **`port 3000`** instantly shows what's using a port
19. **Starship** now shows the git branch in your prompt -- no need for `gb`
20. **Cmd+Up/Down** in Ghostty jumps between shell prompts (shell integration)
21. **`y`** opens yazi file manager and cd's into the directory when you quit
22. **`git undo`** soft-resets the last commit -- keeps changes staged
23. **`git d`** / **`git ds`** shows beautiful side-by-side diffs via delta
24. **Maccy** (`Cmd+Shift+V` by default) gives you clipboard history -- search and paste any previous copy
