#!/bin/bash
set -euo pipefail

# macOS keeps Finder in the Dock automatically.
apps=(
  /Applications/Firefox.app
  /System/Applications/Calendar.app
  "/System/Applications/System Settings.app"
  /System/Applications/Utilities/Terminal.app
)
if [[ -d /Applications/Spotify.app ]]; then
  apps+=(/Applications/Spotify.app)
fi

tiles=()
for app in "${apps[@]}"; do
  if [[ ! -d "$app" ]]; then
    echo "Missing $app. Dock unchanged." >&2
    exit 1
  fi
  tiles+=("<dict>
    <key>tile-type</key><string>file-tile</string>
    <key>tile-data</key><dict><key>file-data</key><dict>
      <key>_CFURLString</key><string>$app</string>
      <key>_CFURLStringType</key><integer>0</integer>
    </dict></dict>
  </dict>")
done

defaults write com.apple.dock persistent-apps -array "${tiles[@]}"
defaults write com.apple.dock show-recents -bool false
killall Dock
