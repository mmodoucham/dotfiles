# Rosé Pine Moon — Unified Theming Design

**Date:** 2026-05-07
**Status:** Proposed
**Scope:** Replace Catppuccin (Macchiato) across all dotfile-managed tools with Rosé Pine Moon for a clean, warm, minimal aesthetic.

## Goals

- Single coherent palette across the bar, terminal, multiplexer, editor, and TUIs.
- Reuse the existing theme-switcher abstraction in `config/sketchybar/appearance.lua`.
- Prefer first-party Rosé Pine themes shipped by each tool over hand-written palettes.
- Keep diffs surgical; do not refactor unrelated config.

## Non-Goals

- No multi-flavor switcher (Moon-only for now). Adding Main/Dawn later is a trivial follow-up.
- No new tooling, no theme-management framework.
- No visual changes to vendored plugins (`config/tmux/plugins/tmux/...`); we only configure them.

## Reference Palette — Rosé Pine Moon

| Role | Name | Hex |
|---|---|---|
| Background base | `base` | `#232136` |
| Background surface | `surface` | `#2a273f` |
| Background overlay | `overlay` | `#393552` |
| Muted text | `muted` | `#6e6a86` |
| Subtle text | `subtle` | `#908caa` |
| Primary text | `text` | `#e0def4` |
| Red / error | `love` | `#eb6f92` |
| Yellow / warning | `gold` | `#f6c177` |
| Pink / accent | `rose` | `#ea9a97` |
| Blue / info | `pine` | `#3e8fb0` |
| Cyan | `foam` | `#9ccfd8` |
| Purple / accent | `iris` | `#c4a7e7` |
| Highlight low | `hl_low` | `#2a283e` |
| Highlight med | `hl_med` | `#44415a` |
| Highlight high | `hl_high` | `#56526e` |

## Per-Tool Plan

### 1. sketchybar (`config/sketchybar/appearance.lua`)

- Rename local table `catppuccin` → `palettes`; add a `rose_pine_moon` entry.
- `build_active` keeps the same semantic aliases by mapping Rosé Pine names to Catppuccin keys consumed by widgets:
  - `text` → `text`
  - `base` → `base`, `surface` → `surface0`, `overlay` → `surface1`, `hl_med` → `surface2`
  - `muted` → `overlay0`, `subtle` → `overlay1`, `subtle` → `overlay2`
  - `love` → `red`/`maroon`, `gold` → `yellow`/`peach`, `rose` → `pink`/`flamingo`/`rosewater`
  - `pine` → `blue`/`sapphire`, `foam` → `teal`/`sky`, `iris` → `mauve`/`lavender`
  - `hl_low` → `mantle`, `base` darkened → `crust` (or reuse `hl_low`)
- Set `M.set_theme("rose_pine_moon")`.
- `accent` → `iris`; `accent_bright`/`accent_tbright` → translucent iris.
- No widget files need to change — they consume semantic keys.

### 2. tmux (`config/tmux/tmux.conf`)

- Replace TPM plugin `catppuccin/tmux` with `rose-pine/tmux`.
- Replace `set -g @catppuccin_*` options with the rose-pine equivalents (`@rose_pine_variant 'moon'`, status modules).
- Leave vendored `config/tmux/plugins/tmux/` untouched; user re-runs TPM install.

### 3. neovim (`config/nvim/lua/plugins/`)

- `colorscheme.lua`: swap `catppuccin/nvim` for `rose-pine/neovim`; set `vim.cmd.colorscheme("rose-pine-moon")`.
- `lualine.lua`: change `theme = "catppuccin"` to `theme = "rose-pine"` (plugin ships a lualine theme).
- Remove catppuccin from `lazy-lock.json` is not needed — Lazy will reconcile on next sync.

### 4. ghostty (`config/ghostty/config`)

- Set `theme = rose-pine-moon` (Ghostty ships built-in Rosé Pine themes).

### 5. kitty (`config/kitty/kitty.conf`, `config/kitty/themes/`)

- Replace `include` of any `Catppuccin-*.conf` with a new `themes/rose-pine-moon.conf` (palette table above mapped to kitty keys: `background`, `foreground`, `cursor`, `selection_*`, `color0..color15`).
- Standard ANSI mapping:
  - `color0` `#393552` (overlay), `color8` `#6e6a86` (muted)
  - `color1/9` `#eb6f92` (love)
  - `color2/10` `#3e8fb0` (pine, used as green-slot accent — kitty has no green in palette; use pine)
  - `color3/11` `#f6c177` (gold)
  - `color4/12` `#9ccfd8` (foam)
  - `color5/13` `#c4a7e7` (iris)
  - `color6/14` `#ea9a97` (rose)
  - `color7/15` `#e0def4` (text)

### 6. starship (`config/starship/starship.toml`)

- Replace `[palettes.catppuccin_*]` with `[palettes.rose_pine_moon]` containing Moon hexes.
- Set `palette = "rose_pine_moon"`.

### 7. btop (`config/btop/btop.conf`, `config/btop/themes/`)

- Drop in `themes/rose-pine.theme` from upstream `rose-pine/btop`.
- Set `color_theme = "rose-pine"` in `btop.conf`.

### 8. yazi (`config/yazi/theme.toml`)

- Use the flavor system: `[flavor] dark = "rose-pine-moon"` and install via `ya pack -a yazi-rs/flavors:rose-pine-moon`. Document the install command in commit message.
- Strip any direct catppuccin colors that conflict.

### 9. bat (`config/bat/config`)

- Change `--theme=...` to a Rosé Pine variant. bat does not ship Rosé Pine; install via `bat cache --build` after dropping a `.tmTheme` from `rose-pine/tm-theme` into `~/.config/bat/themes/`.
- Document the bootstrap command (one-time) in the commit message; the config file change itself is a one-line theme rename.

### 10. lazygit (`config/lazygit/config.yml`)

- Update `gui.theme` colors to Rosé Pine Moon hexes (activeBorderColor → iris, inactiveBorderColor → muted, selectedLineBgColor → overlay, optionsTextColor → subtle).

### 11. borders (`config/borders/bordersrc`)

- `active_color` → `0xffc4a7e7` (iris).
- `inactive_color` → `0xff44415a` (hl_med) or `0xff6e6a86` (muted).
- `background_color` → unchanged or `0x00232136`.

### 12. aerospace (`config/aerospace/aerospace.toml`)

- Only update if it currently contains Catppuccin hexes; otherwise leave alone.

## Out-of-Scope Tools

`fastfetch`, `neofetch`, `dircolors`, `git`, `karabiner`, `hammerspoon`, `raycast`, `zsh`, `brew` — only touched if they currently reference Catppuccin hexes that visibly clash. Revisit only on demand.

## Testing / Verification

For each tool, manual verification only (these are personal dotfiles; no automated tests apply):

- sketchybar: `sketchybar --reload` and visually confirm bar, popup, workspaces.
- tmux: `tmux source-file ~/.config/tmux/tmux.conf` after TPM install; check status bar.
- nvim: open any file; verify colorscheme + lualine.
- ghostty / kitty: relaunch, eyeball ANSI 16 with `for i in {0..15}; do printf "\e[48;5;${i}m %3d \e[0m" $i; done`.
- starship: open new shell, confirm prompt segments.
- btop / yazi / bat / lazygit: launch each, confirm no fallback theme is showing.
- borders: relaunch `borders` service; confirm focus color.

## Rollback

Each per-tool change is a single commit on a feature branch. Reverting any individual tool is `git revert <sha>`. Full rollback is `git revert` of the merge.

## Open Questions

None — proceed to implementation plan.
