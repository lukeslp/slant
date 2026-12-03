#!/bin/bash
# Store screenshots of Slant from a simulator: the 6.9" iPhone, the 13" iPad,
# or the iPhone Duo's outer or inner screen.
#
#   scripts/capture-shots.sh <udid> <phone|ipad|outer|inner> <outdir> [path/to/App.app]
#
# Needs a Debug build: the scenes come from the Debug-only `-SlantShot` launch
# argument (StoreShot in ios/App/App/AppDelegate.swift), so no taps are needed.
# A Release build ignores it, and the script refuses its shots.
#
#   phone  6.9" iPhone (17 Pro Max), 1320x2868
#   ipad   13" iPad Pro, 2064x2752
#   outer  folded Duo, `simctl io --display=1`, 1398x2034
#   inner  unfolded Duo (Device Hub), `--display=LCD-1`, 2007x2853 portrait or
#          2853x2007 landscape
#
# Shots: 01-in-progress.png (board 42 half drawn), 02-solved.png (board 41 in
# color), 03-free-draw-dark.png (Free draw, every section filled),
# 04-how-to-play-dark.png. For the Duo's inner screen, launch with
# SLANT_DUO=book or laptop to fake a half-open fold (the simulator cannot fold
# from the command line).
# Each one is refused when it is the wrong size, black, a blank page (the game
# never painted), or the wrong theme for its scene, and when the app did not
# log the scene. Kept shots are flattened to opaque RGB, as App Store Connect
# wants. Build the app with:
#   pnpm install && pnpm cap:sync:ios
#   cd ios/App && xcodebuild -project App.xcodeproj -scheme App -configuration Debug \
#     -destination "id=<udid>" -derivedDataPath /tmp/slant-dd CODE_SIGNING_ALLOWED=NO build
#   # App: /tmp/slant-dd/Build/Products/Debug-iphonesimulator/App.app
#
# Env: SLANT_SCENES (default "progress solved free help"), SLANT_DUO, SLANT_TIMEOUT seconds
# per scene (default 120; a first launch on a busy Mac can take 30 s to paint).
set -uo pipefail

usage() { echo "usage: $0 <udid> <phone|ipad|outer|inner> <outdir> [path/to/App.app]" >&2; exit 2; }
[ $# -ge 3 ] || usage
UDID=$1; SCREEN=$2; OUT=$3; APP=${4:-}
BUNDLE=com.oneimpossiblethingatatime.slant
SCENES=${SLANT_SCENES:-progress solved free help}
DUO_ARGS=(); [ -n "${SLANT_DUO:-}" ] && DUO_ARGS=(-SlantDuo "$SLANT_DUO")
TIMEOUT=${SLANT_TIMEOUT:-120}
case "$SCREEN" in
  phone) DISPLAY_ARG=primary;   SIZES="1320x2868" ;;
  ipad)  DISPLAY_ARG=primary;   SIZES="2064x2752" ;;
  outer) DISPLAY_ARG=1;     SIZES="1398x2034" ;;
  inner) DISPLAY_ARG=LCD-1; SIZES="2007x2853 2853x2007" ;;
  *) usage ;;
esac
command -v magick >/dev/null || { echo "needs ImageMagick 7 (magick)" >&2; exit 1; }
fail() { echo "REFUSED: $*" >&2; exit 1; }

xcrun simctl list devices | grep -q "($UDID) (Booted)" || fail "simulator $UDID is not booted"
if [ "$SCREEN" = inner ]; then
  # Unfolded = LCD-1 active. If devicectl can't tell, the black check below still guards.
  if info=$(xcrun devicectl device info displays --device "$UDID" 2>/dev/null); then
    echo "$info" | awk '/LCD-1/{f=1} f&&/ active:/{print; exit}' | grep -q "active: true" \
      || fail "inner display LCD-1 is not active: unfold the Duo in Device Hub first"
  fi
fi

if [ -n "$APP" ]; then
  id=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/Info.plist" 2>/dev/null)
  [ "$id" = "$BUNDLE" ] || fail "$APP is not $BUNDLE (got '$id')"
  xcrun simctl install "$UDID" "$APP" || fail "install failed"
fi

