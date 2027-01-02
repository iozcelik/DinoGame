"""Check signed standalone Android APKs before distribution."""

import configparser
import hashlib
import json
import re
import struct
import subprocess
import sys
from pathlib import Path
from zipfile import ZipFile


def check(ok, message):
    if not ok:
        raise SystemExit(message)


def digest(path):
    with path.open("rb") as f:
        result = hashlib.sha256()
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            result.update(chunk)
        print(f"{result.hexdigest()}  {path} ({path.stat().st_size} bytes)")


def sparse_directory(data):
    """Godot 4 sparse PCK v4, unencrypted, with external asset payloads.

    Concurrent exports can finish directory entries in a different order.
    Keep the entire header and every complete record, including offsets,
    sizes, checksums and flags. All the files themselves are checked below.
    """
    check(len(data) >= 108, "Truncated PCK header")
    magic, version, major = struct.unpack_from("<4sII", data)
    flags = struct.unpack_from("<I", data, 20)[0]
    offset = struct.unpack_from("<Q", data, 32)[0]
    check((magic, version, major, flags, offset) == (b"GDPC", 4, 4, 6, 104),
          "Unsupported sparse PCK format")
    count = struct.unpack_from("<I", data, offset)[0]
    header = data[:offset + 4]
    pos = len(header)
    entries = {}
    for _ in range(count):
        check(pos + 4 <= len(data), "Truncated PCK directory")
        size = struct.unpack_from("<I", data, pos)[0]
        end = pos + 4 + size + 36
        check(size and size % 4 == 0 and end <= len(data), "Invalid PCK directory record")
        name = data[pos + 4:pos + 4 + size].rstrip(b"\0")
        check(name and b"\0" not in name and name not in entries, "Invalid or duplicate PCK entry")
        entries[name] = data[pos:end]
        pos = end
    check(pos == len(data), "Unexpected bytes after PCK directory")
    return header, entries


def compare_game_files(variant, universal, architectures, direct_launcher=False):
    prefixes = ("assets/",) + tuple(f"lib/{abi}/" for abi in architectures)
    # ART profiles depend on the Java launcher class, unlike game data.
    profiles = {"assets/dexopt/baseline.prof", "assets/dexopt/baseline.profm"} if direct_launcher else set()

    def files(archive):
        return {p for p in archive.namelist() if p.startswith(prefixes)} - profiles

    with ZipFile(variant) as mobile, ZipFile(universal) as full:
        names = files(full)
        check(names == files(mobile), f"{variant} has different game files")
        for name in names:
            with mobile.open(name) as actual, full.open(name) as expected:
                check(mobile.getinfo(name).file_size == full.getinfo(name).file_size,
                      f"{variant} has an unexpected size for {name}")
                if name == "assets/assets.sparsepck":
                    first, second = expected.read(), actual.read()
                    if first != second:
                        check(sparse_directory(first) == sparse_directory(second),
                              f"{variant} has a different game index")
                    continue
                for block in iter(lambda: expected.read(1024 * 1024), b""):
                    check(block == actual.read(len(block)), f"{variant} has different data in {name}")


def verify_diopedia(archive, paths):
    # A dynamically loaded card can work in the editor but be absent from
    # an offline export. Verify the remap and its payload for every animal.
    lines = Path(__file__).with_name("narration.tr.json")
    resources = [f"art/voice/{key}.ogg" for key in json.loads(lines.read_text("utf-8"))]
    resources.append("art/field/stream.ogg")
    for index in range(54):
        resources.extend((
            f"art/guide/{index}.webp",
            f"art/voice/bilgi{index}.ogg",
            f"art/voice/animal{index}.ogg",
            f"art/voice/skill{index}.ogg",
            f"art/voice/hamle{index}.ogg",
            f"art/field/reply{index}.ogg",
        ))
    for name in resources:
        pointer = f"assets/{name}.import"
        check(pointer in paths, f"Missing Diopedia asset {name}")
        reference = re.search(rb'^path="res://([^"]+)"', archive.read(pointer), re.MULTILINE)
        check(reference, f"Missing imported resource path for {name}")
        data = "assets/" + reference.group(1).decode("utf-8")
        check(data in paths and archive.getinfo(data).file_size > 0, f"Missing imported data for {name}")
    for script in ("bestiary", "diopedia", "library", "ruler", "specimen", "anatomy", "limbs",
                   "plates", "skulls", "rehearsal", "repertoire", "instinct", "strike_trail", "talent_cue"):
        check(f"assets/game/{script}.gdc" in paths, f"Missing guide script {script}")
    horizon = Path(__file__).resolve().parents[1] / "game" / "horizon"
    scripts = sorted(horizon.glob("*.gd"))
    check(scripts and any(s.stem == "voyage" for s in scripts), "Missing endless mode sources")
    for script in scripts:
        for extension in (".gd.remap", ".gdc"):
            entry = f"assets/game/horizon/{script.stem}{extension}"
            check(entry in paths and archive.getinfo(entry).file_size > 0, f"Missing resource {entry}")
    for name in ("terrain", "landscape", "water", "falls", "horizon/footfall", "horizon/shell"):
        entry = f"assets/game/{name}.gdshader"
        check(entry in paths and archive.getinfo(entry).file_size > 0, f"Missing shader {name}")


