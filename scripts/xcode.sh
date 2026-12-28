#!/bin/bash
# Xcode and the iOS Simulator. Needs an App Store sign-in and about 20 GB of downloads.
set -euo pipefail

if [[ ! -d /Applications/Xcode.app ]]; then
  mas install 497799835 || {
    echo "Sign in to the App Store, install Xcode there, then run: ./install.sh xcode" >&2
    exit 1
  }
fi

if [[ $(xcode-select -p) != /Applications/Xcode.app/* ]]; then
  sudo xcode-select --switch /Applications/Xcode.app
fi
if ! xcodebuild -checkFirstLaunchStatus; then
  sudo xcodebuild -license accept
  sudo xcodebuild -runFirstLaunch
fi
if ! xcrun simctl list runtimes | grep -q '^iOS'; then
  xcodebuild -downloadPlatform iOS
fi
xcrun simctl list runtimes
