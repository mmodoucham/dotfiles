-- Monitor connect/disconnect automation.
--
-- Watches for screen layout changes and:
--   - Reloads AeroSpace so its workspace-to-monitor pinning re-applies
--   - Posts a sketchybar refresh trigger
--   - Shows an on-screen notification

local log = hs.logger.new("monitors", "info")

local function snapshot()
  local names = {}
  for _, s in ipairs(hs.screen.allScreens()) do
    table.insert(names, s:name())
  end
  table.sort(names)
  return table.concat(names, " | ")
end

local lastLayout = snapshot()

local function onScreenChange()
  local current = snapshot()
  if current == lastLayout then return end

  log.i(string.format("Display layout changed: %q -> %q", lastLayout, current))
  lastLayout = current

  -- Reload AeroSpace so [workspace-to-monitor-force-assignment] re-applies
  hs.task.new("/bin/sh", nil, {
    "-c",
    "/opt/homebrew/bin/aerospace reload-config 2>/dev/null || true",
  }):start()

  -- Refresh sketchybar
  hs.task.new("/bin/sh", nil, {
    "-c",
    "/opt/homebrew/bin/sketchybar --update 2>/dev/null || true",
  }):start()

  hs.alert.show("Display layout changed", 1.5)
end

local watcher = hs.screen.watcher.new(onScreenChange)
watcher:start()

return { _watcher = watcher }
