#!/usr/bin/env bash
# TODO REVIEW THIS (carried over from the chezmoi install script).
set -e
echo "🔄 Installing React Native Ruby gems (ffi, cocoapods)..."
mise exec ruby -- sudo gem install ffi
mise exec ruby -- sudo gem install cocoapods
# brew tap facebook/fb
# brew install idb-companion
# pip3 install fb-idb --break-system-packages
# brew install ios-deploy
