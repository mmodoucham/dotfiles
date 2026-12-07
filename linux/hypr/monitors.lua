-- Monitors: the same desk as the Mac (see primary-horizontal-monitor.png and
-- second-vertical-monitor.png in the repo root).
--
--   main  : horizontal, holds workspaces 1-9      (AeroSpace "main")
--   side  : vertical (portrait), holds A B C D M R (AeroSpace "secondary")
--
-- Monitors are matched by EDID description, not connector, so docks and
-- cable swaps don't matter. Check descriptions with: hyprctl monitors all
-- If the wrong screen ends up rotated, swap the two `desc` values below.
-- Both Dells list 1920x1080@74.97 in their EDID; the SE2725H rejects 100Hz.
-- To try a higher refresh rate, pick one from `hyprctl monitors all` (availableModes).
--
-- Symlinked to ~/.config/hypr/monitors.lua by scripts/setup-linux.sh.

mac_monitors = {
	main = { desc = "Dell Inc. DELL S2721HS", mode = "1920x1080@74.97", position = "0x0" },
	-- Portrait, to the right of main, vertically centred on it ((1920-1080)/2 = 420).
	side = { desc = "Dell Inc. DELL SE2725H", mode = "1920x1080@74.97", position = "1920x-420", transform = 1 },
}

-- Anything else (projectors, hotel TVs): preferred mode, placed automatically.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Laptop panel: below the main monitor when docked, on its own otherwise.
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto-down", scale = 1.25 })

local function apply(m, disabled)
	hl.monitor({
		output = "desc:" .. m.desc,
		mode = m.mode,
		position = m.position,
		scale = 1,
		transform = m.transform or 0,
		disabled = disabled or nil,
	})
end

for _, m in pairs(mac_monitors) do
	apply(m)
end

-- Both Dells share one DisplayPort link through the dock (MST). Turning them
-- back on after the lock screen sometimes fails ("creating MST payload
-- failed" in the kernel log) and leaves them black. Switching them off and on
-- again rebuilds the link, like replugging the dock. Called by
-- linux/bin/dock-display-recover:  hyprctl eval 'mac_monitors_reset()'
function mac_monitors_reset()
	for _, m in pairs(mac_monitors) do
		apply(m, true)
	end
	hl.timer(function()
		for _, m in pairs(mac_monitors) do
			apply(m)
		end
	end, { timeout = 1500, type = "oneshot" })
end

-- GDK scale for X11/XWayland apps (whole numbers only). See Omarchy's default
-- monitors.lua for the reasoning.
hl.env("GDK_SCALE", "1")
