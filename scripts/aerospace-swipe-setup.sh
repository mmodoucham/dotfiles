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
command -v git >/dev/null 2>&1 || {
    log "Error: git not found."
    exit 1
}
command -v clang >/dev/null 2>&1 || {
    log "Error: clang not found. Install Xcode Command Line Tools: xcode-select --install"
    exit 1
}

# --- Clone or update (launch agent points into this dir; it must persist) ---
if [ -d "$CLONE_DIR/.git" ]; then
    log "Updating existing clone in $CLONE_DIR..."
    git -C "$CLONE_DIR" pull --ff-only
else
    log "Cloning aerospace-swipe to $CLONE_DIR..."
    mkdir -p "$(dirname "$CLONE_DIR")"
    git clone "$REPO_URL" "$CLONE_DIR"
fi

# --- Build + install launch agent (unload first so re-runs are idempotent) ---
if [ -f "$PLIST" ]; then
    log "Unloading existing launch agent..."
    launchctl unload "$PLIST" >/dev/null 2>&1 || true
fi
log "Building and installing (make install)..."
make -C "$CLONE_DIR" install

# --- Move macOS system gesture off three fingers (keep it on four) ---
log "Setting macOS spaces-switch gesture to four fingers..."
defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerHorizSwipeGesture -int 0
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadThreeFingerHorizSwipeGesture -int 0
defaults write com.apple.AppleMultitouchTrackpad TrackpadFourFingerHorizSwipeGesture -int 2
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadFourFingerHorizSwipeGesture -int 2
killall Dock >/dev/null 2>&1 || true

log "Done. Grant Accessibility permission when prompted"
log "(System Settings > Privacy & Security > Accessibility > AerospaceSwipe)."
log "Config: ~/.config/aerospace-swipe/config.json — after edits run: make -C $CLONE_DIR restart"
