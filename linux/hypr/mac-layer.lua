-- Mac layer: the AeroSpace + Hammerspoon workflow from config/aerospace and
-- config/hammerspoon, on Hyprland.
--
-- Caps Lock is Meh. keyd (linux/keyd/default.conf) makes it Super+Ctrl+Alt the
-- way Karabiner makes it Cmd+Ctrl+Alt on the Mac, so "CapsLock + key" does the
-- same thing on both machines. Omarchy's own Super bindings stay untouched.
--
-- Workspaces follow Omarchy's per-monitor numbering (every monitor has slots
-- 1-10 in the bar), mapped onto the Mac names:
--
--   main monitor  : CapsLock + 1..9 -> slots 1-9
--   side monitor  : CapsLock + A B C D M R -> slots 1-6 (bar shows 1-6)
--
-- With the side monitor unplugged, the letters land on the main monitor in the
-- same slots, like AeroSpace's ['secondary', 'main'] fallback.
--
-- Symlinked to ~/.config/hypr/mac-layer.lua and loaded from hyprland.lua.

local MEH = "SUPER + CTRL + ALT"
local MEH_SHIFT = "SUPER + CTRL + ALT + SHIFT"

local LETTERS = { A = 1, B = 2, C = 3, D = 4, M = 5, R = 6 }

-- Monitor roles ---------------------------------------------------------------

local function by_desc(desc)
  if not desc then
    return nil
  end
  for _, monitor in ipairs(hl.get_monitors()) do
    if (monitor.description or ""):find(desc, 1, true) then
      return monitor
    end
  end
end

local roles = _G.mac_monitors or {}

local function main_monitor()
  return by_desc(roles.main and roles.main.desc) or hl.get_active_monitor()
end

local function side_monitor()
  return by_desc(roles.side and roles.side.desc) or main_monitor()
end

-- Actions -----------------------------------------------------------------------

local function focus(role, slot)
  return function()
    local monitor = role()
    if monitor then
      o.workspaces.focus(slot, monitor.name)()
    end
  end
end

local function move_and_follow(role, slot)
  return function()
    local monitor = role()
    local window = hl.get_active_window()
    if not monitor or not window then
      return
    end
    local id = o.workspaces.workspace_id(monitor, slot)
    hl.dispatch(hl.dsp.window.move({ workspace = tostring(id), window = "address:" .. window.address }))
    o.workspaces.focus(slot, monitor.name)()
  end
end

-- Workspaces (AeroSpace cmd-ctrl-alt-<n> / cmd-ctrl-alt-shift-<n>) -------------

for slot = 1, 9 do
  local key = "code:" .. tostring(slot + 9)
  o.rebind(MEH .. " + " .. key, "Mac: workspace " .. slot, focus(main_monitor, slot))
  o.rebind(MEH_SHIFT .. " + " .. key, "Mac: move window to workspace " .. slot, move_and_follow(main_monitor, slot))
end

for letter, slot in pairs(LETTERS) do
  o.rebind(MEH .. " + " .. letter, "Mac: workspace " .. letter, focus(side_monitor, slot))
  o.rebind(MEH_SHIFT .. " + " .. letter, "Mac: move window to workspace " .. letter, move_and_follow(side_monitor, slot))
end

o.rebind(MEH .. " + TAB", "Mac: previous workspace", hl.dsp.focus({ workspace = "previous_per_monitor" }))
o.rebind(MEH_SHIFT .. " + TAB", "Mac: move workspace to next monitor", o.workspaces.move_to_monitor("r"))
o.rebind(MEH .. " + N", "Mac: focus next monitor", hl.dsp.focus({ monitor = "+1" }))

-- Focus / move (vim keys) -------------------------------------------------------

-- CapsLock + Shift + H/J/K/L: send both swaps. mac-tiles answers the layout
-- message and ignores Hyprland's swap; dwindle/scrolling do the reverse.
local function swap(dir)
  return function()
    hl.dispatch(hl.dsp.layout("swap " .. dir))
    hl.dispatch(hl.dsp.window.swap({ direction = dir }))
  end
end

local dirs = { H = "l", J = "d", K = "u", L = "r" }
for key, dir in pairs(dirs) do
  o.rebind(MEH .. " + " .. key, "Mac: focus " .. dir, hl.dsp.focus({ direction = dir }))
  o.rebind(MEH_SHIFT .. " + " .. key, "Mac: move window " .. dir, swap(dir))
