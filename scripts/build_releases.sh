#!/usr/bin/env bash
set -euo pipefail

APP_NAME="Fruit Focus"
PKG_NAME="fruit-focus"
BINARY_NAME="pomodoro_tomate"
RAW_VERSION="${GITHUB_REF_NAME:-1.0.0}"
VERSION="${RAW_VERSION#v}"
# Strip build metadata (+1) if reading from pubspec-style version
VERSION="${VERSION%%+*}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUNDLE_DIR="$ROOT_DIR/build/linux/x64/release/bundle"
DIST_DIR="$ROOT_DIR/dist"
STAGING_DIR="$ROOT_DIR/build/release_staging"

echo "==> Building Flutter Linux release ($VERSION)..."
cd "$ROOT_DIR"
flutter build linux --release

if [[ ! -f "$BUNDLE_DIR/$BINARY_NAME" ]]; then
  echo "Error: Release binary not found at $BUNDLE_DIR/$BINARY_NAME" >&2
  exit 1
fi

rm -rf "$DIST_DIR" "$STAGING_DIR"
mkdir -p "$DIST_DIR" "$STAGING_DIR"

# Generate a clean vector icon for desktop/AppImage integration
ICON_FILE="$STAGING_DIR/$PKG_NAME.svg"
cat > "$ICON_FILE" << 'EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128">
  <circle cx="64" cy="64" r="58" fill="#8E0000" stroke="#FFCA28" stroke-width="6"/>
  <circle cx="64" cy="64" r="48" fill="#E53935"/>
  <circle cx="64" cy="64" r="14" fill="#FF8A80"/>
</svg>
EOF

DESKTOP_FILE="$STAGING_DIR/$PKG_NAME.desktop"
cat > "$DESKTOP_FILE" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$APP_NAME
Comment=Timer Pomodoro desktop com widget flutuante transparente
Exec=/opt/$PKG_NAME/$BINARY_NAME
Icon=$PKG_NAME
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
  "$DEB_DIR/usr/share/icons/hicolor/scalable/apps"

cp -a "$BUNDLE_DIR/." "$DEB_DIR/opt/$PKG_NAME/"
ln -sf "/opt/$PKG_NAME/$BINARY_NAME" "$DEB_DIR/usr/local/bin/$PKG_NAME"
cp "$DESKTOP_FILE" "$DEB_DIR/usr/share/applications/$PKG_NAME.desktop"
cp "$ICON_FILE" "$DEB_DIR/usr/share/icons/hicolor/scalable/apps/$PKG_NAME.svg"

cat > "$DEB_DIR/DEBIAN/control" << EOF
Package: $PKG_NAME
Version: $VERSION
Section: utils
Priority: optional
Architecture: amd64
Depends: libgtk-3-0, libnotify-bin
Maintainer: Fruit Focus Contributors
Description: Timer Pomodoro desktop com widget flutuante transparente
 Fruit Focus e um timer Pomodoro 100% local para Linux Desktop.
EOF

dpkg-deb --build --root-owner-group "$DEB_DIR" "$DIST_DIR/${PKG_NAME}-amd64.deb"

# ---------------------------------------------------------------------------
# 3. .AppImage
# ---------------------------------------------------------------------------
echo "==> Packaging .AppImage..."
APPDIR="$STAGING_DIR/AppDir"
mkdir -p "$APPDIR/usr/bin" \
  "$APPDIR/usr/share/icons/hicolor/scalable/apps"

cp -a "$BUNDLE_DIR/." "$APPDIR/usr/bin/"
cp "$ICON_FILE" "$APPDIR/$PKG_NAME.svg"
cp "$ICON_FILE" "$APPDIR/.DirIcon"
cp "$ICON_FILE" "$APPDIR/usr/share/icons/hicolor/scalable/apps/$PKG_NAME.svg"

cat > "$APPDIR/$PKG_NAME.desktop" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$APP_NAME
Exec=$BINARY_NAME
Icon=$PKG_NAME
Categories=Utility;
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
