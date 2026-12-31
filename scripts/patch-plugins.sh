#!/usr/bin/env bash
# Apply the patches in patches/ to the pub-cache copies of the plugins this
# project resolves. Run after `dart pub get` and before building for Android or
# iOS. Idempotent.
#
# `dart pub get`, not `flutter pub get`: until the *_ios_spm patches are in, the
# latter finds plugins that have no Swift package and brings ios/Podfile back.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PACKAGE_CONFIG="$ROOT/.dart_tool/package_config.json"

# <plugin> <version the patch was made for> <patch file>
PATCHES="
easy_video_editor 0.1.7 easy_video_editor_ios_crop.patch
flutter_compass 0.8.1 flutter_compass_ios_spm.patch
media_kit_video 2.0.1 media_kit_video_ios_spm.patch
video_thumbnail 0.5.6 video_thumbnail_android_agp9.patch
video_thumbnail 0.5.6 video_thumbnail_ios_spm.patch
"

if [[ ! -f "$PACKAGE_CONFIG" ]]; then
  echo "[patch-plugins] ERROR: $PACKAGE_CONFIG not found. Run 'dart pub get' first."
  exit 1
fi

failed=0
while read -r plugin version patch_file; do
  [[ -n "$plugin" ]] || continue

  dir="$(sed -n "s|.*\"rootUri\": *\"file://\(.*/$plugin-[0-9][^\"/]*\)/*\".*|\1|p" "$PACKAGE_CONFIG" | head -1)"
  if [[ ! -d "$dir" ]]; then
    echo "[patch-plugins] ERROR: $plugin not found in the pub cache. Run 'dart pub get' first."
    failed=1
    continue
  fi

  # A patch that reverses cleanly is already in place.
  if patch -p1 -R -f -s --dry-run -d "$dir" < "$ROOT/patches/$patch_file" >/dev/null 2>&1; then
    echo "[patch-plugins] already applied: $patch_file"
  elif patch -p1 -N -f -s --dry-run -d "$dir" < "$ROOT/patches/$patch_file" >/dev/null 2>&1; then
    patch -p1 -N -f -s -d "$dir" < "$ROOT/patches/$patch_file"
    echo "[patch-plugins] applied: $patch_file"
  else
    echo "[patch-plugins] ERROR: $patch_file was made for $plugin $version and does not apply to $dir"
    failed=1
  fi
done <<< "$PATCHES"

exit "$failed"
