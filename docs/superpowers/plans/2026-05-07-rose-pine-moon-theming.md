# Rosé Pine Moon Theming Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace Catppuccin Macchiato across all dotfile-managed tools with Rosé Pine Moon for a clean, warm, minimal aesthetic.

**Architecture:** Reuse the existing palette abstraction in `config/sketchybar/appearance.lua`. For other tools, prefer first-party Rosé Pine themes shipped by each tool over hand-written palettes. Each tool gets its own commit so anything can be reverted independently.

**Tech Stack:** Lua (sketchybar/nvim/hammerspoon), TOML/YAML/conf (everything else). No test framework — verification is visual ("relaunch and look").

**Spec:** `docs/superpowers/specs/2026-05-07-rose-pine-moon-theming-design.md`

**Reference palette (Rosé Pine Moon):**

```
base    #232136   surface #2a273f   overlay #393552
muted   #6e6a86   subtle  #908caa   text    #e0def4
love    #eb6f92   gold    #f6c177   rose    #ea9a97
pine    #3e8fb0   foam    #9ccfd8   iris    #c4a7e7
hl_low  #2a283e   hl_med  #44415a   hl_high #56526e
```

---

## Task 1: sketchybar — add Rosé Pine Moon palette and switch active theme

**Files:**
- Modify: `config/sketchybar/appearance.lua`

- [ ] **Step 1: Add `rose_pine_moon` entry to the `catppuccin` table**

In `config/sketchybar/appearance.lua`, after the `latte = { ... }` block (line 100, before the closing `}` of the `catppuccin` table at line 101) add a comma after the closing brace of `latte` (it likely already has one) and add:

```lua
	rose_pine_moon = {
		-- Rosé Pine Moon mapped onto Catppuccin slot names so build_active works unchanged.
		rosewater = 0xffea9a97, -- rose
		flamingo  = 0xffea9a97, -- rose
		pink      = 0xffea9a97, -- rose
		mauve     = 0xffc4a7e7, -- iris
		red       = 0xffeb6f92, -- love
		maroon    = 0xffeb6f92, -- love
		peach     = 0xfff6c177, -- gold
		yellow    = 0xfff6c177, -- gold
		green     = 0xff3e8fb0, -- pine (no green in Rosé Pine; use pine)
		teal      = 0xff9ccfd8, -- foam
		sky       = 0xff9ccfd8, -- foam
		sapphire  = 0xff3e8fb0, -- pine
		blue      = 0xff3e8fb0, -- pine
		lavender  = 0xffc4a7e7, -- iris
		text      = 0xffe0def4,
		subtext1  = 0xff908caa, -- subtle
		subtext0  = 0xff908caa,
		overlay2  = 0xff6e6a86, -- muted
		overlay1  = 0xff6e6a86,
		overlay0  = 0xff56526e, -- hl_high
		surface2  = 0xff44415a, -- hl_med
		surface1  = 0xff393552, -- overlay
		surface0  = 0xff2a273f, -- surface
		base      = 0xff232136,
		mantle    = 0xff2a283e, -- hl_low
		crust     = 0xff1f1d2e, -- darker than base
	},
```

- [ ] **Step 2: Change the active theme**

Replace line 158 in `config/sketchybar/appearance.lua`:

```lua
M.set_theme("macchiato")
```

with:

```lua
M.set_theme("rose_pine_moon")
```

- [ ] **Step 3: Reload sketchybar and verify visually**

```bash
sketchybar --reload
```

Confirm: bar background dusky purple-gray, workspace pills iris-tinted, no garish reds/greens. Click into a popup (battery, wifi) — popup background should be slightly lighter than the bar.

- [ ] **Step 4: Commit**

```bash
git add config/sketchybar/appearance.lua
git commit -m "feat(sketchybar): switch theme to rose-pine-moon"
```

---

## Task 2: tmux — switch from Catppuccin plugin to Rosé Pine plugin

