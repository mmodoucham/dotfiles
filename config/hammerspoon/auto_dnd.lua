-- Auto Do-Not-Disturb when on a video call.
--
-- Detects Zoom / Microsoft Teams / Google Meet (in browser) call state by
-- watching for their telltale "meeting" windows. When a call is active,
-- enables macOS Focus (Do Not Disturb). Restores on call end.
--
-- Implementation note: macOS Focus has no public CLI. We use the `shortcuts`
-- CLI to run two user-created Shortcuts named:
--   - "DND On"
--   - "DND Off"
-- If the Shortcuts don't exist, this module logs a warning and no-ops so it
-- doesn't break the rest of the config. See SETUP.md for how to create them.

local log = hs.logger.new("dnd", "info")

local CALL_WINDOW_PATTERNS = {
  -- Zoom: window title is "Zoom Meeting" during a call
  { app = "zoom%.us",                    title = "Zoom Meeting" },
  { app = "us%.zoom%.xos",               title = "Zoom Meeting" },
  -- Teams: title contains "Meeting" during a call
  { app = "Microsoft Teams",             title = "Meeting" },
  { app = "Microsoft Teams %(work",      title = "Meeting" },
  -- Google Meet in Arc / Chrome / Safari: tab title contains "Meet -"
  { app = "Arc",                         title = "Meet %-" },
  { app = "Google Chrome",               title = "Meet %-" },
  { app = "Safari",                      title = "Meet %-" },
}

local inCall = false

local function shortcutsAvailable()
  return hs.fs.attributes("/usr/bin/shortcuts") ~= nil
end

local function runShortcut(name)
  if not shortcutsAvailable() then
    log.w("/usr/bin/shortcuts not found; skipping " .. name)
    return
  end
  hs.task.new("/usr/bin/shortcuts", nil, { "run", name }):start()
end

local function detectCall()
  for _, w in ipairs(hs.window.allWindows()) do
    local appName = w:application() and w:application():name() or ""
    local title = w:title() or ""
    for _, p in ipairs(CALL_WINDOW_PATTERNS) do
      if appName:match(p.app) and title:match(p.title) then
        return true
      end
    end
  end
  return false
end

local function tick()
  local nowInCall = detectCall()
  if nowInCall and not inCall then
    inCall = true
    log.i("Call detected -> DND On")
    runShortcut("DND On")
    hs.alert.show("DND on (call)", 1)
  elseif not nowInCall and inCall then
    inCall = false
    log.i("Call ended -> DND Off")
    runShortcut("DND Off")
    hs.alert.show("DND off", 1)
  end
end

local timer = hs.timer.doEvery(10, tick) -- poll every 10s
timer:start()

log.i("Auto-DND watcher started")
return { _timer = timer }