end

-- Layout ------------------------------------------------------------------------
-- AeroSpace "tiles" with default-root-container-orientation = 'auto': every
-- window gets an equal share, side by side on a wide monitor and stacked top to
-- bottom on a tall one. "togglesplit" (CapsLock + / or E) flips the direction
-- on that monitor, like 'layout tiles horizontal vertical'. Super + L still
-- cycles Omarchy's own layouts (dwindle, scrolling, floating) per workspace.

local flipped = {} -- monitor area -> direction flipped by togglesplit
local rank = {} -- window address -> position, so swaps survive recalculation
local next_rank = 0

local function area_key(area)
  return string.format("%d:%d:%d:%d", area.x, area.y, area.w, area.h)
end

local function address_of(target)
  return target.window and target.window.address or nil
end

-- Targets in their kept order: windows already placed keep their position,
-- new ones go to the end (AeroSpace appends new windows to the row/column).
local function ordered(ctx)
  local list = {}
  for _, target in ipairs(ctx.targets) do
    local address = address_of(target)
    if address and not rank[address] then
      next_rank = next_rank + 1
      rank[address] = next_rank
    end
    list[#list + 1] = target
  end
  table.sort(list, function(a, b)
    return (rank[address_of(a)] or math.huge) < (rank[address_of(b)] or math.huge)
  end)
  return list
end

local function is_rows(ctx)
  local rows = ctx.area.w < ctx.area.h
  if flipped[area_key(ctx.area)] then
    rows = not rows
  end
  return rows
end

hl.layout.register("mac-tiles", {
  recalculate = function(ctx)
    local list = ordered(ctx)
    local n = #list
    local rows = is_rows(ctx)
    for i, target in ipairs(list) do
      target:place(rows and ctx:row(i, n) or ctx:column(i, n))
    end
  end,
  layout_msg = function(ctx, msg)
    if msg == "togglesplit" then
      local key = area_key(ctx.area)
      flipped[key] = not flipped[key]
      return true
    end

    -- "swap l|r|u|d": move the focused window one place along the row/column.
    local dir = msg:match("^swap (%a)$")
    if dir then
      local active = hl.get_active_window()
      local list = ordered(ctx)
      local rows = is_rows(ctx)
      local step = nil
      if rows then
        step = (dir == "u" and -1) or (dir == "d" and 1) or nil
      else
        step = (dir == "l" and -1) or (dir == "r" and 1) or nil
      end
      if not active or not step then
        return true
      end
      for i, target in ipairs(list) do
        if address_of(target) == active.address then
          local other = list[i + step]
          local a, b = address_of(target), other and address_of(other)
          if a and b then
            rank[a], rank[b] = rank[b], rank[a]
          end
          break
        end
      end
      return true
    end
    return false
  end,
})


hl.config({
  general = {
    layout = "lua:mac-tiles",
    -- Tighter than Omarchy's 5/10: 4px between windows, 4px at screen edges.
    -- Borders stay at Omarchy's 2px.
    gaps_in = 2,
    gaps_out = 4,
  },
})


o.rebind(MEH .. " + F", "Mac: fullscreen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
o.rebind(MEH .. " + SLASH", "Mac: toggle split", hl.dsp.layout("togglesplit"))
o.rebind(MEH .. " + E", "Mac: toggle split", hl.dsp.layout("togglesplit"))
o.rebind(MEH .. " + COMMA", "Mac: stack windows (group)", hl.dsp.group.toggle())
o.rebind(MEH .. " + S", "Mac: stack windows (group)", hl.dsp.group.toggle())
o.rebind(MEH .. " + W", "Mac: stack windows (group)", hl.dsp.group.toggle())
o.rebind(MEH_SHIFT .. " + SPACE", "Mac: toggle floating", hl.dsp.window.float({ action = "toggle" }))
o.rebind(MEH_SHIFT .. " + MINUS", "Mac: shrink window", hl.dsp.window.resize({ x = -50, y = -50, relative = true }))
o.rebind(MEH_SHIFT .. " + EQUAL", "Mac: grow window", hl.dsp.window.resize({ x = 50, y = 50, relative = true }))

-- Service mode (AeroSpace CapsLock+Shift+; then a key) ---------------------------

hl.define_submap("mac-service", function()
  local function done(dispatcher)
    return function()
      if type(dispatcher) == "function" then
        dispatcher()
      else
        hl.dispatch(dispatcher)
      end
      hl.dispatch(hl.dsp.submap("reset"))
    end
  end

  local function launch_all(apps)
    return done(function()
      for _, app in ipairs(apps) do
        hl.exec_cmd(o.launch(app))
      end
    end)
  end

  hl.bind("escape", done(function()
    hl.exec_cmd("hyprctl reload")
  end))
  hl.bind("F", done(hl.dsp.window.float({ action = "toggle" })))
  hl.bind("V", done(hl.dsp.layout("togglesplit")))
  hl.bind("H", done(hl.dsp.layout("togglesplit")))
  hl.bind("BACKSPACE", done(function()
    hl.exec_cmd("omarchy-hyprland-window-close-all")
  end))
  -- App combos. Edit to match what's installed on this machine.
  hl.bind("C", launch_all({ "zed", "xdg-terminal-exec", "omarchy-launch-browser" }))
  hl.bind("D", launch_all({ "obsidian" }))
  hl.bind("M", launch_all({ "discord", "slack" }))
  hl.bind("E", launch_all({ "gimp", "obs" }))
  hl.bind("T", launch_all({ "postman" }))
  -- AirPods: connect (taking them from the Mac) or disconnect. linux/bin/airpods
  hl.bind("A", done(function()
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/airpods")
  end))
  hl.bind("UP", function()
    hl.exec_cmd("omarchy-volume up")
  end, { repeating = true })
  hl.bind("DOWN", function()
    hl.exec_cmd("omarchy-volume down")
  end, { repeating = true })
  hl.bind("catchall", hl.dsp.submap("reset"))
end)

o.rebind(MEH_SHIFT .. " + SEMICOLON", "Mac: service mode", hl.dsp.submap("mac-service"))

-- Quake-style app toggles (Hammerspoon toggle_apps.lua: CapsLock+Shift+key) ------
-- Launch if not running, focus if running.

local toggles = {
  { key = "RETURN", match = "com.mitchellh.ghostty", cmd = "ghostty" },
  { key = "BACKSLASH", match = "chromium|google-chrome|firefox|zen|brave", cmd = "omarchy-launch-browser" },
  { key = "O", match = "obsidian", cmd = "obsidian" },
  { key = "S", match = "slack", cmd = "slack" },
  { key = "Z", match = "zed", cmd = "zeditor" },
}

for _, t in ipairs(toggles) do
  -- Shift+S / Shift+Z replace nothing from AeroSpace; Meh+Shift+S stays the toggle.
  o.rebind(MEH_SHIFT .. " + " .. t.key, "Mac: toggle " .. t.cmd, o.launch_sole(t.match, t.cmd))
end

-- App -> workspace rules (AeroSpace [[on-window-detected]]) ---------------------
-- Matched on window class (case-insensitive Lua patterns tried in order).
-- Find a class with: hyprctl clients | grep class

local placements = {
  { role = main_monitor, slot = 2, classes = { "ghostty" } },
  { role = main_monitor, slot = 1, classes = { "^chromium$", "google%-chrome", "^firefox$", "^zen", "brave%-browser" } },
  { role = main_monitor, slot = 3, classes = { "^code", "cursor", "zed", "jetbrains", "github desktop" } },
  { role = main_monitor, slot = 4, classes = { "obsproject", "^obs$", "gimp", "loom" } },
  { role = main_monitor, slot = 5, classes = { "postman", "mongodb compass", "redisinsight", "docker" } },
  { role = side_monitor, slot = LETTERS.A, classes = { "figma" } },
  {
    role = side_monitor,
    slot = LETTERS.C,
    classes = { "discord", "whatsapp", "telegram", "zoom", "teams", "^slack$", "outlook", "monday%.com" },
  },
  { role = side_monitor, slot = LETTERS.D, classes = { "obsidian", "notion", "excel", "word", "powerpoint", "marktext" } },
  { role = side_monitor, slot = LETTERS.M, classes = { "spotify", "vlc" } },
  { role = side_monitor, slot = LETTERS.R, classes = { "roam" } },
}

local function placement_for(class)
  class = (class or ""):lower()
  if class == "" then
    return nil
  end
  for _, p in ipairs(placements) do
    for _, pattern in ipairs(p.classes) do
      if class:find(pattern) then
        return p
      end
    end
  end
end

hl.on("window.open", function(window)
  if not window or window.floating then
    return
  end
  local p = placement_for(window.class or window.initial_class)
  if not p then
    return
  end
  local monitor = p.role()
  if not monitor then
    return
  end
  local id = o.workspaces.workspace_id(monitor, p.slot)
  if window.workspace and window.workspace.id == id then
    return
  end
  hl.dispatch(hl.dsp.window.move({ workspace = tostring(id), follow = false, window = "address:" .. window.address }))
end)

-- Cmd-style app shortcuts --------------------------------------------------------
-- Super stands in for Cmd, but Hyprland takes Super+key before apps see it.
-- Like Omarchy's universal copy/paste (default/hypr/bindings/clipboard.lua),
-- these send the app's own shortcut, terminal or not, and keep Omarchy's
-- action for every other window.

local function send_once(mods, key)
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end

local function window_kind()
  local window = hl.get_active_window()
  if not window then
    return nil
  end
  for _, tag in ipairs(window.tags or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      return "terminal"
    end
  end
  local class = (window.class or ""):lower()
  -- Full browsers only: Omarchy web apps (class "chrome-<site>__...") have no tabs.
  for _, pattern in ipairs({ "^chromium$", "^google%-chrome", "^zen", "^firefox$", "^brave%-browser$" }) do
    if class:find(pattern) then
      return "browser"
    end
  end
  return "other"
end

-- Super+T: in a terminal, a new terminal window in the same folder (it tiles
-- side by side); in a browser, a new tab (Cmd+T). Other windows keep
-- "toggle floating"; CapsLock+Shift+Space does that too.
local new_terminal_here = o.launch_terminal()

o.rebind("SUPER + T", "New terminal window / browser tab / toggle floating", function()
  local kind = window_kind()
  if kind == "terminal" then
    new_terminal_here()
  elseif kind == "browser" then
    send_once("CTRL", "T")
  else
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
  end
end)

-- Super+W (Cmd+W): in a browser, close the tab; anywhere else, close the
-- window (terminals here open new windows rather than tabs).
o.rebind("SUPER + W", "Close tab / window", function()
  if window_kind() == "browser" then
    send_once("CTRL", "W")
  else
    hl.dispatch(hl.dsp.window.close())
  end
end)

-- Super+N (Cmd+N): a new window of the same app. Terminals open one in the
-- same folder; everything else gets its own Ctrl+N.
o.rebind("SUPER + N", "New window", function()
  if window_kind() == "terminal" then
    new_terminal_here()
  elseif hl.get_active_window() then
    send_once("CTRL", "N")
  end
end)

-- Always-float apps (AeroSpace floating list) -----------------------------------

o.window("(org.gnome.Calculator|gnome-calculator|org.gnome.SystemMonitor|nm-connection-editor|pavucontrol)", {
  float = true,
})

-- Trackpad: three-finger swipe between workspaces (Hammerspoon swipe.lua) -------

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Clipboard history (Raycast) ------------------------------------------------------
-- Omarchy's clipboard manager, also on its own Super+Ctrl+V.

o.bind("SUPER + SHIFT + V", "Clipboard history", { panel = "omarchy.clipboard" })

-- Desk audio ---------------------------------------------------------------------
-- Main monitor speakers when docked, laptop speakers otherwise, Brio mic when
-- plugged in. See linux/bin/desk-audio.

local DESK_AUDIO = os.getenv("HOME") .. "/.local/bin/desk-audio"
o.exec_on_start(DESK_AUDIO)
hl.on("monitor.added", function()
  hl.exec_cmd(DESK_AUDIO)
end)
hl.on("monitor.removed", function()
  hl.exec_cmd(DESK_AUDIO)
end)

-- Night light (Night Shift) ------------------------------------------------------
-- hyprsunset follows the schedule in hypr/hyprsunset.conf (linux/hypr).
-- `omarchy toggle nightlight` still flips it by hand.

o.launch_on_start("hyprsunset")
