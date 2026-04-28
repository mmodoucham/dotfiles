-- Quake-style app toggles: one hotkey to launch / focus / hide an app.
--
-- Modifier: Meh + Shift (cmd+ctrl+alt+shift). Caps Lock = Meh in your setup,
-- so these are CapsLock+Shift+<key>.
--
-- If the app isn't running -> launch.
-- If running but not focused -> focus.
-- If focused -> hide (ESC-the-toggle).

local log = hs.logger.new("toggle", "info")

local MEH_SHIFT = { "cmd", "ctrl", "alt", "shift" }

-- key -> app name (must match macOS app name as launched by `open -a`)
local bindings = {
  ["return"] = "Ghostty",       -- Meh+Shift+Enter -> terminal
  ["\\"]     = "Arc",           -- Meh+Shift+\     -> browser
  o          = "Obsidian",      -- Meh+Shift+O     -> notes
  s          = "Slack",         -- Meh+Shift+S     -> Slack
  z          = "Zed",           -- Meh+Shift+Z     -> editor
}

local function toggleApp(name)
  local app = hs.application.get(name)
  if not app then
    hs.application.launchOrFocus(name)
    log.i("launch " .. name)
    return
  end

  if app:isFrontmost() then
    app:hide()
    log.i("hide " .. name)
  else
    -- Bring to front; if no visible windows, launch a new one
    if #app:visibleWindows() == 0 then
      hs.application.launchOrFocus(name)
    else
      app:activate(true)
    end
    log.i("focus " .. name)
  end
end

for key, name in pairs(bindings) do
  hs.hotkey.bind(MEH_SHIFT, key, function() toggleApp(name) end)
end

log.i("App toggles bound (Meh+Shift+<key>)")
return { bindings = bindings }
