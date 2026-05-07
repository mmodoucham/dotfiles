return {
	height = 36,
	paddings = 6,
	group_paddings = 5,
	padding = {
		icon_item = {
			icon = {
				padding_left = 12,
				padding_right = 12,
			},
		},
		icon_label_item = {
			icon = {
				padding_left = 8,
				padding_right = 0,
			},
			label = {
				padding_left = 6,
				padding_right = 8,
			},
		},
	},

	animation = {
		duration = 10,
		duration_long = 30,
	},
	blur_radius = 30,
	popup = {
		y_offset = 5,
		width = 250,
	},
	update_freq = {
		battery = 180,
		media = 3,
		calendar = 30,
		cpu = 2.0,
		network = 2.0,
	},
	debounce_seconds = 0.1,

	workspace_names = {
		["1"] = "Browser",
		["2"] = "Terminal",
		["3"] = "Code",
		["4"] = "Editing",
		["5"] = "Dev Tools",
		["6"] = "6",
		["7"] = "7",
		["8"] = "8",
		["9"] = "9",
		["A"] = "Misc",
		["C"] = "Comms",
		["D"] = "Docs",
		["M"] = "Media",
		["R"] = "Roam",
	},
}
