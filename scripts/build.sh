#!/bin/sh
# Build Ember. Usage: scripts/build.sh [Debug|Release] [--install]
#   --install  copy the built app to /Applications and (re)launch it.
set -eu

cd "$(dirname "$0")/.."
configuration="${1:-Release}"
install=false
[ "${2:-}" = "--install" ] && install=true

(cd EmberCore && swift test --quiet)
mise exec -- xcodegen generate --quiet
# The ".noindex" suffix keeps Spotlight from listing development builds next to the
# installed app, where opening one would start a second Ember.
xcodebuild \
    -project Ember.xcodeproj \
    -scheme Ember \
    -configuration "$configuration" \
    -derivedDataPath build/DerivedData.noindex \
    build -quiet

app="build/DerivedData.noindex/Build/Products/$configuration/Ember.app"
# Building registers the app with Launch Services; unregister it for the same reason.
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
    -u "$PWD/$app" 2>/dev/null || true
echo "Built $app"

if $install; then
    pkill -x Ember 2>/dev/null && sleep 1 || true
    rm -rf /Applications/Ember.app
    cp -R "$app" /Applications/
    open /Applications/Ember.app
    echo "Installed and launched /Applications/Ember.app"
fi
