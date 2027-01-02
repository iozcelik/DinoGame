"""Offline regression tests for deterministic Godot asset comparison."""

from pathlib import Path
import runpy
import struct
import tempfile
import unittest
from zipfile import ZipFile


VERIFY = runpy.run_path(str(Path(__file__).with_name("verify-android.py")))
compare = VERIFY["compare_game_files"]
parse = VERIFY["sparse_directory"]


def index(*names):
    header = bytearray(108)
    struct.pack_into("<4sII", header, 0, b"GDPC", 4, 4)
    struct.pack_into("<I", header, 20, 6)
    struct.pack_into("<Q", header, 32, 104)
    struct.pack_into("<I", header, 104, len(names))
    for name in names:
        padding = b"\0" * (-len(name) % 4)
        header.extend(struct.pack("<I", len(name) + len(padding)) + name + padding + bytes(36))
    return bytes(header)


class SparsePackTests(unittest.TestCase):
    def pair(self, full, variant, payload=b"play"):
        with tempfile.TemporaryDirectory() as tmp:
            first = Path(tmp) / "game.apk"
            second = Path(tmp) / "tablet.apk"
            for path, directory, value in [(first, full, b"play"), (second, variant, payload)]:
                with ZipFile(path, "w") as archive:
                    archive.writestr("assets/assets.sparsepck", directory)
                    archive.writestr("assets/game.gdc", value)
            compare(second, first, ())

    def test_only_order_can_change(self):
        self.pair(index(b"scene", b"OFL"), index(b"OFL", b"scene"))

    def test_header_record_and_file_content_are_checked(self):
        data = index(b"scene", b"OFL")
        for i in (14, 112, 123, -1):
            with self.subTest(byte=i):
                other = bytearray(data)
                other[i] ^= 1
                with self.assertRaises(SystemExit):
                    self.pair(data, bytes(other))
        with self.assertRaises(SystemExit):
            self.pair(data, index(b"OFL", b"scene"), b"stop")

    def test_unsupported_or_incomplete_indexes_fail(self):
        data = index(b"scene")
        for broken in (b"", data[:106], data[:-1], data + b"x", index(b"scene", b"scene"),
                       b"X" + data[1:], index(b"bad\0name")):
            with self.subTest(data=broken):
                with self.assertRaises(SystemExit):
                    parse(broken)


if __name__ == "__main__":
    unittest.main()
