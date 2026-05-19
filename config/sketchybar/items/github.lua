-- GitHub PR widget — counts open PRs involving me.
-- Requires: gh CLI authenticated. Click opens dashboard. Right-click refresh.

local sbar = require("sketchybar")
local colors = require("appearance").colors
local fonts = require("fonts")

local gh = sbar.add("item", "widgets.github", {
	position = "right",
	icon = {
		color = colors.magenta,
		padding_left = 8,
		padding_right = 4,
		string = "\u{f02a2}",
	},
	label = {
		string = "--",
		font = {
			family = fonts.font_heavy.text,
			style = fonts.font_heavy.style_map["Regular"],
			size = fonts.font_heavy.size,
		},
		padding_right = 8,
	},
	update_freq = 300,
	padding_left = 4,
	padding_right = 4,
	drawing = false,
})

local function fetch_prs()
	local cmd = "command -v gh >/dev/null 2>&1 && "
		.. "gh search prs --state=open --involves=@me --limit 50 --json id 2>/dev/null "
		.. "| tr -d '[:space:]' || printf ''"
	sbar.exec(cmd, function(result)
		local trimmed = (result or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if trimmed == "" then
			gh:set({ drawing = false })
			return
		end
		local _, count = trimmed:gsub('"id"', "")
		gh:set({ drawing = true, label = { string = tostring(count) } })
	end)
end

gh:subscribe({ "forced", "routine", "system_woke" }, fetch_prs)
gh:subscribe("mouse.clicked", function(env)
	if env.BUTTON == "right" then
		fetch_prs()
	else
		sbar.exec("open https://github.com/pulls")
	end
end)

fetch_prs()
