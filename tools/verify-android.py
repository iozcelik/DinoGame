"""Check both installable APKs and put the intact ARM64 APK in a single-file ZIP."""

import configparser
import hashlib
import re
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
        return result.hexdigest()


def verify(apk, architectures, expected):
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
    info = subprocess.check_output(["aapt2", "dump", "badging", apk], text=True)
    check(info.startswith(expected), f"{apk} has unexpected package or version: {info.splitlines()[0]}")
    with ZipFile(apk) as archive:
        check(archive.testzip() is None, f"{apk} contains damaged data")
        available = {
            p.split("/")[1] for p in archive.namelist()
            if p.startswith("lib/") and p.endswith("/libgodot_android.so")
        }
        check(available == architectures, f"{apk} has unexpected native libraries: {available}")
        check("assets/project.binary" in archive.namelist(), f"{apk} has no Godot project")
    digest(apk)
    return certificate.group(1)


def main(arm, universal):
    config = configparser.ConfigParser()
    config.read(Path(__file__).resolve().parents[1] / "export_presets.cfg", encoding="utf-8")
    opts = config["preset.0.options"]
    package = opts["package/unique_name"].strip('"')
    code = opts["version/code"]
    version = opts["version/name"].strip('"')
    expected = f"package: name='{package}' versionCode='{code}' versionName='{version}'"
    signer = verify(arm, {"arm64-v8a"}, expected)
    other = verify(universal, {"arm64-v8a", "armeabi-v7a", "x86_64"}, expected)
    check(signer == other, "The two APKs must use the same signing key")

    # My Files can verify the outer ZIP's CRC before handing the APK to Android.
    name = arm.name.replace("Dino-Kesif-", f"Dino-Kesif-{version}-")
    bundle = arm.with_name(name).with_suffix(".zip")
    with ZipFile(bundle, "w") as output:
        output.write(arm, arcname=name)
    with ZipFile(bundle) as output:
        check(
            output.namelist() == [name] and output.read(name) == arm.read_bytes(),
            "The archived APK differs from the signed APK",
        )
    digest(bundle)


if __name__ == "__main__":
    check(len(sys.argv) == 3, "Usage: verify-android.py ARM64.apk universal.apk")
    main(Path(sys.argv[1]), Path(sys.argv[2]))
