#!/usr/bin/env bash
# Gradle merges the AndroidX providers and links launcher resources for each variant.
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
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if [[ -d "$sdk/build-tools/36.1.0" ]]; then
    export PATH="$sdk/build-tools/36.1.0:$PATH"
fi
for program in python3 aapt2 apksigner zipalign; do
    command -v "$program" >/dev/null || { echo "Missing build tool: $program" >&2; exit 1; }
done
"$godot_bin" --headless --editor --import
for preset in "Android ARM64" "Android"; do
    name="Dino-Kesif"
    if [[ "$preset" == "Android ARM64" ]]; then name+="-ARM64"; fi
    apk="build/$name$suffix.apk"
    flags=()
    if [[ ! -f android/build/gradlew ]]; then
        flags+=(--install-android-build-template)
    fi
    "$godot_bin" --headless "${flags[@]}" "--export-$mode" "$preset" "$apk"
done
# Export the two phone presets first so Godot has installed its Gradle template.
python3 tools/export-tablet.py "$godot_bin" "$mode" "build/Dino-Tablet$suffix.apk"
python3 tools/verify-android.py "build/Dino-Kesif-ARM64$suffix.apk" \
    "build/Dino-Kesif$suffix.apk" "build/Dino-Tablet$suffix.apk"
