#!/usr/bin/env bash
set -euo pipefail

APP_NAME="Fruit Focus"
PKG_NAME="fruit-focus"
BINARY_NAME="fruit_focus"
APP_ID="com.example.fruit_focus"
RAW_VERSION="${GITHUB_REF_NAME:-1.0.0}"
VERSION="${RAW_VERSION#v}"
VERSION="${VERSION%%+*}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUNDLE_DIR="$ROOT_DIR/build/linux/x64/release/bundle"
DIST_DIR="$ROOT_DIR/dist"
STAGING_DIR="$ROOT_DIR/build/release_staging"
LINUX_ASSETS_DIR="$ROOT_DIR/linux/assets"

echo "==> Building Flutter Linux release ($VERSION)..."
cd "$ROOT_DIR"
flutter build linux --release

if [[ ! -f "$BUNDLE_DIR/$BINARY_NAME" ]]; then
  echo "Error: Release binary not found at $BUNDLE_DIR/$BINARY_NAME" >&2
  exit 1
fi

rm -rf "$DIST_DIR" "$STAGING_DIR"
mkdir -p "$DIST_DIR" "$STAGING_DIR"

DESKTOP_FILE="$STAGING_DIR/$PKG_NAME.desktop"
cat > "$DESKTOP_FILE" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$APP_NAME
Comment=Transparent floating Pomodoro timer for Linux Desktop
Exec=/opt/$PKG_NAME/$BINARY_NAME
Icon=$PKG_NAME
StartupWMClass=$APP_ID
Categories=Utility;Office;
Terminal=false
EOF

# ---------------------------------------------------------------------------
# 1. .tar.gz
# ---------------------------------------------------------------------------
echo "==> Packaging .tar.gz..."
TAR_STAGING="$STAGING_DIR/tar/$PKG_NAME-$VERSION"
mkdir -p "$TAR_STAGING"
cp -a "$BUNDLE_DIR/." "$TAR_STAGING/"
cp "$LINUX_ASSETS_DIR/fruit-focus-256.png" "$TAR_STAGING/$PKG_NAME.png"
tar -czf "$DIST_DIR/$PKG_NAME-linux-x86_64.tar.gz" -C "$STAGING_DIR/tar" "$PKG_NAME-$VERSION"

# ---------------------------------------------------------------------------
# 2. .deb
# ---------------------------------------------------------------------------
echo "==> Packaging .deb..."
DEB_DIR="$STAGING_DIR/deb"
mkdir -p "$DEB_DIR/DEBIAN" \
  "$DEB_DIR/opt/$PKG_NAME" \
  "$DEB_DIR/usr/local/bin" \
  "$DEB_DIR/usr/share/applications" \
  "$DEB_DIR/usr/share/pixmaps" \
  "$DEB_DIR/usr/share/icons/hicolor/64x64/apps" \
  "$DEB_DIR/usr/share/icons/hicolor/128x128/apps" \
  "$DEB_DIR/usr/share/icons/hicolor/256x256/apps" \
  "$DEB_DIR/usr/share/icons/hicolor/512x512/apps"

cp -a "$BUNDLE_DIR/." "$DEB_DIR/opt/$PKG_NAME/"
ln -sf "/opt/$PKG_NAME/$BINARY_NAME" "$DEB_DIR/usr/local/bin/$PKG_NAME"
cp "$DESKTOP_FILE" "$DEB_DIR/usr/share/applications/$PKG_NAME.desktop"

