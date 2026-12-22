#!/bin/bash
# Builds dist/GenomeCraft-<version>.dmg on macOS.
# The .app is standalone (Python + Qt bundled). On first launch it downloads and
# manages its own copy of the bioinformatics tools; nothing else is needed.
#
# Usage (in Terminal, from this folder):   bash build_dmg.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE"
VERSION="$(grep -E '^APP_VERSION' genomecraft/pipeline.py | sed -E 's/.*"(.*)".*/\1/')"
say() { printf "\n\033[1;34m==> %s\033[0m\n" "$*"; }

[ "$(uname)" = "Darwin" ] || { echo "This must be run on macOS."; exit 1; }

# ---------------------------------------------------------------- build environment
if ! command -v conda >/dev/null 2>&1; then
  for c in ~/miniforge3 ~/mambaforge ~/miniconda3 ~/anaconda3 ~/opt/miniconda3 /opt/homebrew/Caskroom/miniforge/base ~/.genomepipe-build/miniforge3; do
    if [ -f "$c/etc/profile.d/conda.sh" ]; then source "$c/etc/profile.d/conda.sh"; break; fi
  done
fi
if ! command -v conda >/dev/null 2>&1; then
  # No conda: download a private Miniforge used only for building (does not change your shell setup).
  BUILDCONDA="$HOME/.genomecraft-build/miniforge3"
  if [ ! -f "$BUILDCONDA/etc/profile.d/conda.sh" ]; then
    say "Downloading Miniforge (one time, about 100 MB) for building"
    mkdir -p "$HOME/.genomecraft-build"
    INSTALLER="$HOME/.genomecraft-build/miniforge.sh"
    curl -fL --retry 3 -o "$INSTALLER" \
      "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-MacOSX-$(uname -m).sh"
    bash "$INSTALLER" -b -p "$BUILDCONDA"
    rm -f "$INSTALLER"
  fi
  source "$BUILDCONDA/etc/profile.d/conda.sh"
fi
eval "$(conda shell.bash hook)"

if ! conda env list | awk '{print $1}' | grep -qx genomecraft-gui; then
  say "Creating the genomecraft-gui environment"
  conda env create -f env/gui.yml
fi
conda activate genomecraft-gui
python -m pip install --quiet --upgrade pyinstaller

BUILD="$HERE/build"
rm -rf "$BUILD"
mkdir -p "$BUILD" "$HERE/dist"

# ---------------------------------------------------------------- icon
say "Drawing the app icon"
python tools/make_icon.py "$BUILD/GenomeCraft.iconset" >/dev/null
iconutil -c icns "$BUILD/GenomeCraft.iconset" -o "$BUILD/GenomeCraft.icns"

# ---------------------------------------------------------------- app
say "Building GenomeCraft.app (takes a minute or two)"
pyinstaller --noconfirm --clean --log-level WARN \
  --windowed --name GenomeCraft \
  --icon "$BUILD/GenomeCraft.icns" \
  --osx-bundle-identifier local.genomecraft \
  --exclude-module tkinter \
  --distpath "$BUILD/dist" --workpath "$BUILD/work" --specpath "$BUILD" \
  genomecraft_app.py

APP="$BUILD/dist/GenomeCraft.app"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$APP/Contents/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :NSHighResolutionCapable bool true" "$APP/Contents/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :NSHumanReadableCopyright string 'Developed by Sahadat Hossan · sahadathossn007@gmail.com'" "$APP/Contents/Info.plist" 2>/dev/null || true
# ad-hoc signature (required for apps to launch on Apple Silicon)
codesign --force --deep --sign - "$APP"

# ---------------------------------------------------------------- dmg contents
say "Packing the disk image"
STAGE="$BUILD/dmg"
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
cat > "$STAGE/READ ME FIRST.txt" <<EOF
GenomeCraft $VERSION

