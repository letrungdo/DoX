#!/usr/bin/env bash
# Apply the AGP 9 fix to the pub-cache copy of video_thumbnail (pulled in by
# video_editor). Upstream's android/build.gradle pins AGP 4.1.0 and jcenter(),
# which fails under AGP 9; there is no newer release than 0.5.6.
# Idempotent. Run after `flutter pub get`, before building Android.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PATCH_FILE="$ROOT/patches/video_thumbnail_android_agp9.patch"
CACHE="${PUB_CACHE:-$HOME/.pub-cache}"

found=0
for pkg in "$CACHE"/hosted/*/video_thumbnail-*; do
  [[ -d "$pkg" ]] || continue
  found=1
  if grep -q "classpath 'com.android.tools.build" "$pkg/android/build.gradle"; then
    echo "[patch-vt] patching: $pkg"
    patch -p1 -d "$pkg" < "$PATCH_FILE"
  else
    echo "[patch-vt] already patched: $pkg"
  fi
done

if [[ $found -eq 0 ]]; then
  echo "[patch-vt] ERROR: video_thumbnail not found in cache. Run 'flutter pub get' first."
  exit 1
fi