**Files:**
- Modify: `config/tmux/tmux.conf`

- [ ] **Step 1: Replace the catppuccin status options block with rose-pine equivalents**

In `config/tmux/tmux.conf`, find the block starting with `### https://github.com/catppuccin/tmux` and ending before `# Pane borders`. Replace the entire block (the `set -g @catppuccin_*` lines including the `### https://...` comment) with:

```conf
### https://github.com/rose-pine/tmux
set -g @rose_pine_variant 'moon'
set -g @rose_pine_host 'on'
set -g @rose_pine_date_time '%d/%m %H:%M'
set -g @rose_pine_user 'on'
set -g @rose_pine_directory 'on'
set -g @rose_pine_bar_bg_disable 'on'
set -g @rose_pine_bar_bg_disabled_color_option 'default'
set -g @rose_pine_only_windows 'off'
set -g @rose_pine_disable_active_window_menu 'on'
set -g @rose_pine_default_window_behavior 'on'
set -g @rose_pine_show_current_program 'on'
set -g @rose_pine_show_pane_directory 'on'
```

- [ ] **Step 2: Replace status-left/status-right format strings**

Replace these two lines:

```conf
set -g status-left "#{E:@catppuccin_status_session}"
set -g status-right "#{E:@catppuccin_status_directory}#{E:@catppuccin_status_date_time}"
```

with:

```conf
set -g status-left ""
set -g status-right "#{E:@rose_pine_directory}#{E:@rose_pine_date_time}"
```

- [ ] **Step 3: Update pane border colors**

Replace:

```conf
set -g pane-border-style 'fg=#363a4f'
set -g pane-active-border-style 'fg=#c6a0f6'
```

with:

```conf
set -g pane-border-style 'fg=#393552'
set -g pane-active-border-style 'fg=#c4a7e7'
```

- [ ] **Step 4: Replace the plugin declaration**

Replace:

```conf
set -g @plugin 'catppuccin/tmux'
```

with:

```conf
set -g @plugin 'rose-pine/tmux'
```

- [ ] **Step 5: Install the new plugin and reload tmux**

Inside a tmux session, hit prefix + `I` (capital i) to fetch new plugins, then:

```bash
tmux source-file ~/.config/tmux/tmux.conf
```

Verify: status bar shows directory + date/time in Rosé Pine colors; pane border iris when active.

- [ ] **Step 6: Commit**

```bash
git add config/tmux/tmux.conf
git commit -m "feat(tmux): switch theme to rose-pine-moon"
```

---

## Task 3: neovim — swap colorscheme plugin and lualine theme

**Files:**
- Modify: `config/nvim/lua/plugins/colorscheme.lua`
- Modify: `config/nvim/lua/plugins/lualine.lua`

- [ ] **Step 1: Read the current colorscheme.lua to see structure**

```bash
cat config/nvim/lua/plugins/colorscheme.lua
```

- [ ] **Step 2: Replace catppuccin with rose-pine in colorscheme.lua**

Rewrite `config/nvim/lua/plugins/colorscheme.lua` to:

```lua
return {
	{
		"rose-pine/neovim",
		name = "rose-pine",
		lazy = false,
		priority = 1000,
		opts = {
			variant = "moon",
			dark_variant = "moon",
			styles = {
				bold = true,
				italic = false,
				transparency = false,
			},
		},
		config = function(_, opts)
			require("rose-pine").setup(opts)
			vim.cmd.colorscheme("rose-pine-moon")
		end,
	},
}
```

- [ ] **Step 3: Update lualine theme**

In `config/nvim/lua/plugins/lualine.lua`, locate the `theme = "catppuccin"` (or similar `catppuccin-*`) line inside the lualine `opts.options` table and change it to:

```lua
theme = "rose-pine",
```

If the file references `catppuccin` anywhere else (e.g., `require("catppuccin")`), remove those references.

- [ ] **Step 4: Sync plugins**

