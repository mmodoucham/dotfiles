local settings = require("settings")
local sbar = require("sketchybar")
local fonts = require("fonts")

local M = {}

local function with_alpha(color, alpha)
	if alpha > 1.0 or alpha < 0.0 then
		return color
	end
	return (color & 0x00ffffff) | (math.floor(alpha * 255.0) * 0x1000000)
end

-- Catppuccin palettes (full base palette only; semantic aliases are derived
-- in build_active so themes stay in lockstep).
local catppuccin = {
	mocha = {
		rosewater = 0xfff5e0dc,
		flamingo = 0xfff2cdcd,
		pink = 0xfff5c2e7,
		mauve = 0xffcba6f7,
		red = 0xfff38ba8,
		maroon = 0xffeba0ac,
		peach = 0xfffab387,
		yellow = 0xfff9e2af,
		green = 0xffa6e3a1,
		teal = 0xff94e2d5,
		sky = 0xff89dceb,
		sapphire = 0xff74c7ec,
		blue = 0xff89b4fa,
		lavender = 0xffb4befe,
		text = 0xffcdd6f4,
		subtext1 = 0xffbac2de,
		subtext0 = 0xffa6adc8,
		overlay2 = 0xff9399b2,
		overlay1 = 0xff7f849c,
		overlay0 = 0xff6c7086,
		surface2 = 0xff585b70,
		surface1 = 0xff45475a,
		surface0 = 0xff313244,
		base = 0xff1e1e2e,
		mantle = 0xff181825,
		crust = 0xff11111b,
	},
	macchiato = {
		rosewater = 0xfff4dbd6,
		flamingo = 0xfff0c6c6,
		pink = 0xfff5a97f,
		mauve = 0xffc6a0f6,
		red = 0xffed8796,
		maroon = 0xffee99a0,
		peach = 0xfff5a97f,
		yellow = 0xffeed49f,
		green = 0xffa6da95,
		teal = 0xff8bd5ca,
		sky = 0xff91d7e3,
		sapphire = 0xff7dc4e4,
		blue = 0xff8aadf4,
		lavender = 0xffb7bdf8,
		text = 0xffcad3f5,
		subtext1 = 0xffb8c0e0,
		subtext0 = 0xffa5adcb,
		overlay2 = 0xff939ab7,
		overlay1 = 0xff8087a2,
		overlay0 = 0xff6e738d,
		surface2 = 0xff5b6078,
		surface1 = 0xff494d64,
		surface0 = 0xff363a4f,
		base = 0xff24273a,
		mantle = 0xff1e2030,
		crust = 0xff181926,
	},
	latte = {
		rosewater = 0xffdc8a78,
		flamingo = 0xffdd7878,
		pink = 0xffea76cb,
		mauve = 0xff8839ef,
		red = 0xffd20f39,
		maroon = 0xffe64553,
		peach = 0xfffe640b,
		yellow = 0xffdf8e1d,
		green = 0xff40a02b,
		teal = 0xff179299,
		sky = 0xff04a5e5,
		sapphire = 0xff209fb5,
		blue = 0xff1e66f5,
		lavender = 0xff7287fd,
		text = 0xff4c4f69,
		subtext1 = 0xff5c5f77,
		subtext0 = 0xff6c6f85,
		overlay2 = 0xff7c7f93,
		overlay1 = 0xff8c8fa1,
		overlay0 = 0xff9ca0b0,
		surface2 = 0xffacb0be,
		surface1 = 0xffbcc0cc,
		surface0 = 0xffccd0da,
		base = 0xffeff1f5,
		mantle = 0xffe6e9ef,
		crust = 0xffdce0e8,
	},
	rose_pine_moon = {
		-- Rosé Pine Moon mapped onto Catppuccin slot names so build_active works unchanged.
		rosewater = 0xffea9a97,
		flamingo  = 0xffea9a97,
		pink      = 0xffea9a97,
		mauve     = 0xffc4a7e7,
		red       = 0xffeb6f92,
		maroon    = 0xffeb6f92,
		peach     = 0xfff6c177,
		yellow    = 0xfff6c177,
		green     = 0xff3e8fb0,
		teal      = 0xff9ccfd8,
		sky       = 0xff9ccfd8,
		sapphire  = 0xff3e8fb0,
		blue      = 0xff3e8fb0,
		lavender  = 0xffc4a7e7,
		text      = 0xffe0def4,
		subtext1  = 0xff908caa,
		subtext0  = 0xff908caa,
		overlay2  = 0xff6e6a86,
		overlay1  = 0xff6e6a86,
		overlay0  = 0xff56526e,
		surface2  = 0xff44415a,
		surface1  = 0xff393552,
		surface0  = 0xff2a273f,
		base      = 0xff232136,
		mantle    = 0xff2a283e,
		crust     = 0xff1f1d2e,
	},
}

