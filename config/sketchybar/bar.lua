local appearance = require("appearance")
local settings = require("settings")
local sbar = require("sketchybar")

-- Equivalent to the --bar domain
sbar.bar({
	color = appearance.colors.josean.bar_bg,
	height = settings.height,
	padding_right = 10,
	padding_left = 6,
	sticky = "on",
	topmost = "window",
	y_offset = 0,
	blur_radius = 30,
})
