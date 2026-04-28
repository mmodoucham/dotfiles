# Hammerspoon Config

Modular Hammerspoon config that complements the AeroSpace + Karabiner + sketchybar setup.

## Modules

| File | What it does |
|------|--------------|
| `init.lua` | Entry point; loads all modules. |
| `reload.lua` | Auto-reloads config when any `.lua` file in this dir changes. |
| `swipe.lua` | 4-finger horizontal trackpad swipe → `aerospace workspace next/prev`. |
| `monitors.lua` | On display connect/disconnect: reload AeroSpace, refresh sketchybar, alert. |
| `toggle_apps.lua` | Quake-style app toggles via `Meh+Shift+<key>` (CapsLock+Shift). |
| `auto_dnd.lua` | Detects Zoom/Teams/Meet calls and toggles macOS Focus via Shortcuts. |

## Default keybindings (toggle_apps.lua)

All use **CapsLock + Shift + key** (CapsLock = Meh = Cmd+Ctrl+Alt):

| Key | App |
|-----|-----|
| `Return` | Ghostty |
| `\` | Arc |
| `O` | Obsidian |
| `S` | Slack |
| `Z` | Zed |

Behavior: launch if not running, focus if running, hide if focused.

## Swipe gesture

Default is **4-finger** horizontal swipe (avoids macOS's reserved 3-finger gestures).
To use 3-finger instead:

1. Open System Settings → Trackpad → More Gestures
2. Set "Swipe between full-screen apps" to **Off** (or change to 4 fingers)
3. Edit `swipe.lua` and set `FINGER_COUNT = 3`

## Auto-DND setup (one-time)

`auto_dnd.lua` toggles macOS Focus by calling user Shortcuts. Create them once:

1. Open the **Shortcuts** app
2. New Shortcut → Add action → "Set Focus" → On (Do Not Disturb)
   - Name it exactly `DND On`
3. New Shortcut → Add action → "Set Focus" → Off (Do Not Disturb)
   - Name it exactly `DND Off`

If you skip this, Hammerspoon will log a warning and no-op — nothing breaks.

## First run

1. Open **Hammerspoon.app** once.
2. Grant **Accessibility** permission when prompted (System Settings → Privacy & Security → Accessibility).
3. Enable "Launch Hammerspoon at login" in the Hammerspoon menu bar icon.
4. Click the menu bar icon → "Reload Config".

You should see a brief "Hammerspoon ready" overlay.

## Troubleshooting

- **Swipe doesn't trigger**: open Hammerspoon Console (menu bar → Console) and watch the `swipe` logger. If you see no events, Accessibility permission likely isn't granted.
- **Wrong direction**: edit `swipe.lua` and swap `next` ↔ `prev` in `runAerospace` calls.
- **Too sensitive / not sensitive enough**: tune `SWIPE_THRESHOLD` (lower = more sensitive) and `COOLDOWN_SEC` in `swipe.lua`.
- **App toggle conflicts with existing AeroSpace bindings**: AeroSpace uses `Meh+Shift+<letter>` for `move-node-to-workspace`. The toggles here use letters AeroSpace doesn't claim (`o`, `z`, plus `\`, `Return`). If you add a new binding, double-check `aerospace.toml`.
