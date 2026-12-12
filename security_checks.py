"""Offline tests. No device, build or upstream script execution."""
import hashlib
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from tools import verify_inputs

ROOT = Path(__file__).resolve().parent


class SecurityChecks(unittest.TestCase):
    def test_input_integrity(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "fixture"
            path.write_bytes(b"clean")
            with patch.dict(verify_inputs.PINS, {"fixture": hashlib.sha256(b"clean").hexdigest()}):
                verify_inputs.verify(path)
                path.write_bytes(b"modified")
                with self.assertRaisesRegex(ValueError, "mismatch"):
                    verify_inputs.verify(path)
                path.unlink()
                path.symlink_to(__file__)
                with self.assertRaises(OSError):
                    verify_inputs.verify(path)

    def test_unreviewed_images(self):
        for name in ("rd.zip", "cf-16968706.zip"):
            with self.assertRaisesRegex(ValueError, "No reviewed digest"):
                verify_inputs.verify(Path(name))

    def test_debug_policy(self):
        odm = ROOT / "android/odm"
        props = (odm / "etc/build.prop").read_text().splitlines()
        for key, value in (("ro.adb.secure", "1"), ("ro.secure", "1"),
                           ("persist.sys.usb.config", "none")):
            self.assertEqual([p for p in props if p.startswith(key + "=")], [key + "=" + value])
        self.assertNotIn("selinux=permissive", (ROOT / "boot/bootargs.txt").read_text())
        self.assertFalse((odm / "bin/ip8dbg.sh").exists())
        for path in odm.rglob("*"):
            if path.suffix in (".sh", ".rc"):
                self.assertNotRegex(path.read_text(), r"ip8dbg|\bnc\s+-[Ll]|\blogcat\b")

    def test_host_policy(self):
        for folder in ("steps", "tools"):
            for path in (ROOT / folder).glob("*.sh"):
                self.assertNotRegex(path.read_text(), r"\bxattr\b|curl.*\|\s*(?:sh|tar)\b|nightly\.link|sudo cpio")
        self.assertNotIn("socket", (ROOT / "tools/ip8.py").read_text())

    def test_device_entrypoints_stop(self):
        names = ["start.sh", "tools/phone.sh", "tools/push.sh", "tools/odmsync.sh",
                 "tools/getlogs.sh", "tools/logpack.sh", "steps/update.sh",
                 "tools/vm-images.sh", "tools/mkramdisk.sh", "steps/install-touch.sh",
                 "steps/install-camera.sh", "steps/install-battery.sh", "steps/install-gpu.sh"]
        for name in names:
            with self.subTest(name=name):
                self.assertRegex((ROOT / name).read_text(),
                                 r'\A#!/bin/sh\n(?:set -e\n)?echo "[A-Za-z .]+" >&2\nexit 1\n\Z')


if __name__ == "__main__":
    unittest.main()