-- Build the flat "active palette" used by every widget.
-- Keep the full Catppuccin palette + add semantic aliases (white/red/green/...)
-- and background tiers (bg1..bg4) so theme switches propagate everywhere.
local function build_active(name)
	local t = catppuccin[name]
	local active = {}
	for k, v in pairs(t) do
		active[k] = v
	end

	-- Semantic aliases (theme-driven)
	active.white = t.text
	active.black = t.crust
	active.grey = t.overlay1
	active.orange = t.peach
	active.magenta = t.mauve

	-- Backgrounds derived from theme
	active.bg1 = t.base
	active.bg2 = t.surface0
	active.bg3 = with_alpha(t.crust, 0.5)
	active.bg4 = with_alpha(t.crust, 0.2)
	active.bar_bg = with_alpha(t.crust, 0.5)
	active.bar_border = t.surface0
	active.popup_bg = t.mantle
	active.popup_border = t.overlay1

	-- Theme-invariant constants (kept stable across themes intentionally)
	active.transparent = 0x00000000
	active.default = 0x80ffffff
	active.spotify_green = 0xe040a02b
	active.accent = t.mauve
	active.accent_bright = 0x00efc2fc -- intentionally translucent (workspace bg)
	active.accent_tbright = 0x33efc2fc

	return active
end

-- M.colors.<key> resolves to the active palette via metatable so existing
-- callers like `colors.green` follow theme switches automatically.
M.colors = setmetatable({
	with_alpha = with_alpha,
	themes = catppuccin,
}, {
	__index = function(self, k)
		return rawget(self, "active") and self.active[k] or nil
	end,
})

function M.set_theme(name)
	assert(catppuccin[name], "unknown theme: " .. tostring(name))
	M.colors.active = build_active(name)
end

-- Set the active theme
M.set_theme("rose_pine_moon")

-- Holds specific styles for different components, like workspaces.
-- These are applied manually in their respective files.
M.styles = {
	workspace = {
		background = {
			color = M.colors.accent_bright,
			drawing = true,
		},
		icon = {
			color = M.colors.white,
			highlight_color = M.colors.text,
			font = {
				family = fonts.font.text,
				style = fonts.font.style_map["Bold"],
				size = fonts.font.size,
			},
			padding_left = 12,
			padding_right = 2,
		},
		label = {
			color = M.colors.mauve,
			highlight_color = M.colors.peach,
			font = "sketchybar-app-font:Regular:16.0",
			padding_left = 2,
			padding_right = 12,
			y_offset = -1,
		},
	},
}

sbar.default({
	background = {
		border_color = M.colors.bar_border,
		border_width = 3,
		color = M.colors.bg4,
		corner_radius = 0,
		height = 32,
		image = {
			corner_radius = 9,
			border_color = M.colors.white,
			border_width = 1,
		},
	},
	icon = {
		font = {
			family = fonts.font_icon.text,
			style = fonts.font_icon.style_map["Bold"],
			size = fonts.font_icon.size,
		},
		color = M.colors.sapphire,
		highlight_color = M.colors.green,
		padding_left = 0,
		padding_right = 0,
	},
	label = {
		font = {
			family = fonts.font.text,
			style = fonts.font.style_map["Semibold"],
			size = fonts.font.size,
		},
		color = M.colors.blue,
		padding_left = settings.paddings,
		padding_right = settings.paddings,
	},
	popup = {
		align = "center",
		background = {
			border_width = 0,
			corner_radius = 6,
			color = M.colors.popup_bg,
			border_color = M.colors.popup_border,
			shadow = { drawing = true },
		},
		blur_radius = 50,
		y_offset = settings.popup.y_offset,
	},
	padding_left = 3,
	padding_right = 3,
	scroll_texts = true,
	updates = "on",
})

return M
