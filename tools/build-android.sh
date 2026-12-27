#!/usr/bin/env bash
# Godot's standard Android templates handle APK alignment and signing.
set -euo pipefail
cd "$(dirname "$0")/.."
godot_bin="${GODOT_BIN:-godot}"
mode="${1:-debug}"
case "$mode" in
    debug) suffix="-debug" ;;
    release)
        suffix=""
        : "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:?Set the signing key path outside the source tree}"
        : "${GODOT_ANDROID_KEYSTORE_RELEASE_USER:?Set the signing key alias}"
        : "${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:?Set the signing key password}"
        test -r "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" || { echo "Cannot read keystore" >&2; exit 1; }
        ;;
    *) echo "Usage: $0 [debug|release]" >&2; exit 2 ;;
esac

mkdir -p build
touch build/.gdignore
"$godot_bin" --headless --editor --import
for preset in "Android ARM64" "Android"; do
    name="Dino-Kesif"
    if [[ "$preset" == "Android ARM64" ]]; then name+="-ARM64"; fi
    apk="build/$name$suffix.apk"
    "$godot_bin" --headless "--export-$mode" "$preset" "$apk"
    test -s "$apk"
    if command -v apksigner >/dev/null; then
        apksigner verify "$apk"
    fi
    if command -v sha256sum >/dev/null; then
        sha256sum "$apk"
    fi
done
