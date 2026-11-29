-- Detect calls and delegate Focus ownership to the shared controller.
-- Reconcile every poll, including after a Hammerspoon reload. Failures retry.
local log = hs.logger.new("dnd", "info")
local controller = os.getenv("HOME") .. "/.local/bin/dotfiles-focus"
local currentTask = nil

local CALL_WINDOW_PATTERNS = {
	-- Zoom: window title is "Zoom Meeting" during a call
	{ app = "zoom%.us", title = "Zoom Meeting" },
	{ app = "us%.zoom%.xos", title = "Zoom Meeting" },
	-- Teams: title contains "Meeting" during a call
	{ app = "Microsoft Teams", title = "Meeting" },
	{ app = "Microsoft Teams %(work", title = "Meeting" },
	-- Google Meet in Arc / Chrome / Safari: tab title contains "Meet -"
	{ app = "Arc", title = "Meet %-" },
	{ app = "Google Chrome", title = "Meet %-" },
	{ app = "Safari", title = "Meet %-" },
}

local function detectCall()
	for _, window in ipairs(hs.window.allWindows()) do
		local app = window:application()
		local appName = app and app:name() or ""
		local title = window:title() or ""
		for _, pattern in ipairs(CALL_WINDOW_PATTERNS) do
			if appName:match(pattern.app) and title:match(pattern.title) then
				return true
			end
		end
	end
	return false
end

local function tick()
	if currentTask then
		return
	end
	if not hs.fs.attributes(controller) then
		log.w("Missing dotfiles-focus; run make link in your dotfiles repository")
		return
	end
	local detected, inCall = pcall(detectCall)
	if not detected then
		log.w("Could not inspect call windows: " .. tostring(inCall))
		return
	end
	local action = inCall and "call-start" or "call-end"
	currentTask = hs.task.new(controller, function(code, stdout, stderr)
		currentTask = nil
		if code == 0 then
			if stdout and stdout:match("%S") then
				log.i(stdout)
			end
		else
			log.w("Focus controller failed (" .. tostring(code) .. "): " .. (stderr or ""))
		end
	end, { action })
	if not currentTask or not currentTask:start() then
		currentTask = nil
		log.w("Could not start Focus controller; retrying on next poll")
	end
end

local timer = hs.timer.doEvery(10, tick)
log.i("Auto-DND watcher started")
return { _timer = timer }
