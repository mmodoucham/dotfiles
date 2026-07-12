# aerospace-swipe Three-Finger Workspace Switching Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Switch AeroSpace workspaces with three-finger trackpad swipes via the aerospace-swipe daemon, configured and installed from this dotfiles repo.

**Architecture:** A tracked JSON config stowed to `~/.config/aerospace-swipe/` plus an idempotent setup script that clones/builds/installs the upstream daemon as a launchd agent and moves the conflicting macOS system gesture from three to four fingers.

**Tech Stack:** bash, GNU stow, aerospace-swipe (clang-built C daemon, launchd agent `com.acsandmann.swipe.plist`).

## Global Constraints

- Shell scripts: bash, `set -euo pipefail`, 4-space indent (shfmt -i 4), must pass shellcheck (pre-commit runs both).
- Scripts must be idempotent (safe to re-run), matching `scripts/aerospace-setup.sh` style with a `log()` helper.
- Commits use conventional format (`feat:`, `chore:` …), no attribution.
- Spec: `docs/superpowers/specs/2026-07-12-aerospace-swipe-design.md`.

---

### Task 1: Tracked config for aerospace-swipe

**Files:**
- Create: `config/aerospace-swipe/config.json`

**Interfaces:**
- Produces: `~/.config/aerospace-swipe/config.json` symlink (via stow), read by the daemon installed in Task 2.

- [ ] **Step 1: Create the config file**

Create `config/aerospace-swipe/config.json`:

```json
{
  "haptic": true,
  "natural_swipe": true,
  "wrap_around": true,
  "skip_empty": true,
  "fingers": 3
}
```

- [ ] **Step 2: Stow it and verify the symlink**

Run: `make link`
Then: `readlink ~/.config/aerospace-swipe` (or `readlink ~/.config/aerospace-swipe/config.json`)
Expected: resolves into `dotfiles-public/config/aerospace-swipe`, and `cat ~/.config/aerospace-swipe/config.json` prints the JSON above.

- [ ] **Step 3: Commit**

```bash
git add config/aerospace-swipe/config.json
git commit -m "feat(aerospace): add aerospace-swipe gesture config"
```

### Task 2: Setup script — install daemon, fix macOS gesture conflict

**Files:**
- Create: `scripts/aerospace-swipe-setup.sh`

**Interfaces:**
- Consumes: `~/.config/aerospace-swipe/config.json` from Task 1 (daemon reads it at startup).
- Produces: running launchd agent `com.acsandmann.swipe.plist`; macOS three-finger horizontal swipe freed for the daemon.

- [ ] **Step 1: Write the script**

Create `scripts/aerospace-swipe-setup.sh` (mode 755):

```bash
#!/usr/bin/env bash
# Install aerospace-swipe (three-finger workspace switching), start its
# launchd agent, and move the conflicting macOS system gesture to four fingers.

set -euo pipefail

export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

REPO_URL="https://github.com/acsandmann/aerospace-swipe.git"
CLONE_DIR="$HOME/.local/share/aerospace-swipe"
PLIST="$HOME/Library/LaunchAgents/com.acsandmann.swipe.plist"

log() { printf "[aerospace-swipe-setup] %s\n" "$*"; }

# --- Prerequisites ---
command -v git >/dev/null 2>&1 || { log "Error: git not found."; exit 1; }
command -v clang >/dev/null 2>&1 || { log "Error: clang not found. Install Xcode Command Line Tools: xcode-select --install"; exit 1; }

# --- Clone or update (launch agent points into this dir; it must persist) ---
if [ -d "$CLONE_DIR/.git" ]; then
    log "Updating existing clone in $CLONE_DIR…"
    git -C "$CLONE_DIR" pull --ff-only
else
    log "Cloning aerospace-swipe to $CLONE_DIR…"
    mkdir -p "$(dirname "$CLONE_DIR")"
    git clone "$REPO_URL" "$CLONE_DIR"
fi

# --- Build + install launch agent (unload first so re-runs are idempotent) ---
if [ -f "$PLIST" ]; then
    log "Unloading existing launch agent…"
    launchctl unload "$PLIST" >/dev/null 2>&1 || true
fi
log "Building and installing (make install)…"
make -C "$CLONE_DIR" install

# --- Move macOS system gesture off three fingers (keep it on four) ---
log "Setting macOS spaces-switch gesture to four fingers…"
defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerHorizSwipeGesture -int 0
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadThreeFingerHorizSwipeGesture -int 0
defaults write com.apple.AppleMultitouchTrackpad TrackpadFourFingerHorizSwipeGesture -int 2
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadFourFingerHorizSwipeGesture -int 2
killall Dock >/dev/null 2>&1 || true

log "Done. Grant Accessibility permission when prompted"
log "(System Settings > Privacy & Security > Accessibility > AerospaceSwipe)."
log "Config: ~/.config/aerospace-swipe/config.json — after edits run: make -C $CLONE_DIR restart"
```

- [ ] **Step 2: Lint**

Run: `shellcheck scripts/aerospace-swipe-setup.sh && shfmt -d -i 4 scripts/aerospace-swipe-setup.sh`
Expected: no output (clean).

- [ ] **Step 3: Run it**

Run: `bash scripts/aerospace-swipe-setup.sh`
Expected: clone/build succeeds, `Launch agent plist installed`, `Loading launch agent...`, final Done message.

- [ ] **Step 4: Verify the agent is loaded**

Run: `launchctl list | grep -i swipe`
Expected: a line containing `com.acsandmann.swipe` (PID may be `-` until Accessibility permission is granted).

- [ ] **Step 5: Commit**

```bash
git add scripts/aerospace-swipe-setup.sh
git commit -m "feat(aerospace): add aerospace-swipe install script"
```

### Task 3: Manual verification (human-in-the-loop)

**Files:** none

- [ ] Grant Accessibility permission when macOS prompts (System Settings > Privacy & Security > Accessibility).
- [ ] Three-finger swipe left/right switches AeroSpace workspaces in natural direction with haptic tick, wraps around, skips empty workspaces.
- [ ] Swipe on each monitor cycles only that monitor's workspaces (1-9 primary, A/C/D/M/R secondary).
- [ ] macOS no longer intercepts the three-finger gesture; four-finger swipe still switches native full-screen apps.