Open nvim and run `:Lazy sync`. Quit and relaunch nvim. Verify colorscheme is rose-pine-moon and statusline picks up matching colors.

- [ ] **Step 5: Commit**

```bash
git add config/nvim/lua/plugins/colorscheme.lua config/nvim/lua/plugins/lualine.lua config/nvim/lazy-lock.json
git commit -m "feat(nvim): switch theme to rose-pine-moon"
```

---

## Task 4: ghostty — switch built-in theme

**Files:**
- Modify: `config/ghostty/config`

- [ ] **Step 1: Replace the theme line**

In `config/ghostty/config`, replace:

```
theme = Catppuccin Macchiato
```

with:

```
theme = rose-pine-moon
```

- [ ] **Step 2: Reload ghostty**

Quit and relaunch Ghostty (`Cmd+Q`). Open a new window. Run:

```bash
for i in {0..15}; do printf "\e[48;5;${i}m %3d \e[0m" $i; done; echo
```

Confirm ANSI swatches are Rosé Pine Moon (no bright catppuccin lavender).

- [ ] **Step 3: Commit**

```bash
git add config/ghostty/config
git commit -m "feat(ghostty): switch theme to rose-pine-moon"
```

---

## Task 5: kitty — write Rosé Pine Moon theme file and switch include

**Files:**
- Create: `config/kitty/themes/rose-pine-moon.conf`
- Modify: `config/kitty/kitty.conf`

- [ ] **Step 1: Create the kitty theme file**

Create `config/kitty/themes/rose-pine-moon.conf` with:

```conf
# Rosé Pine Moon for kitty
background            #232136
foreground            #e0def4
selection_background  #44415a
selection_foreground  #e0def4
url_color             #c4a7e7
cursor                #e0def4
cursor_text_color     #232136

# black
color0  #393552
color8  #6e6a86
# red
color1  #eb6f92
color9  #eb6f92
# green (no green in Rosé Pine — pine substitutes)
color2  #3e8fb0
color10 #3e8fb0
# yellow
color3  #f6c177
color11 #f6c177
# blue
color4  #9ccfd8
color12 #9ccfd8
# magenta
color5  #c4a7e7
color13 #c4a7e7
# cyan
color6  #ea9a97
color14 #ea9a97
# white
color7  #e0def4
color15 #e0def4

# tab bar
active_tab_background    #c4a7e7
active_tab_foreground    #232136
inactive_tab_background  #2a273f
inactive_tab_foreground  #908caa
tab_bar_background       #232136
```

- [ ] **Step 2: Switch the include directives in kitty.conf**

In `config/kitty/kitty.conf`:

Replace `include themes/macchiato.conf` (line 27) with:

```conf
include themes/rose-pine-moon.conf
```

Replace the kitty-managed block:

```conf
# BEGIN_KITTY_THEME
include themes/Catppuccin-Frappe.conf
# END_KITTY_THEME
```

with:

```conf
# BEGIN_KITTY_THEME
include themes/rose-pine-moon.conf
# END_KITTY_THEME
```

Update the visible-only border colors (lines 38-39):

```conf
active_border_color #c4a7e7
inactive_border_color #44415a
```

- [ ] **Step 3: Reload kitty**

Quit kitty, relaunch. Run the ANSI swatch test from Task 4 Step 2.

- [ ] **Step 4: Commit**

```bash
git add config/kitty/themes/rose-pine-moon.conf config/kitty/kitty.conf
git commit -m "feat(kitty): switch theme to rose-pine-moon"
```

---

## Task 6: starship — add palette and switch

**Files:**
- Modify: `config/starship/starship.toml`

- [ ] **Step 1: Add the rose_pine_moon palette**

In `config/starship/starship.toml`, after the existing `[palettes.catppuccin_mocha]` block (the last palette block before `[aws]`), append:

