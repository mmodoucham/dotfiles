-- Next calendar event widget — reads upcoming event via osascript.
-- Hidden when nothing is scheduled in the next 24h.

local sbar = require("sketchybar")
local colors = require("appearance").colors
local fonts = require("fonts")

local event = sbar.add("item", "widgets.next_event", {
	position = "right",
	icon = {
		color = colors.cyan,
		padding_left = 8,
		padding_right = 4,
		string = "\u{f00ed}",
	},
	label = {
		string = "",
		max_chars = 30,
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

local SCRIPT = [[osascript -l JavaScript -e '
const Cal = Application("Calendar");
const now = new Date();
const end = new Date(now.getTime() + 86400000);
let best = null;
for (const cal of Cal.calendars()) {
  try {
    for (const ev of cal.events.whose({ _and: [
      { startDate: { _greaterThan: now } },
      { startDate: { _lessThan: end } },
    ]})()) {
      const s = ev.startDate();
      if (!best || s < best.startDate()) best = ev;
    }
  } catch (e) {}
}
if (best) {
  const s = best.startDate();
  String(s.getHours()).padStart(2,"0")+":"+String(s.getMinutes()).padStart(2,"0")+" "+best.summary();
}
' 2>/dev/null]]

local function fetch_event()
	sbar.exec(SCRIPT, function(result)
		local trimmed = (result or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if trimmed == "" then
			event:set({ drawing = false })
		else
			event:set({ drawing = true, label = { string = trimmed } })
		end
	end)
end

event:subscribe({ "forced", "routine", "system_woke" }, fetch_event)
event:subscribe("mouse.clicked", function(env)
	if env.BUTTON == "right" then
		fetch_event()
	else
		sbar.exec("open -a Calendar")
	end
end)

fetch_event()
