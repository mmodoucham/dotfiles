-- Hammerspoon entry point
-- Loads modular automations. Each module is self-contained and can be
-- toggled by commenting out its require line.

-- Reduce visual noise on reload
hs.window.animationDuration = 0
hs.console.clearConsole()

-- Logger for the whole config
local log = hs.logger.new("init", "info")
log.i("Hammerspoon config loading...")

-- Enable `hs` CLI bridge (so we can run `hs -c "..."` from a terminal to debug)
require("hs.ipc")
if hs.ipc.cliStatus() ~= true then
  pcall(function() hs.ipc.cliInstall() end)
end

-- Hard fail-fast warning if Accessibility isn't granted (most common cause of
-- "nothing works"). Eventtaps and hotkeys silently no-op without it.
if not hs.accessibilityState(true) then
  hs.alert.show(
    "Hammerspoon needs Accessibility permission",
    { textSize = 16, fillColor = { red = 0.6, alpha = 0.85 } },
    5
  )
  log.e("Accessibility NOT granted - swipe and hotkeys will not work.")
end

-- Auto-reload config when any .lua file in this dir changes
require("reload")

-- Trackpad swipe -> Aerospace workspace switching
require("swipe")

-- Monitor connect/disconnect automation
require("monitors")

-- Quake-style app toggles (show/hide Ghostty, Slack, etc.)
require("toggle_apps")

-- Auto Do-Not-Disturb when on Zoom/Teams/Meet calls
require("auto_dnd")

-- Subtle confirmation that config loaded
hs.alert.show("Hammerspoon ready", {
  textSize = 14,
  radius = 8,
  fillColor = { white = 0, alpha = 0.7 },
}, 1)

log.i("Hammerspoon config loaded.")
