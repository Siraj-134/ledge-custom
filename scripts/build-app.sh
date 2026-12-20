#!/bin/bash
# Builds "build/Ledge Custom.app", and with --install installs to /Applications
# and refreshes releases/Ledge-Custom.dmg and releases/Ledge-Custom.zip.
set -euo pipefail

cd "$(dirname "$0")/.."
APP_NAME="Ledge Custom"
EXECUTABLE="LedgeCustom"
BUNDLE_ID="app.ledge.siraj.custom"
APP="build/${APP_NAME}.app"
INSTALL_PATH="/Applications/${APP_NAME}.app"
RELEASES_DIR="releases"
DMG_PATH="${RELEASES_DIR}/Ledge-Custom.dmg"
ZIP_PATH="${RELEASES_DIR}/Ledge-Custom.zip"
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

swift build -c release
BIN="$(swift build -c release --show-bin-path)/Ledge"

rm -rf "$APP" build/AppIcon.icns build/AppIcon.iconset build/icon-1024.png
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$RELEASES_DIR"
cp "$BIN" "$APP/Contents/MacOS/${EXECUTABLE}"
chmod +x "$APP/Contents/MacOS/${EXECUTABLE}"
cp Resources/Info.plist "$APP/Contents/Info.plist"

ICONSET=build/AppIcon.iconset
mkdir -p "$ICONSET"
swift scripts/make-icon.swift build/icon-1024.png
for size in 16 32 128 256 512; do
    sips -z $size $size build/icon-1024.png --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
    sips -z $((size * 2)) $((size * 2)) build/icon-1024.png --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o build/AppIcon.icns
cp build/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

codesign --force --deep --sign "${LEDGE_SIGN_IDENTITY:--}" --identifier "$BUNDLE_ID" "$APP"
codesign --verify --deep --strict --verbose=2 "$APP"

echo "Built $APP"

if [ "${1:-}" = "--install" ]; then
    pkill -x "$EXECUTABLE" 2>/dev/null || true
    pkill -f "/Applications/Ledge Custom.app/Contents/MacOS/" 2>/dev/null || true
    sleep 0.5

    rm -rf "$INSTALL_PATH"
    cp -R "$APP" "$INSTALL_PATH"
    xattr -cr "$INSTALL_PATH" 2>/dev/null || true

    if [ -x "$LSREGISTER" ]; then
        "$LSREGISTER" -f "$INSTALL_PATH"
    fi

    # Build drag-to-Applications DMG and ZIP release assets.
    STAGE="build/dmg-stage"
    rm -rf "$STAGE" "$DMG_PATH" "$ZIP_PATH"
    mkdir -p "$STAGE"
    cp -R "$INSTALL_PATH" "$STAGE/${APP_NAME}.app"
    ln -s /Applications "$STAGE/Applications"
    hdiutil create -volname "$APP_NAME" -srcfolder "$STAGE" -ov -format UDZO "$DMG_PATH"
    rm -rf "$STAGE"
    ditto -c -k --sequesterRsrc --keepParent "$INSTALL_PATH" "$ZIP_PATH"

    codesign --verify --deep --strict --verbose=2 "$INSTALL_PATH"
    echo "Installed $INSTALL_PATH"
    echo "Created $DMG_PATH and $ZIP_PATH"
fi
