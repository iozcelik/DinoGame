#!/usr/bin/env bash
# Independent Android-only checker for the pinned 0.4.3 tablet release.
set -euo pipefail
cd "$(dirname "$0")/../.."
src=tools/android-check
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
platform="$sdk/platforms/android-36/android.jar"
export PATH="$sdk/build-tools/36.1.0:$PATH"
test -r "$platform" || { echo "Android 36 platform required" >&2; exit 1; }
: "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:?Set the signing key path}"
: "${GODOT_ANDROID_KEYSTORE_RELEASE_USER:?Set the signing key alias}"
: "${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:?Set the signing key password}"
mkdir -p build
tmp="$(mktemp -d build/check.XXXXXXXX)"
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/dex" "$tmp/classes"
javac -encoding UTF-8 --release 8 -Xlint:-options -cp "$platform" \
    -d "$tmp/classes" "$src/Archive.java" "$src/CheckActivity.java"
jar cf "$tmp/code.jar" -C "$tmp/classes" .
d8 --release --min-api 24 --lib "$platform" --output "$tmp/dex" "$tmp/code.jar"
aapt2 compile --dir "$src/res" -o "$tmp/res.zip"
aapt2 link -I "$platform" --manifest "$src/AndroidManifest.xml" -o "$tmp/base.apk" "$tmp/res.zip"
python3 - "$tmp" <<'PY'
from pathlib import Path
from sys import argv
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
base = Path(argv[1])
with ZipFile(base / "base.apk", "a") as apk:
    apk.writestr(ZipInfo("classes.dex"), (base / "dex/classes.dex").read_bytes(), ZIP_DEFLATED)
PY
apk="$tmp/DinoKontrol.apk"
zipalign -P 16 4 "$tmp/base.apk" "$apk"
apksigner sign --ks "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" \
    --ks-key-alias "$GODOT_ANDROID_KEYSTORE_RELEASE_USER" \
    --ks-pass env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD \
    --key-pass env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD \
    --v1-signing-enabled true --v1-signer-name DINO --v4-signing-enabled false "$apk"
zipalign -c -P 16 4 "$apk"
apksigner verify --verbose "$apk"
permissions="$(aapt2 dump permissions "$apk")"
if grep -q "uses-permission" <<<"$permissions"; then
    echo "Diagnostic APK must request no permissions" >&2
    exit 1
fi
mv "$apk" build/DinoKontrol.apk
sha256sum build/DinoKontrol.apk