```toml
[palettes.rose_pine_moon]
# Rosé Pine names mapped to Catppuccin slot names so existing module styles work unchanged.
rosewater = "#ea9a97"
flamingo  = "#ea9a97"
pink      = "#ea9a97"
mauve     = "#c4a7e7"
red       = "#eb6f92"
maroon    = "#eb6f92"
peach     = "#f6c177"
yellow    = "#f6c177"
green     = "#3e8fb0"
teal      = "#9ccfd8"
sky       = "#9ccfd8"
sapphire  = "#3e8fb0"
blue      = "#3e8fb0"
lavender  = "#c4a7e7"
text      = "#e0def4"
subtext1  = "#908caa"
subtext0  = "#908caa"
overlay2  = "#6e6a86"
overlay1  = "#6e6a86"
overlay0  = "#56526e"
surface2  = "#44415a"
surface1  = "#393552"
surface0  = "#2a273f"
base      = "#232136"
mantle    = "#2a283e"
crust     = "#1f1d2e"
```

- [ ] **Step 2: Switch the active palette**

Replace:

```toml
palette = "catppuccin_macchiato"
```

with:

```toml
palette = "rose_pine_moon"
```

- [ ] **Step 3: Verify in a new shell**

Open a new terminal window. Confirm the prompt symbol, git branch, and directory all use Rosé Pine colors.

- [ ] **Step 4: Commit**

```bash
git add config/starship/starship.toml
git commit -m "feat(starship): switch palette to rose-pine-moon"
```

---

## Task 7: btop — install Rosé Pine theme and switch

**Files:**
- Create: `config/btop/themes/rose-pine.theme`
- Modify: `config/btop/btop.conf`

- [ ] **Step 1: Download the official Rosé Pine btop theme**

```bash
mkdir -p config/btop/themes
curl -fsSL https://raw.githubusercontent.com/rose-pine/btop/main/themes/rose-pine-moon.theme \
  -o config/btop/themes/rose-pine-moon.theme
```

Verify file is non-empty:

```bash
test -s config/btop/themes/rose-pine-moon.theme && echo OK
```

- [ ] **Step 2: Switch the active theme**

In `config/btop/btop.conf`, replace:

```
color_theme = "catppuccin_macchiato"
```

with:

```
color_theme = "rose-pine-moon"
```

- [ ] **Step 3: Verify**

```bash
btop
```

Confirm dusky purple background, iris/foam graph lines. Press `q` to quit.

- [ ] **Step 4: Commit**

```bash
git add config/btop/themes/rose-pine-moon.theme config/btop/btop.conf
git commit -m "feat(btop): switch theme to rose-pine-moon"
```

---

## Task 8: yazi — replace theme.toml with Rosé Pine Moon flavor

**Files:**
- Modify: `config/yazi/theme.toml`

- [ ] **Step 1: Install the Rosé Pine Moon flavor**

```bash
ya pack -a yazi-rs/flavors:rose-pine-moon
```

This installs to `~/.config/yazi/flavors/rose-pine-moon.yazi/`.

- [ ] **Step 2: Replace theme.toml content**

Overwrite `config/yazi/theme.toml` with:

```toml
# Rosé Pine Moon flavor for yazi
# Installed via: ya pack -a yazi-rs/flavors:rose-pine-moon

[flavor]
dark = "rose-pine-moon"
light = "rose-pine-moon"
```

- [ ] **Step 3: Verify**

```bash
yazi
```

Confirm file list uses Rosé Pine colors; status bar muted; selection iris-highlighted. Press `q` to quit.

- [ ] **Step 4: Commit**

```bash
git add config/yazi/theme.toml
git commit -m "feat(yazi): switch flavor to rose-pine-moon"
```

---

## Task 9: bat — install Rosé Pine syntax theme and switch

**Files:**
- Create: `~/.config/bat/themes/rose-pine-moon.tmTheme` (outside dotfiles repo — bat reads from ~/.config/bat/themes/)
- Modify: `config/bat/config`

- [ ] **Step 1: Download the Rosé Pine Moon tmTheme**

