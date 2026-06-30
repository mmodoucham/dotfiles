local sbar = require("sketchybar")
local fonts = require("fonts")

local cal = sbar.add("item", {
	icon = {
		font = {
			family = fonts.font_heavy.text,
			style = fonts.font_heavy.style_map["Regular"],
			size = fonts.font_heavy.size,
		},
		padding_left = 8,
	},
	label = {
		align = "right",
		font = {
			family = fonts.font_heavy.text,
			style = fonts.font_heavy.style_map["Regular"],
			size = fonts.font_heavy.size,
		},
		padding_right = 10,
	},
	position = "right",
	update_freq = 30,
	padding_left = 1,
	padding_right = 1,
})

local function pacific_time()
	local handle = io.popen("TZ='America/Los_Angeles' date +'%H:%M %Z'")
	if not handle then
		return nil
	end
	local result = handle:read("*l")
	handle:close()
	return result
end

cal:subscribe({ "forced", "routine", "system_woke" }, function()
	local pacific = pacific_time()
	local label = os.date("%H:%M")
	if pacific then
		label = pacific .. "  •  " .. label
	end
	cal:set({ icon = os.date("%a %b %d"), label = label })
end)
