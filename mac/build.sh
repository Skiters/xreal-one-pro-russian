#!/bin/bash
# Native app, Swift only. ./build.sh <version> -> stage/XREAL Updater.app (Apple Silicon + Intel, macOS 12+)
set -euo pipefail
cd "$(dirname "$0")"
version="${1:?version}"
# Signed outside Documents: Finder attributes there break the signature.
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
app="$tmp/XREAL Updater.app"
mkdir -p build stage "$app/Contents/MacOS" "$app/Contents/Resources"
for arch in arm64 x86_64; do
    swiftc -O -whole-module-optimization -target "$arch-apple-macos12.0" Sources/*.swift App/*.swift -o "build/app-$arch"
done
lipo -create build/app-arm64 build/app-x86_64 -output "$app/Contents/MacOS/XREAL Updater"
strip -x "$app/Contents/MacOS/XREAL Updater"
cp Resources/catalog.json Resources/strings.json Resources/AppIcon.icns "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleLocalizations</key><array><string>en</string><string>ru</string><string>zh-Hans</string><string>ja</string><string>ko</string><string>de</string><string>fr</string><string>es</string><string>it</string><string>pl</string><string>cs</string></array>
<key>CFBundleExecutable</key><string>XREAL Updater</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundleIdentifier</key><string>local.xreal.russian-updater.native</string>
<key>CFBundleName</key><string>XREAL Updater</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>4</string>
<key>LSMinimumSystemVersion</key><string>12.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
xattr -cr "$app"
codesign --force --sign - "$app"
codesign --verify --strict --deep "$app"
rm -rf "stage/XREAL Updater.app"
ditto --noextattr --norsrc "$app" "stage/XREAL Updater.app"
