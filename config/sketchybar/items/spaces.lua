local appearance = require("appearance")
local app_icons = require("helpers.app_icons")
local settings = require("settings")
local sbar = require("sketchybar")

local workspace_names = settings.workspace_names

local query_workspaces =
	"aerospace list-workspaces --all --format '%{workspace}%{monitor-appkit-nsscreen-screens-id}' --json"
local query_visible_workspaces =
	"aerospace list-workspaces --visible --monitor all --format '%{workspace}%{monitor-appkit-nsscreen-screens-id}' --json"
local query_windows =
	"aerospace list-windows --monitor all --format '%{workspace}%{app-name}%{window-id}' --json"

local root = sbar.add("item", { drawing = false })
local workspaces = {}

-- Tracks the focused workspace; updated from aerospace_workspace_change events
-- so we don't have to shell out to aerospace every refresh.
local focused_workspace = nil

local function withWindows(f)
	sbar.exec(query_windows, function(workspace_and_windows)
		if not workspace_and_windows then
			return
		end

		local open_windows = {}
		local seen_apps = {}
		local seen_windows = {}

		for _, entry in ipairs(workspace_and_windows) do
			local ws = entry.workspace
			local app = entry["app-name"]
			local window_id = entry["window-id"]

			if not seen_windows[window_id] then
				seen_windows[window_id] = true

				if open_windows[ws] == nil then
					open_windows[ws] = {}
					seen_apps[ws] = {}
				end
				if not seen_apps[ws][app] then
					seen_apps[ws][app] = true
					table.insert(open_windows[ws], app)
				end
			end
		end

		sbar.exec(query_visible_workspaces, function(visible_workspaces)
			f({
				open_windows = open_windows,
				visible_workspaces = visible_workspaces or {},
			})
		end)
	end)
end

local function updateWindow(workspace_index, args)
	local open_windows = args.open_windows[workspace_index] or {}
	local visible_workspaces = args.visible_workspaces

	local icon_line = ""
	local no_app = true
	for _, app in ipairs(open_windows) do
		no_app = false
		local lookup = app_icons[app]
		local icon = (lookup == nil) and app_icons["Default"] or lookup
		icon_line = icon_line .. "" .. icon
	end

	sbar.animate("tanh", settings.animation.duration, function()
		for _, visible_workspace in ipairs(visible_workspaces) do
			if no_app and workspace_index == visible_workspace["workspace"] then
				local monitor_id = visible_workspace["monitor-appkit-nsscreen-screens-id"]
				workspaces[workspace_index]:set({
					drawing = true,
					["label.string"] = " —",
					display = monitor_id,
				})
				return
			end
		end
		if no_app and workspace_index ~= focused_workspace then
			workspaces[workspace_index]:set({ drawing = false })
			return
		end
		if no_app and workspace_index == focused_workspace then
			icon_line = " —"
		end

		workspaces[workspace_index]:set({
			drawing = true,
			["label.string"] = icon_line,
		})
	end)
end

local function updateWindows()
	withWindows(function(args)
		for workspace_index, _ in pairs(workspaces) do
			updateWindow(workspace_index, args)
		end
	end)
end

-- Coalesce rapid front_app_switched / workspace_change bursts so we don't
-- shell out to aerospace once per event.
local pending_update = false
local function scheduleUpdate()
	if pending_update then
		return
	end
	pending_update = true
	sbar.delay(settings.debounce_seconds, function()
		pending_update = false
		updateWindows()
	end)
end

local function updateWorkspaceMonitor()
	sbar.exec(query_workspaces, function(workspaces_and_monitors)
		if not workspaces_and_monitors then
			return
		end
		local workspace_monitor = {}
		for _, entry in ipairs(workspaces_and_monitors) do
			workspace_monitor[entry.workspace] = math.floor(entry["monitor-appkit-nsscreen-screens-id"])
		end
		for workspace_index, _ in pairs(workspaces) do
			workspaces[workspace_index]:set({
				display = workspace_monitor[workspace_index],
			})
		end
	end)
end

sbar.exec(query_workspaces, function(workspaces_and_monitors)
	if not workspaces_and_monitors then
		return
	end
	for _, entry in ipairs(workspaces_and_monitors) do
		local workspace_index = entry.workspace
		local style = appearance.styles.workspace

		local workspace = sbar.add("item", "workspace." .. workspace_index, {
			background = style.background,
			click_script = "aerospace workspace " .. workspace_index,
			drawing = false, -- Hide all items at first
			icon = {
				color = style.icon.color,
				highlight_color = style.icon.highlight_color,
				font = style.icon.font,
				padding_left = style.icon.padding_left,
				padding_right = style.icon.padding_right,
				drawing = true,
				string = workspace_index
					.. (workspace_names[workspace_index] and ": " .. workspace_names[workspace_index] or ""),
			},
			label = {
				color = style.label.color,
				highlight_color = style.label.highlight_color,
				font = style.label.font,
				padding_left = style.label.padding_left,
				padding_right = style.label.padding_right,
				y_offset = style.label.y_offset,
				drawing = true,
			},
		})

		workspaces[workspace_index] = workspace

		workspace:subscribe("aerospace_workspace_change", function(env)
			focused_workspace = env.FOCUSED_WORKSPACE
			local is_focused = focused_workspace == workspace_index

			sbar.animate("tanh", settings.animation.duration, function()
				workspace:set({
					icon = { highlight = is_focused },
					label = { highlight = is_focused },
					blur_radius = settings.blur_radius,
				})
			end)
		end)
	end

	updateWindows()
	updateWorkspaceMonitor()

	root:subscribe("aerospace_workspace_change", function(env)
		focused_workspace = env.FOCUSED_WORKSPACE
		scheduleUpdate()
	end)

	root:subscribe("front_app_switched", function()
		scheduleUpdate()
	end)

	root:subscribe("display_change", function()
		updateWorkspaceMonitor()
		scheduleUpdate()
	end)

	sbar.exec("aerospace list-workspaces --focused", function(initial_focused)
		if not initial_focused then
			return
		end
		focused_workspace = initial_focused:match("^%s*(.-)%s*$")
		if workspaces[focused_workspace] then
			workspaces[focused_workspace]:set({
				icon = { highlight = true },
				label = { highlight = true },
			})
		end
	end)
end)
