# Three-Finger Swipe Workspace Switching (aerospace-swipe)

Date: 2026-07-12
Status: Approved

## Goal

Switch AeroSpace workspaces with a three-finger horizontal trackpad swipe,
mimicking macOS native virtual-desktop switching.

## Approach

Use [acsandmann/aerospace-swipe](https://github.com/acsandmann/aerospace-swipe),
a small open-source C daemon that reads trackpad multitouch events and talks to
the AeroSpace server socket. Chosen over MediosZ/SwipeAeroSpace (menu-bar app,
fewer options) and BetterTouchTool (paid, not dotfiles-friendly).

## Components

### 1. Config: `config/aerospace-swipe/config.json`

Stowed to `~/.config/aerospace-swipe/config.json` by the existing `make link`
(stow) flow. Settings (user-selected):

```json
{
  "haptic": true,
  "natural_swipe": true,
  "wrap_around": true,
  "skip_empty": true,
  "fingers": 3
}
```

`wrap_around` and `skip_empty` are upstream defaults but are pinned explicitly.

### 2. Installer: `scripts/aerospace-swipe-setup.sh`

Modeled on `scripts/aerospace-setup.sh`. Idempotent:

- Verify prerequisites: git, clang (Xcode CLT).
- Clone or update `~/.local/share/aerospace-swipe` (upstream's own install
  location; the launch agent points at the app bundle inside the clone, so the
  clone must persist).
- Unload existing launch agent if loaded, then `make install` (builds, signs
  with accessibility entitlement, installs and loads
  `~/Library/LaunchAgents/com.acsandmann.swipe.plist`).
- Move the macOS system gesture off three fingers so it does not conflict:
  set `TrackpadThreeFingerHorizSwipeGesture=0` and
  `TrackpadFourFingerHorizSwipeGesture=2` in both
  `com.apple.AppleMultitouchTrackpad` and
  `com.apple.driver.AppleBluetoothMultitouch.trackpad`, then `killall Dock`.
  Native full-screen-app switching remains available on four fingers. A
  logout/login may be needed for System Settings UI to reflect the change.
- Remind the user to grant Accessibility permission (the daemon prompts on
  first run).

### 3. Behavior notes

- Workspaces are pinned per monitor, so swiping cycles within the focused
  monitor's non-empty workspaces (1-9 on DELL S2721HS, A/C/D/M/R on
  DELL SE2725H) — matching the per-monitor feel of native spaces.
- Config changes take effect after `make restart` in the clone dir (unload +
  reload of the launch agent).

## Testing

1. Run the setup script; confirm `launchctl list | grep acsandmann` shows the
   agent loaded.
2. Grant Accessibility permission when prompted.
3. Physically verify: three-finger swipe left/right switches workspaces in
   natural direction, wraps around, skips empty workspaces, haptic tick fires,
   and macOS no longer intercepts the gesture.

## Out of scope

- Vertical/other gestures, Mission Control replacement, BTT integration.
