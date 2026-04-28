-- Auto-reload Hammerspoon config when any .lua file changes.
-- Watches the config directory and triggers reloadConfig().

local configDir = hs.configdir
local watcher = hs.pathwatcher.new(configDir, function(files)
  for _, f in ipairs(files) do
    if f:sub(-4) == ".lua" then
      hs.reload()
      return
    end
  end
end)
watcher:start()

return {}