1. Drag GenomeCraft into the Applications folder.
2. Open GenomeCraft. The first time, it offers to download its analysis tools
   (FastQC, Trimmomatic, SPAdes, QUAST, Bakta, MultiQC): click Yes.
   This needs internet, about 5-6 GB of disk space and 10-30 minutes.
   Nothing else has to be installed.
3. In Annotation, click "Download database..." for the Bakta database.

Updates: Tools & updates -> Check for updates / Update all.

If macOS says the app "cannot be opened": right-click it, choose Open,
then Open again (needed once, because the app is not notarized).

Developed by Sahadat Hossan
Found this useful? Please consider listing me as an author, or
acknowledging the work, in anything you publish.
Queries & donations: sahadathossn007@gmail.com
EOF

# Installer window: background picture with an arrow, app on the left, Applications on the right.
mkdir -p "$STAGE/.background"
python tools/make_dmg_background.py "$BUILD/bg" >/dev/null
# one TIFF holding both resolutions, so the background is sharp on Retina screens
tiffutil -cathidpicheck "$BUILD/bg/background.png" "$BUILD/bg/background@2x.png" \
  -out "$STAGE/.background/background.tiff" >/dev/null 2>&1 \
  || cp "$BUILD/bg/background.png" "$STAGE/.background/background.tiff"
cp "$BUILD/GenomeCraft.icns" "$STAGE/.VolumeIcon.icns"   # disk icon shown on the desktop / in Finder

VOLNAME="GenomeCraft"
DMG="$HERE/dist/GenomeCraft-$VERSION.dmg"
RW="$BUILD/rw.dmg"
rm -f "$DMG" "$RW"
# detach any earlier copy that is still mounted, so Finder addresses the right disk
for v in /Volumes/"$VOLNAME"*; do [ -d "$v" ] && hdiutil detach "$v" -force >/dev/null 2>&1 || true; done

SIZE_MB=$(( $(du -sm "$STAGE" | cut -f1) + 40 ))
hdiutil create -volname "$VOLNAME" -srcfolder "$STAGE" -fs HFS+ -format UDRW -size "${SIZE_MB}m" "$RW" >/dev/null
MOUNT_DIR=$(hdiutil attach -readwrite -noverify -noautoopen "$RW" | grep -E '/Volumes/' | sed -E 's#.*(/Volumes/.*)$#\1#' | tail -1)
DISK_NAME="$(basename "$MOUNT_DIR")"
# custom disk icon (needs the Xcode command line tools' SetFile; skipped if missing)
command -v SetFile >/dev/null 2>&1 && SetFile -a C "$MOUNT_DIR" || true

say "Arranging the installer window (macOS may ask to let Terminal control Finder: click OK)"
if ! osascript <<APPLESCRIPT
tell application "Finder"
  tell disk "$DISK_NAME"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set the bounds of container window to {200, 120, 860, 638}
    set viewOptions to the icon view options of container window
    set arrangement of viewOptions to not arranged
    set icon size of viewOptions to 96
    set text size of viewOptions to 13
    set background picture of viewOptions to file ".background:background.tiff"
    set position of item "GenomeCraft.app" of container window to {170, 215}
    set position of item "Applications" of container window to {490, 215}
    set position of item "READ ME FIRST.txt" of container window to {330, 365}
    close
    open
    update without registering applications
    delay 2
    close
  end tell
end tell
APPLESCRIPT
then
  echo "  Could not arrange the window (Finder automation was not allowed)."
  echo "  The installer still works; it just opens as a plain window."
  echo "  To fix: System Settings → Privacy & Security → Automation → Terminal → turn on Finder, then build again."
fi
chmod -Rf go-w "$MOUNT_DIR" 2>/dev/null || true
sync
hdiutil detach "$MOUNT_DIR" >/dev/null || hdiutil detach "$MOUNT_DIR" -force >/dev/null
hdiutil convert "$RW" -format UDZO -imagekey zlib-level=9 -o "$DMG" >/dev/null
rm -f "$RW"

say "Done: $DMG"
du -h "$DMG" | awk '{print "Size: " $1}'
open -R "$DMG"
