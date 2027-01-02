"""Run on the development machine with Python 3 and a POSIX shell."""
from pathlib import Path
import hashlib
import os
import subprocess
import tempfile
import unittest


SCRIPT = (Path(__file__).resolve().parents[1] / "tablet.sh").read_text()
FIXTURE = b"sample"


def diagnose(log="", data=None, abi="arm64-v8a", name="Dino90.apk"):
    """Exercise the Android shell code with local command stubs and fake files."""
    stubs = """
logcat() { printf '%s\\n' "$TEST_LOG"; }
getprop() { echo "$TEST_ABI"; }
df() { printf 'Filesystem Blocks Used Available\\n/dev/test 8000 5952 2048\\n'; }
date() { echo 1700000000; }
"""
    with tempfile.TemporaryDirectory() as directory:
        if data is not None:
            (Path(directory) / name).write_bytes(data)
        target = next(line for line in SCRIPT.splitlines() if line.startswith(f"check_file {name} "))
        script = SCRIPT.replace("/sdcard/Download/", "./").replace(
            target, f"check_file {name} {len(FIXTURE)} {hashlib.sha256(FIXTURE).hexdigest()}"
        )
        result = subprocess.run(
            ["sh"], input=stubs + script, text=True, capture_output=True, check=True,
            cwd=directory, env=dict(os.environ, TEST_LOG=log, TEST_ABI=abi),
        )
        if result.stderr:
            raise AssertionError(result.stderr)
        return result.stdout


class TabletTest(unittest.TestCase):
    def test_failure_messages_are_summarised(self):
        for message, expected in [
            ("Failed to create a staging session\nIOException: Requested internal only, but not enough space", "alan ayıramadı"),
            ("Error staging apk from content URI\njava.io.IOException: Failed to allocate 12751 because only 0 allocatable", "alan ayıramadı"),
            ("Failed to open asset file descriptor\nError staging apk", "dosyaya erişemedi"),
            ("Parse error when parsing manifest.", "bilgilerini ayrıştıramadı"),
            ("INSTALL_FAILED_USER_RESTRICTED", "kurulum kısıtlaması"),
            ("Session info is invalid", "hazırlığı başarısız"),
            ("Cannot parse package. Assuming defaults.", "tanınan bir yükleyici hatası bulunamadı"),
        ]:
            with self.subTest(message=message):
                result = diagnose(message + " content://private/name.apk")
                self.assertIn(expected, result)
                self.assertNotIn("private", result)
                self.assertNotIn("name.apk", result)

    def test_separate_attempts(self):
        result = diagnose(
            "12-30 11:32:20.024 W/InstallStaging: not enough space\n"
            "12-30 11:33:16.111 W/InstallStaging: java.io.FileNotFoundException: private\n"
        )
        self.assertIn("11:32:20  Yükleyici yeterli alan ayıramadı.", result)
        self.assertIn("11:33:16  Yükleyici dosyaya erişemedi.", result)
        self.assertNotIn("private", result)

    def test_local_file(self):
        for name in (
            "Dino90.apk", "Dino80.apk", "Dino70.apk", "Dino61.apk", "Dino60.apk", "Dino51.apk", "Dino50.apk", "Dino45.apk",
            "Dino44.apk", "Dino43.apk", "DinoKontrol.apk",
        ):
            with self.subTest(name=name):
                self.assertIn("dosyayla aynı", diagnose(data=FIXTURE, name=name))
                self.assertIn("içeriği farklı", diagnose(data=b"samplX", name=name))
                self.assertIn("boyutu farklı", diagnose(data=b"", name=name))
        self.assertIn("bilinen adlarla bir Dino APK bulunamadı", diagnose())

    def test_device(self):
        self.assertIn("2 MiB", diagnose())
        self.assertIn("ARM64 desteği bildiriyor", diagnose(abi="x86_64,arm64-v8a"))
        self.assertIn("bildirmiyor", diagnose(abi="armeabi-v7a"))
        self.assertIn("okunamadı", diagnose(abi=""))


if __name__ == "__main__":
    unittest.main()
