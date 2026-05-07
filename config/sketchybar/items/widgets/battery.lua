local icons = require("icons")
local colors = require("appearance").colors
local settings = require("settings")
local sbar = require("sketchybar")
local fonts = require("fonts")

-- Battery indicator item
local battery = sbar.add("item", "widgets.battery", {
	position = "right",
	update_freq = settings.update_freq.battery,
	icon = {
		font = { size = 14.0 },
		padding_left = settings.padding.icon_label_item.icon.padding_left,
		padding_right = settings.padding.icon_label_item.icon.padding_right,
	},
})

-- Charge threshold table; first entry where `charge > min` wins.
-- Final entry (min = -1) acts as the depleted-battery fallback.
local battery_levels = {
	{ min = 80, icon = icons.battery._100, color = colors.green },
	{ min = 60, icon = icons.battery._75, color = colors.green },
	{ min = 40, icon = icons.battery._50, color = colors.green },
	{ min = 20, icon = icons.battery._25, color = colors.orange },
	{ min = -1, icon = icons.battery._0, color = colors.red },
}

-- Cached output of `pmset -g batt` from the most recent routine update,
-- so the popup click doesn't re-shell.
local last_batt_info = ""

-- Time remaining popup item
local remaining_time = sbar.add("item", {
	position = "popup." .. battery.name,
	icon = {
		string = "Time remaining:",
		align = "left",
		font = {
			family = fonts.font.text,
			style = fonts.font.style_map["Regular"],
			size = fonts.font.size,
		},
		padding_left = 2,
	},
	label = {
		string = "00:00h",
		align = "right",
		padding_right = 4,
	},
})

-- Battery update function
battery:subscribe({ "routine", "power_source_change", "system_woke" }, function()
	sbar.exec("pmset -g batt", function(batt_info)
		if not batt_info then
			return
		end
		last_batt_info = batt_info

		local icon = "!"
		local label = "?"
		local found, _, charge = batt_info:find("(%d+)%%")

		if found then
			charge = tonumber(charge)
			label = charge .. "%"
		end

		local color = colors.green
		local charging = batt_info:find("AC Power")

		if charging then
			icon = icons.battery.charging
		elseif found then
			for _, level in ipairs(battery_levels) do
				if charge > level.min then
					icon = level.icon
					color = level.color
					break
				end
			end
		end

		local lead = ""
		if found and charge < 10 then
			lead = "0"
		end

		battery:set({
			icon = { string = icon, color = color },
			label = { string = lead .. label },
		})
	end)
end)

battery:subscribe("mouse.clicked", function()
	local drawing = battery:query().popup.drawing
	battery:set({ popup = { drawing = "toggle" } })

	if drawing == "off" then
		local found, _, remaining = last_batt_info:find(" (%d+:%d+) remaining")
		local label = found and remaining .. "h" or "No estimate"
		remaining_time:set({ label = { string = label } })
	end
end)
