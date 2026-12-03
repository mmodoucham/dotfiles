-- Look and feel matching the Mac: AeroSpace gaps + JankyBorders
-- (config/aerospace/aerospace.toml [gaps], config/borders/bordersrc).
-- Border colours stay with the Omarchy theme. Symlinked to ~/.config/hypr/looknfeel.lua.

hl.config({
  general = {
    -- Hyprland pads every window, so the gap between two is twice gaps_in.
    -- AeroSpace inner: 5px vertical, 7px horizontal -> 3px top/bottom, 4px sides.
    gaps_in = { top = 3, right = 4, bottom = 3, left = 4 },
    -- AeroSpace outer: 5px all round (its 40px top was room for sketchybar;
    -- the Omarchy bar reserves its own space).
    gaps_out = 5,
    -- JankyBorders: width=5.0, hidpi=off.
    border_size = 5,
  },
  decoration = {
    -- JankyBorders style=round, following macOS window corners.
    rounding = 10,
  },
})
