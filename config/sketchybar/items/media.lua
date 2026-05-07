local colors = require("appearance").colors
local icons = require("icons")
local sbar = require("sketchybar")
local fonts = require("fonts")
local settings = require("settings")

local media = sbar.add("item", "media", {
	position = "center",
	icon = {
		string = icons.media.play_pause,
		font = { size = 14.0 },
		padding_left = 8,
		padding_right = 4,
		color = colors.green,
	},
	label = {
		string = "",
		max_chars = 40,
		font = {
			family = fonts.font.text,
			style = fonts.font.style_map["Regular"],
			size = 12.0,
		},
		padding_right = 8,
	},
	drawing = false,
	update_freq = settings.update_freq.media,
	associated_display = 1,
})

media:subscribe({ "routine", "forced", "system_woke" }, function()
	sbar.exec("nowplaying-cli get playbackRate title artist 2>/dev/null", function(result)
		if not result or result == "" then
			media:set({ drawing = false })
			return
		end

		local lines = {}
		for line in result:gmatch("[^\n]+") do
			table.insert(lines, line)
		end

		local rate = tonumber(lines[1]) or 0
		local title = lines[2] or ""
		local artist = lines[3] or ""

		if title == "" or title == "null" then
			media:set({ drawing = false })
			return
		end

		if rate > 0 then
			local display = title
			if artist ~= "" and artist ~= "null" then
				display = artist .. " - " .. title
			end

			media:set({
				drawing = true,
				label = { string = display },
				icon = { color = colors.green },
			})
		else
			media:set({ drawing = false })
		end
	end)
end)

media:subscribe("mouse.clicked", function()
	sbar.exec("nowplaying-cli togglePlayPause")
end)
