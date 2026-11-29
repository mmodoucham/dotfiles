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
| `auto_dnd.lua` | Detects Zoom/Teams/Meet calls and delegates Focus ownership to dotfiles-focus. |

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

The Raycast actions and call watcher use one controller, `dotfiles-focus`.
Run `make link` to install its command link, then create these Shortcuts with
these exact names:

| Shortcut | Required behavior |
|----------|-------------------|
| `Focus Status` | Read the current Focus and output its name as one line. If no Focus is active, output the literal `off`. It must not change Focus. |
| `DND On` | Turn Do Not Disturb on. |
| `DND Off` | Turn Do Not Disturb off. |
| `Focus Coding` | Turn your chosen coding Focus on. |
| `Focus Off` | Turn the current Focus off. |

For `Focus Status`, use **Get Current Focus**, inspect its name, and output that
name when present; otherwise output a Text value of `off`. Use **Stop and Output**
to return the selected text. Verify it from a terminal with
`shortcuts run "Focus Status"` both with and without Focus enabled.

Manual commands:

```bash
dotfiles-focus coding
dotfiles-focus off
```

Hammerspoon calls `call-start` or `call-end` every ten seconds. If any Focus is
already active when a call starts, it is left alone. Otherwise the controller
enables DND, reads back its name, and records ownership. At call end it disables
only that owned mode. Raycast's manual actions immediately invalidate automatic
ownership once they acquire the shared lock, so coding Focus survives call end
and manual Off stays off for the rest of the call.

Requests are serialized. Failed Shortcuts return nonzero and are logged; automatic
failures retry at the next poll. Missing, empty, or failed `Focus Status` output
prevents automatic changes. A Hammerspoon reload resumes reconciliation from the
stored ownership rather than assuming it knows the previous state.

State lives in `${XDG_STATE_HOME:-~/.local/state}/dotfiles/focus`. If a process is
forcibly killed, a stale `lock` directory may remain. Check its `pid` file and
confirm that process is no longer running before removing that lock directory.
Do not remove a lock while a controller is executing a Shortcut.

Changes made through macOS Control Center are detected when they select a
*different* Focus. Switching away and back to the identical mode between polls
cannot be distinguished from the controller's own mode; use the Raycast commands
when you want to override call automation reliably. Call detection still uses
window-title heuristics, so a meeting-like window can be a false positive.

## First run

Run `make link` in the dotfiles repository first. It connects `~/.hammerspoon`
to this directory and installs `dotfiles-focus`. It refuses to replace an
existing configuration. If you previously customized Hammerspoon's `MJConfigFile`
preference, verify `hs.configdir` in the Hammerspoon console points here.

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
