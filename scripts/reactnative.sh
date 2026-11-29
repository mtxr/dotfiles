#!/usr/bin/env bash
# TODO: review this. Run with `mise run reactnative`.
set -e
echo "🔄 Installing React Native Ruby gems (ffi, cocoapods)..."
mise exec ruby -- sudo gem install ffi
mise exec ruby -- sudo gem install cocoapods
# brew tap facebook/fb
# brew install idb-companion
# pip3 install fb-idb --break-system-packages
# brew install ios-deploy
