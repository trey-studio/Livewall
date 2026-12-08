#!/bin/bash
# Builds Livewall.app and wraps it in a drag-to-Applications disk image: dist/Livewall-<version>.dmg
set -euo pipefail
cd "$(dirname "$0")"

./build.sh

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/Info.plist)"
DMG="dist/Livewall-$VERSION.dmg"
mkdir -p dist
rm -f "$DMG"

# Lay out the disk image outside iCloud Drive, same as build.sh.
WORK="$(mktemp -d)"
ditto Livewall.app "$WORK/Livewall/Livewall.app"
ln -s /Applications "$WORK/Livewall/Applications"
hdiutil create -volname "Livewall" -srcfolder "$WORK/Livewall" -fs HFS+ -format UDZO -ov "$WORK/Livewall.dmg" >/dev/null
mv "$WORK/Livewall.dmg" "$DMG"
rm -rf "$WORK"

echo "Packaged $DMG"
