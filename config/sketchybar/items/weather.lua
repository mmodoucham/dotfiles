-- Weather widget — fetches from wttr.in (geolocated by IP)
-- Click to open Apple Weather. Right-click forces refresh.

local sbar = require("sketchybar")
local colors = require("appearance").colors
local fonts = require("fonts")

local weather = sbar.add("item", "widgets.weather", {
	position = "right",
	icon = {
		color = colors.yellow,
		padding_left = 8,
		padding_right = 4,
		string = "\u{f0599}",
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
	update_freq = 1800,
	padding_left = 4,
	padding_right = 4,
})

local function fetch_weather()
	sbar.exec("curl -s --max-time 5 'wttr.in/?format=%c+%t' 2>/dev/null || printf '? --'", function(result)
		local trimmed = (result or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if trimmed == "" or trimmed:match("Unknown") then
			weather:set({ label = { string = "--" } })
		else
			weather:set({ label = { string = trimmed } })
		end
	end)
end

weather:subscribe({ "forced", "routine", "system_woke" }, fetch_weather)
weather:subscribe("mouse.clicked", function(env)
	if env.BUTTON == "right" then
		fetch_weather()
	else
		sbar.exec("open -a Weather")
	end
end)

fetch_weather()