# Install all unified PNG icon sizes
cp "$LINUX_ASSETS_DIR/fruit-focus-64.png" "$DEB_DIR/usr/share/icons/hicolor/64x64/apps/$PKG_NAME.png"
cp "$LINUX_ASSETS_DIR/fruit-focus-128.png" "$DEB_DIR/usr/share/icons/hicolor/128x128/apps/$PKG_NAME.png"
cp "$LINUX_ASSETS_DIR/fruit-focus-256.png" "$DEB_DIR/usr/share/icons/hicolor/256x256/apps/$PKG_NAME.png"
cp "$LINUX_ASSETS_DIR/fruit-focus-512.png" "$DEB_DIR/usr/share/icons/hicolor/512x512/apps/$PKG_NAME.png"
cp "$LINUX_ASSETS_DIR/fruit-focus-256.png" "$DEB_DIR/usr/share/pixmaps/$PKG_NAME.png"
cp "$LINUX_ASSETS_DIR/fruit-focus-256.png" "$DEB_DIR/opt/$PKG_NAME/$PKG_NAME.png"

cat > "$DEB_DIR/DEBIAN/control" << EOF
Package: $PKG_NAME
Version: $VERSION
Section: utils
Priority: optional
Architecture: amd64
Depends: libgtk-3-0, libnotify-bin
Maintainer: Fruit Focus Contributors
Description: Transparent floating Pomodoro timer for Linux Desktop
 Fruit Focus is a 100% local Pomodoro timer for Linux Desktop.
EOF

dpkg-deb --build --root-owner-group "$DEB_DIR" "$DIST_DIR/${PKG_NAME}-amd64.deb"

# ---------------------------------------------------------------------------
# 3. .AppImage
# ---------------------------------------------------------------------------
echo "==> Packaging .AppImage..."
APPDIR="$STAGING_DIR/AppDir"
mkdir -p "$APPDIR/usr/bin" \
  "$APPDIR/usr/share/icons/hicolor/64x64/apps" \
  "$APPDIR/usr/share/icons/hicolor/128x128/apps" \
  "$APPDIR/usr/share/icons/hicolor/256x256/apps" \
  "$APPDIR/usr/share/icons/hicolor/512x512/apps"

cp -a "$BUNDLE_DIR/." "$APPDIR/usr/bin/"
cp "$LINUX_ASSETS_DIR/fruit-focus-256.png" "$APPDIR/usr/bin/$PKG_NAME.png"
cp "$LINUX_ASSETS_DIR/fruit-focus-256.png" "$APPDIR/$PKG_NAME.png"
cp "$LINUX_ASSETS_DIR/fruit-focus-256.png" "$APPDIR/.DirIcon"
cp "$LINUX_ASSETS_DIR/fruit-focus-64.png" "$APPDIR/usr/share/icons/hicolor/64x64/apps/$PKG_NAME.png"
cp "$LINUX_ASSETS_DIR/fruit-focus-128.png" "$APPDIR/usr/share/icons/hicolor/128x128/apps/$PKG_NAME.png"
cp "$LINUX_ASSETS_DIR/fruit-focus-256.png" "$APPDIR/usr/share/icons/hicolor/256x256/apps/$PKG_NAME.png"
cp "$LINUX_ASSETS_DIR/fruit-focus-512.png" "$APPDIR/usr/share/icons/hicolor/512x512/apps/$PKG_NAME.png"

cat > "$APPDIR/$PKG_NAME.desktop" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$APP_NAME
Exec=$BINARY_NAME
Icon=$PKG_NAME
StartupWMClass=$APP_ID
Categories=Utility;Office;
Terminal=false
EOF

cat > "$APPDIR/AppRun" << EOF
#!/usr/bin/env bash
HERE="\$(dirname "\$(readlink -f "\${0}")")"
exec "\$HERE/usr/bin/$BINARY_NAME" "\$@"
EOF
chmod +x "$APPDIR/AppRun"

APPIMAGETOOL="$STAGING_DIR/appimagetool-x86_64.AppImage"
wget -q -O "$APPIMAGETOOL" \
  "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage"
chmod +x "$APPIMAGETOOL"

export APPIMAGE_EXTRACT_AND_RUN=1
ARCH=x86_64 "$APPIMAGETOOL" --appimage-extract-and-run \
  "$APPDIR" "$DIST_DIR/FruitFocus-x86_64.AppImage"

echo "==> Done! Generated packages in $DIST_DIR:"
ls -lh "$DIST_DIR"
