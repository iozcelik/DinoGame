"""Export the ARM tablet packages with temporary, variant-specific Android settings."""

import os
import shutil
import subprocess
import sys
from contextlib import contextmanager
from pathlib import Path
from tempfile import TemporaryDirectory


@contextmanager
def launcher(mode, arm64):
    if not arm64:
        yield "Android Tablet"
        return

    # Gradle merges standardRelease/standardDebug after Godot's generated
    # manifest. Never replace a developer's own variant directory.
    template = Path("android/build")
    variant = template / "src" / f"standard{mode.title()}"
    if variant.exists() or variant.is_symlink():
        raise SystemExit(f"Refusing to overwrite existing Android variant: {variant}")
    icon = template / "res/mipmap/icon.webp"
    if not icon.is_file():
        raise SystemExit("Export Android first to generate the launcher icon")
    variant.mkdir()
    try:
        shutil.copytree(Path(__file__).with_name("android-arm64"), variant, dirs_exist_ok=True)
        drawable = variant / "res/drawable-nodpi"
        drawable.mkdir(parents=True)
        shutil.copyfile(icon, drawable / "dino_launcher.webp")
        yield "Android ARM64"
    finally:
        shutil.rmtree(variant)


def export(godot, mode, output, arm64=False):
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
        with launcher(mode, arm64) as preset:
            try:
                manifest.write_bytes(scoped)
                subprocess.run([godot, "--headless", f"--export-{mode}", preset, apk], check=True)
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
    if len(sys.argv) < 4 or sys.argv[4:] not in ([], ["--arm64"]):
        raise SystemExit("Usage: export-tablet.py godot debug|release output.apk [--arm64]")
    export(sys.argv[1], sys.argv[2], Path(sys.argv[3]), arm64=len(sys.argv) == 5)
