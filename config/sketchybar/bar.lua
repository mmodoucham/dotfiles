local colors = require("appearance").colors
local settings = require("settings")
local sbar = require("sketchybar")

sbar.bar({
	color = colors.bar_bg,
	border_color = colors.bar_border,
	height = settings.height,
	padding_right = 10,
	padding_left = 6,
	sticky = "on",
	topmost = "window",
	y_offset = 0,
	blur_radius = settings.blur_radius,
})