def verify(apk, architectures, expected, tablet=False, direct_launcher=False):
    subprocess.run(["zipalign", "-c", "-P", "16", "4", apk], check=True)
    signatures = subprocess.check_output(["apksigner", "verify", "--print-certs", apk], text=True)
    certificate = re.search(r"Signer #1 certificate SHA-256 digest: (\w+)", signatures)
    check(certificate, f"{apk} has no signing certificate")

    # Check the final manifest and compiled resources, not Gradle's input XML.
    result = subprocess.run(
        ["aapt2", "dump", "xmltree", apk, "--file", "AndroidManifest.xml"],
        capture_output=True, text=True, check=True,
    )
    manifest = result.stdout
    authorities = re.findall(r':authorities\([^)]*\)="([^"]+)"', manifest)
    check(
        authorities and len(set(authorities)) == len(authorities),
        f"{apk} has missing or duplicate provider authorities: {authorities}",
    )
    check("no such path exists" not in result.stderr, result.stderr)
    check(re.search(r":appCategory\([^)]*\)=0\b", manifest), f"{apk} is not categorized as a game")
    check("android.permission.INTERNET" not in manifest, f"{apk} must run offline")
    if tablet:
        check(re.search(r":installLocation\([^)]*\)=1\b", manifest), "Expected internalOnly")
        check(re.search(r":minSdkVersion\([^)]*\)=24\b", manifest), "Expected Android 7 minimum")
        check(re.search(r":targetSdkVersion\([^)]*\)=36\b", manifest), "Expected Android 16 target")
        # A receiver can require the sender to hold DUMP without requesting it.
        check("E: uses-permission" not in manifest, "Unexpected tablet permission request")
        if not apk.stem.endswith("-debug"):
            # Verify each signature independently. API 23 checks the JAR
            # signature even though the game's minimum Android API is 24.
            for level, scheme in ((23, 1), (24, 2), (36, 3)):
                report = subprocess.check_output([
                    "apksigner", "verify", "--verbose", "--min-sdk-version", str(level),
                    "--max-sdk-version", str(level), apk,
                ], text=True)
                check(re.search(rf"Verified using v{scheme} scheme .*: true", report),
                      f"{apk} has no valid v{scheme} signature for API {level}")
    info = subprocess.check_output(["aapt2", "dump", "badging", apk], text=True)
    check(info.startswith(expected), f"{apk} has unexpected package or version: {info.splitlines()[0]}")
    if direct_launcher:
        check("E: activity-alias" not in manifest, f"{apk} still uses an activity alias")
        check("launchable-activity: name='com.godot.game.GodotAppLauncher'" in info,
              f"{apk} does not expose the original launcher as a direct activity")
        icon = re.search(r"^application: label='Dino Keşif' icon='(res/[^']+\.webp)'", info, re.M)
        check(icon, f"{apk} has no direct name and bitmap icon")
    with ZipFile(apk) as archive:
        check(archive.testzip() is None, f"{apk} contains damaged data")
        if direct_launcher:
            check(archive.read(icon.group(1))[8:12] == b"WEBP", f"{apk} has an invalid launcher icon")
        paths = set(archive.namelist())
        check(len(paths) == len(archive.infolist()), f"{apk} contains duplicate paths")
        available = {p.split("/")[1] for p in paths if p.startswith("lib/") and p.endswith(".so")}
        check(available == architectures, f"{apk} has unexpected native libraries: {available}")
        for abi in architectures:
            for library in ("libgodot_android.so", "libc++_shared.so"):
                check(f"lib/{abi}/{library}" in paths, f"{apk} is missing {library} for {abi}")
        check("assets/project.binary" in paths, f"{apk} has no Godot project")
        verify_diopedia(archive, paths)
    digest(apk)
    return certificate.group(1)


def main(arm, universal, tablet=None):
    config = configparser.ConfigParser()
    config.read(Path(__file__).resolve().parents[1] / "export_presets.cfg", encoding="utf-8")
    opts = config["preset.0.options"]
    package = opts["package/unique_name"].strip('"')
    code = opts["version/code"]
    version = opts["version/name"].strip('"')
    expected = f"package: name='{package}' versionCode='{code}' versionName='{version}'"
    signer = verify(arm, {"arm64-v8a"}, expected, tablet=True, direct_launcher=True)
    other = verify(universal, {"arm64-v8a", "armeabi-v7a", "x86_64"}, expected)
    check(signer == other, "The two APKs must use the same signing key")
    compare_game_files(arm, universal, ("arm64-v8a",), direct_launcher=True)
    if tablet:
        matching = verify(tablet, {"arm64-v8a", "armeabi-v7a"}, expected, tablet=True)
        check(signer == matching, "The tablet APK must use the same signing key")
        compare_game_files(tablet, universal, ("arm64-v8a", "armeabi-v7a"))


if __name__ == "__main__":
    check(len(sys.argv) in (3, 4), "Usage: verify-android.py ARM64.apk universal.apk [tablet.apk]")
    main(*map(Path, sys.argv[1:]))