```bash
mkdir -p ~/.config/bat/themes
curl -fsSL https://raw.githubusercontent.com/rose-pine/tm-theme/main/dist/themes/rose-pine-moon.tmTheme \
  -o ~/.config/bat/themes/rose-pine-moon.tmTheme
test -s ~/.config/bat/themes/rose-pine-moon.tmTheme && echo OK
```

- [ ] **Step 2: Rebuild bat's theme cache**

```bash
bat cache --build
```

Confirm output mentions `rose-pine-moon`.

- [ ] **Step 3: Update bat config**

In `config/bat/config`, replace:

```
--theme="Catppuccin Macchiato"
```

with:

```
--theme="rose-pine-moon"
```

- [ ] **Step 4: Verify**

```bash
bat config/bat/config
```

Confirm syntax highlighting uses Rosé Pine Moon colors.

- [ ] **Step 5: Commit**

```bash
git add config/bat/config
git commit -m "feat(bat): switch theme to rose-pine-moon"
```

---

## Task 10: lazygit — replace theme colors

**Files:**
- Modify: `config/lazygit/config.yml`

- [ ] **Step 1: Replace the theme block**

In `config/lazygit/config.yml`, replace the entire `theme:` block (currently lines 7-31, containing `activeBorderColor` through `defaultFgColor`) with:

```yaml
  theme:
    activeBorderColor:
      - "#c4a7e7"
      - bold
    inactiveBorderColor:
      - "#6e6a86"
    searchingActiveBorderColor:
      - "#f6c177"
      - bold
    optionsTextColor:
      - "#3e8fb0"
    selectedLineBgColor:
      - "#393552"
    cherryPickedCommitFgColor:
      - "#3e8fb0"
    cherryPickedCommitBgColor:
      - "#44415a"
    markedBaseCommitFgColor:
      - "#3e8fb0"
    markedBaseCommitBgColor:
      - "#f6c177"
    unstagedChangesColor:
      - "#eb6f92"
    defaultFgColor:
      - "#e0def4"
```

- [ ] **Step 2: Verify**

```bash
lazygit
```

Confirm active panel border iris; inactive border muted; selected line uses overlay background. Press `q` to quit.

- [ ] **Step 3: Commit**

```bash
git add config/lazygit/config.yml
git commit -m "feat(lazygit): switch theme to rose-pine-moon"
```

---

## Task 11: borders (JankyBorders) — update colors

**Files:**
- Modify: `config/borders/bordersrc`

- [ ] **Step 1: Replace the color hex values**

In `config/borders/bordersrc`, replace lines 7-9:

```
    active_color=0xFFc6a0f6
    inactive_color=0xFF494d64
    background_color=0x302c2e34
```

with:

```
    active_color=0xFFc4a7e7
    inactive_color=0xFF44415a
    background_color=0x30232136
```

- [ ] **Step 2: Reload borders**

```bash
brew services restart borders
```

(or `borders` directly if not run as a service). Click into different windows; confirm active border is iris.

- [ ] **Step 3: Commit**

```bash
git add config/borders/bordersrc
git commit -m "feat(borders): switch colors to rose-pine-moon"
```

---

## Task 12: aerospace — audit and update color references

**Files:**
- Modify: `config/aerospace/aerospace.toml` (only if it references catppuccin hexes)

- [ ] **Step 1: Inspect the aerospace config**

```bash
grep -n -i "catppuccin\|c6a0f6\|494d64\|24273a\|cad3f5\|color" config/aerospace/aerospace.toml || echo "no color refs"
```

- [ ] **Step 2: Replace any catppuccin hexes found**

If Step 1 returned hex codes from the catppuccin macchiato palette, map them to Rosé Pine Moon equivalents using this lookup:

