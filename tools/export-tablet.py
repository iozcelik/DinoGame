"""Build a single ARM32 + ARM64 Android APK for the tablet release."""

import os
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory


def export(godot, mode, output):
    if mode not in ("release", "debug"):
        raise SystemExit("Expected debug or release")
    # Godot 4.7.2 hardcodes 'auto' in the base Gradle template. Change it
    # just for this export, leaving the other presets and customizations intact.
    manifest = Path("android/build/src/main/AndroidManifest.xml")
    if not manifest.is_file():
        raise SystemExit("Run tools/build-android.sh to install the Android template first")
    original = manifest.read_bytes()
    auto = b'android:installLocation="auto"'
    internal = b'android:installLocation="internalOnly"'
    if original.count(auto) + original.count(internal) != 1:
        raise SystemExit("Unexpected Android template install location")
    scoped = original.replace(auto, internal)
    output.parent.mkdir(exist_ok=True, parents=True)
    with TemporaryDirectory(dir=output.parent) as scratch:
        apk = Path(scratch) / output.name
        try:
            manifest.write_bytes(scoped)
            subprocess.run(
                [godot, "--headless", f"--export-{mode}", "Android Tablet", apk],
                check=True,
            )
        finally:
            manifest.write_bytes(original)

        if mode == "release":
            # Explicitly request all three schemes using the same release key.
            # The signing password never appears in the command line.
            password = "env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD"
            subprocess.run([
                "apksigner", "sign",
                "--ks", os.environ["GODOT_ANDROID_KEYSTORE_RELEASE_PATH"],
                "--ks-key-alias", os.environ["GODOT_ANDROID_KEYSTORE_RELEASE_USER"],
                "--ks-pass", password, "--key-pass", password,
                "--v1-signing-enabled", "true", "--v1-signer-name", "DINO",
                "--v2-signing-enabled", "true", "--v3-signing-enabled", "true",
                "--v4-signing-enabled", "false", apk,
            ], check=True)
        subprocess.run(["apksigner", "verify", apk], check=True)
        apk.replace(output)


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit("Usage: export-tablet.py godot debug|release output.apk")
    export(sys.argv[1], sys.argv[2], Path(sys.argv[3]))
