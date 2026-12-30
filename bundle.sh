#!/usr/bin/env zsh
set -e

APP_NAME="WhatsApp Desk"
VERSION="1.0"
APP_DIR="dist/${APP_NAME}.app"
STAGING_DIR="dist/dmg_staging"
ICONSET_DIR="dist/icon.iconset"
ICNS_PATH="dist/icon.icns"
DMG_PATH="dist/WhatsApp-Desk-${VERSION}.dmg"

if [ ! -d "node_modules/electron/dist/Electron.app" ]; then
  echo "Electron not found. Run 'npm install' first."
  exit 1
fi

echo "Creating ${APP_NAME}.app..."
rm -rf "$APP_DIR" "$STAGING_DIR" "$ICONSET_DIR" "$ICNS_PATH" "$DMG_PATH"
mkdir -p dist
cp -R "node_modules/electron/dist/Electron.app" "$APP_DIR"

# Remove default Electron demo app and install WhatsApp Desk source.
rm -f "${APP_DIR}/Contents/Resources/default_app.asar"
mkdir -p "${APP_DIR}/Contents/Resources/app"
cp package.json main.js "${APP_DIR}/Contents/Resources/app/"

# Update Info.plist metadata & macOS permission descriptions.
PLIST="${APP_DIR}/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleName ${APP_NAME}" "$PLIST"
/usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName ${APP_NAME}" "$PLIST"
/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier com.evans.whatsappdesk" "$PLIST"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString ${VERSION}" "$PLIST"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion ${VERSION}" "$PLIST"
/usr/libexec/PlistBuddy -c "Add :NSMicrophoneUsageDescription string 'WhatsApp Desk needs microphone access to record voice notes.'" "$PLIST" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :NSCameraUsageDescription string 'WhatsApp Desk needs camera access for photos and video.'" "$PLIST" 2>/dev/null || true

# Build native macOS .icns from icon.png if present.
if [ -f "icon.png" ]; then
  echo "Generating macOS app icon from icon.png..."
  cp icon.png "${APP_DIR}/Contents/Resources/app/icon.png"

  mkdir -p "$ICONSET_DIR"
  sips -s format png -z 16 16     icon.png --out "${ICONSET_DIR}/icon_16x16.png"      >/dev/null
  sips -s format png -z 32 32     icon.png --out "${ICONSET_DIR}/icon_16x16@2x.png"   >/dev/null
  sips -s format png -z 32 32     icon.png --out "${ICONSET_DIR}/icon_32x32.png"      >/dev/null
  sips -s format png -z 64 64     icon.png --out "${ICONSET_DIR}/icon_32x32@2x.png"   >/dev/null
  sips -s format png -z 128 128   icon.png --out "${ICONSET_DIR}/icon_128x128.png"    >/dev/null
  sips -s format png -z 256 256   icon.png --out "${ICONSET_DIR}/icon_128x128@2x.png" >/dev/null
  sips -s format png -z 256 256   icon.png --out "${ICONSET_DIR}/icon_256x256.png"    >/dev/null
  sips -s format png -z 512 512   icon.png --out "${ICONSET_DIR}/icon_256x256@2x.png" >/dev/null
  sips -s format png -z 512 512   icon.png --out "${ICONSET_DIR}/icon_512x512.png"    >/dev/null
  sips -s format png -z 1024 1024 icon.png --out "${ICONSET_DIR}/icon_512x512@2x.png" >/dev/null

  iconutil -c icns "$ICONSET_DIR" -o "$ICNS_PATH"
  rm -rf "$ICONSET_DIR"

  rm -f "${APP_DIR}/Contents/Resources/electron.icns"
  cp "$ICNS_PATH" "${APP_DIR}/Contents/Resources/icon.icns"
  /usr/libexec/PlistBuddy -c "Set :CFBundleIconFile icon.icns" "$PLIST"
  rm -f "$ICNS_PATH"
else
  echo "Warning: icon.png not found in project root. Using default Electron icon."
fi

# Refresh bundle timestamp so Finder picks up the new icon immediately.
touch "$APP_DIR"

# Ad-hoc local sign so macOS remembers mic/notification permissions cleanly.
codesign --force --deep --sign - "$APP_DIR" 2>/dev/null || true

echo "Packaging ${DMG_PATH}..."
mkdir -p "$STAGING_DIR"
cp -R "$APP_DIR" "$STAGING_DIR/"
ln -s /Applications "${STAGING_DIR}/Applications"

hdiutil create \
  -volname "${APP_NAME}" \
  -srcfolder "$STAGING_DIR" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

rm -rf "$STAGING_DIR"

echo ""
echo "Done! Built:"
ls -lh "$DMG_PATH"
echo "Test app: open \"${APP_DIR}\""
echo "Open folder: open dist"