mkdir -p "$OUT"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/slant-shots.XXXXXX")
trap 'rm -rf "$WORK"' EXIT

shot() { xcrun simctl io "$UDID" screenshot --display="$DISPLAY_ARG" "$1" >/dev/null 2>&1; }
# Size, then mean and spread of the color channels (alpha off: an opaque black
# RGBA frame would otherwise read as mean 0.25).
stats() { magick "$1" -alpha off -format '%w %h %[fx:mean] %[fx:standard_deviation]' info: 2>/dev/null; }
# The hook logs "SlantShot: <scene>" through NSLog; read it back from the unified log.
logged() {
  xcrun simctl spawn "$UDID" log show --start "$1" --style compact \
    --predicate "process == \"App\" AND eventMessage CONTAINS \"SlantShot: $2\"" 2>/dev/null \
    | grep -q "SlantShot: $2"
}

n=0
for scene in $SCENES; do
  n=$((n + 1))
  case "$scene" in
    progress) name=01-in-progress;       want=light ;;
    solved)   name=02-solved;            want=light ;;
    free)     name=03-free-draw-dark;    want=dark ;;
    help)     name=04-how-to-play-dark;  want=dark ;;
    *) fail "unknown scene '$scene' (progress, solved, free, help)" ;;
  esac
  xcrun simctl terminate "$UDID" "$BUNDLE" >/dev/null 2>&1
  start=$(date '+%Y-%m-%d %H:%M:%S')
  xcrun simctl launch "$UDID" "$BUNDLE" -SlantShot "$scene" ${DUO_ARGS[@]+"${DUO_ARGS[@]}"} >/dev/null \
    || fail "launch failed for $scene"
  # Wait until the screen has painted and holds still for two frames.
  prev=""; ok=""; t0=$SECONDS
  while [ $((SECONDS - t0)) -lt "$TIMEOUT" ]; do
    sleep 2
    cur="$WORK/$scene-$((SECONDS)).png"
    shot "$cur" || continue
    read -r w h mean sd <<<"$(stats "$cur")"
    if awk -v s="$sd" 'BEGIN{exit !(s > 0.01)}' && [ -n "$prev" ] \
       && [ "$(magick compare -metric AE "$prev" "$cur" null: 2>&1 | cut -d' ' -f1)" = "0" ]; then
      ok=$cur; break
    fi
    prev=$cur
  done
  logged "$start" "$scene" \
    || fail "$scene: the app never logged 'SlantShot: $scene' (a Release build, or the hook is gone)"
  [ -n "$ok" ] || fail "$scene: no steady, painted screen within ${TIMEOUT}s (last: ${w:-?}x${h:-?} mean ${mean:-?} sd ${sd:-?})"
  read -r w h mean sd <<<"$(stats "$ok")"
  echo " $SIZES " | grep -q " ${w}x${h} " || fail "$scene: ${w}x${h}, expected one of: $SIZES"
  # A dark screen reads about 0.02 or more, a black frame 0.
  awk -v m="$mean" 'BEGIN{exit !(m > 0.005)}' || fail "$scene: black screen (mean $mean)"
  if [ "$want" = dark ]; then
    awk -v m="$mean" 'BEGIN{exit !(m < 0.5)}' || fail "$scene: expected the dark theme, mean $mean"
  else
    awk -v m="$mean" 'BEGIN{exit !(m > 0.5)}' || fail "$scene: expected the light theme, mean $mean"
  fi
  # Opaque 8-bit RGB (color-type 2): ImageMagick would otherwise write a
  # black-and-white frame as grayscale.
  magick "$ok" -background white -alpha remove -alpha off -define png:color-type=2 "$OUT/$name.png" \
    || fail "flatten failed"
  ch=$(magick identify -format '%[channels]' "$OUT/$name.png")
  [ "${ch%% *}" = srgb ] || fail "$scene: expected opaque sRGB after flattening, got '$ch'"
  printf '%s  %sx%s  mean %.3f  sd %.3f  %s\n' "$OUT/$name.png" "$w" "$h" "$mean" "$sd" "$ch"
done
xcrun simctl terminate "$UDID" "$BUNDLE" >/dev/null 2>&1
echo "ok: $n $SCREEN shots in $OUT"
