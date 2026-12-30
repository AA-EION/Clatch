#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Package dist/Clatch.app into a drag-to-install disk image.
#
#   ./scripts/make-dmg.sh                 # → dist/Clatch-<version>.dmg
#   ./scripts/make-dmg.sh --layout        # → dist/layout.dmg
#
# --layout stops at the writable image with the install window already laid
# out. firmar.yml builds it without secrets; its signing job, which must not
# run project scripts, only replaces the app inside with the signed one and
# compresses the image. Here a failed layout is an error, not a warning.
#
# Environment:
#   SIGN_IDENTITY       Developer ID Application identity, to sign the DMG of
#                       your own builds (sign the app first: build-app.sh).
#   CLATCH_DMG_PLAIN    1 skips the Finder layout.
#
# Nothing is notarized here: releases go through .github/workflows/firmar.yml.
set -euo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="${REPO_ROOT}/dist"
APP="${DIST_DIR}/Clatch.app"
SIGN_IDENTITY="${SIGN_IDENTITY:-}"
LAYOUT_ONLY=0
[[ "${1:-}" == "--layout" ]] && LAYOUT_ONLY=1

log() { printf '\033[32m==>\033[0m %s\n' "$1"; }
die() { printf '\033[31merror:\033[0m %s\n' "$1" >&2; exit 1; }

[[ -d "${APP}" ]] || die "${APP} not found; run scripts/build-app.sh first"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${APP}/Contents/Info.plist")"
DMG="${DIST_DIR}/Clatch-${VERSION}.dmg"

# ★ Install window layout ★
#
# Finder itself lays the window out (background, icon positions, window size,
# no toolbar) through AppleScript on a temporary read-write image, the way
# create-dmg and most hand-made DMGs do it. The .DS_Store is then written by
# the same Finder that will read it.
#
# We used dmgbuild, which writes .DS_Store directly, before: its background
# picture does not show on macOS 15 or 26 (CI screenshots: layout applied,
# background blank), while the Finder-written one does. The dmg-look CI job
# screenshots every build so a regression is visible.
#
# Needs a logged-in GUI session (Finder); GitHub's macOS runners have one.
# The first local run asks once to let Terminal control Finder. Without
# Finder (e.g. over plain SSH) the DMG is still built, with a default window.
VOLNAME="Clatch ${VERSION}"
BG_DIR="${REPO_ROOT}/scripts/dmg"

log "Creating ${DMG}"
rm -f "${DMG}"
work="$(mktemp -d)"
mnt=""
cleanup() {
  [[ -n "${mnt}" && -d "${mnt}" ]] && hdiutil detach -force "${mnt}" >/dev/null 2>&1 || true
  rm -rf "${work}"
}
trap cleanup EXIT

stage="${work}/stage"
mkdir -p "${stage}/.background"
ditto "${APP}" "${stage}/Clatch.app"
ln -s /Applications "${stage}/Applications"
# One TIFF holding the 1x and 2x pictures, so Retina screens get the sharp one.
tiffutil -cathidpicheck "${BG_DIR}/background.png" "${BG_DIR}/background@2x.png" \
  -out "${stage}/.background/background.tiff" >/dev/null

if hdiutil info | grep -q "/Volumes/${VOLNAME}\$"; then
  die "a volume named '${VOLNAME}' is already mounted; eject it first"
fi
rw="${work}/rw.dmg"
hdiutil create -quiet -srcfolder "${stage}" -volname "${VOLNAME}" -fs HFS+ \
  -format UDRW -size 64m "${rw}"
mnt="$(hdiutil attach -readwrite -noverify -noautoopen "${rw}" \
  | awk -F'\t' '/\/Volumes\// {print $NF}')"
[[ "${mnt}" == "/Volumes/${VOLNAME}" ]] || die "unexpected mount point: ${mnt}"

# Custom volume icon. Copied onto the mounted volume rather than staged:
# `hdiutil create -srcfolder` leaves .VolumeIcon.icns out of the image (the
# built image had no icon file at all). The file alone is not enough; the volume root also needs the
# "has custom icon" Finder flag (kHasCustomIcon, 0x0400 in the Finder flags at
# byte 8 of FinderInfo). Written directly because SetFile is no longer on the
# PATH of current Xcode installs.
set_volume_icon() {
  cp "${APP}/Contents/Resources/AppIcon.icns" "${mnt}/.VolumeIcon.icns"
  xattr -wx com.apple.FinderInfo \
    "0000000000000000040000000000000000000000000000000000000000000000" "${mnt}"
}
set_volume_icon
[[ -f "${mnt}/.VolumeIcon.icns" ]] || die "could not copy the volume icon"

# Centres match the wells drawn in scripts/dmg/background.svg (660 × 400).
if [[ "${CLATCH_DMG_PLAIN:-0}" != "1" ]] && osascript <<APPLESCRIPT
tell application "Finder"
  tell disk "${VOLNAME}"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set bounds of container window to {200, 140, 860, 540}
    set opts to icon view options of container window
    set arrangement of opts to not arranged
    set icon size of opts to 128
    set text size of opts to 13
    set background picture of opts to file ".background:background.tiff"
    set position of item "Clatch.app" of container window to {170, 190}
    set position of item "Applications" of container window to {490, 190}
    update without registering applications
    delay 2
    close
  end tell
end tell
APPLESCRIPT
then
  log "Install window laid out by Finder"
else
  [[ "${LAYOUT_ONLY}" == "0" ]] || die "Finder could not lay out the install window"
  [[ "${CLATCH_DMG_PLAIN:-0}" == "1" ]] \
    || echo "::warning::Finder layout failed (no GUI session or no Automation permission); building a DMG with a default window"
fi

# Let Finder finish writing .DS_Store, then drop what macOS added on mount.
sync
sleep 2
rm -rf "${mnt}/.fseventsd" "${mnt}/.Trashes"
# The icon file did not survive to the finished image even though the copy
# above succeeded, and Finder may rewrite the root's FinderInfo while laying
# out: put both back after Finder is done, right before detaching.
[[ -f "${mnt}/.VolumeIcon.icns" ]] || log "Volume icon was removed during layout; copying it again"
set_volume_icon
ls -la "${mnt}"
hdiutil detach -quiet "${mnt}" || { sleep 3; hdiutil detach -quiet -force "${mnt}"; }
mnt=""
if [[ "${LAYOUT_ONLY}" == "1" ]]; then
  mv -f "${rw}" "${DIST_DIR}/layout.dmg"
  log "Done: ${DIST_DIR}/layout.dmg"
  exit 0
fi
hdiutil convert -quiet "${rw}" -format UDZO -imagekey zlib-level=9 -o "${DMG}"

# Check the finished image, since the icon has gone missing here before.
check="$(hdiutil attach -readonly -nobrowse -noverify -noautoopen -mountrandom "${work}" "${DMG}" \
  | awk -F'\t' '/Apple_HFS/ {print $NF}' | sed 's/[[:space:]]*$//')"
if [[ -n "${check}" && -f "${check}/.VolumeIcon.icns" ]]; then
  log "Volume icon present in the finished image"
else
  echo "::warning::the finished DMG has no .VolumeIcon.icns (mounted at '${check}')"
  [[ -n "${check}" ]] && ls -la "${check}"
fi
[[ -n "${check}" ]] && hdiutil detach -quiet "${check}"

if [[ -n "${SIGN_IDENTITY}" ]]; then
  codesign --force --sign "${SIGN_IDENTITY}" --timestamp "${DMG}"
fi
shasum -a 256 "${DMG}"
log "Done: ${DMG}"
