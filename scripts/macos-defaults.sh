#!/bin/bash
# Configure macOS system defaults for a keyboard-driven dev workflow.
# Run once on a fresh Mac, then log out / restart to apply all changes.

set -euo pipefail

log() { printf "[defaults] %s\n" "$*"; }

log "Configuring macOS defaults..."

# ── Keyboard ──────────────────────────────────────────────
# Fastest key repeat rate (already set to 2, keep it)
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Disable press-and-hold for keys (enable key repeat everywhere)
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Disable auto-correct, auto-capitalize, smart quotes/dashes
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false

# ── Dock ──────────────────────────────────────────────────
# Auto-hide dock
defaults write com.apple.dock autohide -bool true

# Remove dock auto-hide delay
defaults write com.apple.dock autohide-delay -float 0

# Speed up dock hide/show animation
defaults write com.apple.dock autohide-time-modifier -float 0.3

# Minimize windows using scale effect (faster than genie)
defaults write com.apple.dock mineffect -string "scale"

# Don't show recent apps in Dock
defaults write com.apple.dock show-recents -bool false

# Make dock icons smaller
defaults write com.apple.dock tilesize -int 36

# ── Finder ────────────────────────────────────────────────
# Show hidden files
defaults write com.apple.finder AppleShowAllFiles -bool true

# Show all file extensions
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# Show path bar at bottom
defaults write com.apple.finder ShowPathbar -bool true

# Show status bar
defaults write com.apple.finder ShowStatusBar -bool true

# Default to list view
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# Keep folders on top when sorting by name
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# Disable warning when changing file extension
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Avoid creating .DS_Store files on network/USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# ── Screenshots ───────────────────────────────────────────
# Save screenshots to ~/Pictures/Screenshots
mkdir -p "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"

# Save screenshots as PNG
defaults write com.apple.screencapture type -string "png"

# Disable shadow in screenshots
defaults write com.apple.screencapture disable-shadow -bool true

# ── Mission Control / Spaces ──────────────────────────────
# Don't automatically rearrange Spaces based on most recent use
defaults write com.apple.dock mru-spaces -bool false

# Don't switch spaces when switching apps
defaults write NSGlobalDomain AppleSpacesSwitchOnActivate -bool false

# ── Trackpad / Mouse ─────────────────────────────────────
# Enable tap to click
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true

# Increase trackpad speed
defaults write NSGlobalDomain com.apple.trackpad.scaling -float 2.5

# ── Animations ────────────────────────────────────────────
# Speed up Mission Control animation
defaults write com.apple.dock expose-animation-duration -float 0.1

# Reduce window resize animation time
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001

# ── Menu Bar ──────────────────────────────────────────────
# Auto-hide menu bar (sketchybar replaces it)
defaults write NSGlobalDomain _HIHideMenuBar -bool true

# ── Misc ──────────────────────────────────────────────────
# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Expand print panel by default
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Disable the "Are you sure you want to open this application?" dialog
defaults write com.apple.LaunchServices LSQuarantine -bool false

# ── Apply ─────────────────────────────────────────────────
log "Restarting affected services..."
killall Dock 2>/dev/null || true
killall Finder 2>/dev/null || true
killall SystemUIServer 2>/dev/null || true

log "Done. Some changes require a logout or restart to take effect."