| Catppuccin hex | Rosé Pine Moon hex | Role |
|---|---|---|
| `#c6a0f6` | `#c4a7e7` | mauve → iris |
| `#8aadf4` | `#3e8fb0` | blue → pine |
| `#a6da95` | `#3e8fb0` | green → pine |
| `#ed8796` | `#eb6f92` | red → love |
| `#eed49f` | `#f6c177` | yellow → gold |
| `#f5a97f` | `#f6c177` | peach → gold |
| `#cad3f5` | `#e0def4` | text → text |
| `#24273a` | `#232136` | base → base |
| `#363a4f` | `#2a273f` | surface0 → surface |
| `#494d64` | `#44415a` | surface1 → hl_med |
| `#6e738d` | `#6e6a86` | overlay0 → muted |

Use Edit tool for each occurrence. If Step 1 returned `no color refs`, skip to Step 4.

- [ ] **Step 3: Reload aerospace**

```bash
aerospace reload-config
```

- [ ] **Step 4: Commit (only if changes were made)**

```bash
git status config/aerospace/aerospace.toml
# If modified:
git add config/aerospace/aerospace.toml
git commit -m "feat(aerospace): switch colors to rose-pine-moon"
```

---

## Task 13: Final sweep — find any leftover Catppuccin references

**Files:**
- Various (only modify if needed)

- [ ] **Step 1: Search for stragglers outside vendored plugins**

```bash
grep -rli "catppuccin\|macchiato\|c6a0f6\|cad3f5\|24273a" config/ \
  --include="*.toml" --include="*.lua" --include="*.conf" --include="*.yml" --include="*.yaml" \
  --include="config" --include="bordersrc" \
  | grep -v "/plugins/tmux/" | grep -v "/themes/Catppuccin" | grep -v "/themes/macchiato" \
  | grep -v "/themes/mocha" | grep -v "/themes/frappy" | grep -v "/themes/latte"
```

- [ ] **Step 2: Triage results**

For each file returned:
- If the reference is a comment/header (e.g., yazi `# Catppuccin Macchiato theme...`), update the comment to reflect Rosé Pine Moon.
- If it's a stale Catppuccin hex used as a hardcoded color, replace using the lookup table from Task 12.
- If it's a kitty `themes/*.conf` file from the vendor list — leave it (these are unused theme files, not active config).

- [ ] **Step 3: Verify sketchybar widgets still render**

```bash
sketchybar --reload
```

Spot-check: battery, wifi, calendar, media widgets. All should be visible and on-theme.

- [ ] **Step 4: Commit any leftover fixes**

```bash
git add -u config/
git commit -m "chore: clean up leftover catppuccin references"
```

If no changes, skip the commit.

---

## Task 14: Update repo README/CLAUDE.md if they mention the theme

**Files:**
- Modify: `README.md` and/or `CLAUDE.md` (only if they reference Catppuccin)

- [ ] **Step 1: Search root docs**

```bash
grep -li "catppuccin\|macchiato" README.md CLAUDE.md 2>/dev/null
```

- [ ] **Step 2: Update references**

For each file returned, replace `Catppuccin Macchiato` with `Rosé Pine Moon` where it describes the active theme.

- [ ] **Step 3: Commit**

```bash
git add README.md CLAUDE.md 2>/dev/null
git commit -m "docs: update theme references to rose-pine-moon"
```

If no changes, skip.

---

## Verification Checklist (run all at the end)

- [ ] `sketchybar --reload`; bar uses Rosé Pine Moon
- [ ] New tmux session; status bar Rosé Pine Moon
- [ ] `nvim`; colorscheme + lualine on-theme
- [ ] Relaunch Ghostty; ANSI swatch shows Rosé Pine Moon
- [ ] Relaunch kitty; ANSI swatch shows Rosé Pine Moon
- [ ] New shell; starship prompt Rosé Pine Moon
- [ ] `btop`; theme correct
- [ ] `yazi`; theme correct
- [ ] `bat config/bat/config`; theme correct
- [ ] `lazygit`; theme correct
- [ ] Borders show iris on active window
- [ ] `git log --oneline -20`; one commit per tool, easy to revert any individually
