#!/usr/bin/env python3
import io
import os
import subprocess
import tarfile
import tempfile
import unittest

VALIDATOR = os.path.join(os.path.dirname(os.path.dirname(__file__)), "profile_archive_validate.py")


class ArchiveValidatorTests(unittest.TestCase):
    def run_archive(self, members):
        with tempfile.TemporaryDirectory() as td:
            archive = os.path.join(td, "profile.tar.gz")
            output = os.path.join(td, "out")
            os.mkdir(output)
            with tarfile.open(archive, "w:gz") as tf:
                for info, data in members:
                    tf.addfile(info, io.BytesIO(data) if data is not None else None)
            result = subprocess.run(
                ["python3", VALIDATOR, archive, output],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
            )
            # Capture extracted files before TemporaryDirectory removes them.
            extracted = {}
            for name in os.listdir(output):
                path = os.path.join(output, name)
                if os.path.isfile(path):
                    with open(path, "rb") as stream:
                        extracted[name] = stream.read()
            return result.returncode, extracted

    def file(self, name, data=b"x"):
        info = tarfile.TarInfo(name)
        info.size = len(data)
        return info, data

    def test_valid_profile_extracts(self):
        code, extracted = self.run_archive([
            self.file("Makefile", b"MCU=atmega328"),
            self.file("config.h", b"#define TEST"),
        ])
        self.assertEqual(code, 0)
        self.assertEqual(extracted.get("Makefile"), b"MCU=atmega328")
        self.assertEqual(extracted.get("config.h"), b"#define TEST")

    def test_path_traversal_rejected(self):
        code, _ = self.run_archive([
            self.file("Makefile"), self.file("config.h"),
            self.file("../escape", b"bad"),
        ])
        self.assertNotEqual(code, 0)

    def test_symlink_rejected(self):
        link = tarfile.TarInfo("config_extra.h")
        link.type = tarfile.SYMTYPE
        link.linkname = "/etc/passwd"
        code, _ = self.run_archive([
            self.file("Makefile"), self.file("config.h"), (link, None),
        ])
        self.assertNotEqual(code, 0)

    def test_duplicate_rejected(self):
        code, _ = self.run_archive([
            self.file("Makefile"), self.file("config.h"),
            self.file("Makefile", b"duplicate"),
        ])
        self.assertNotEqual(code, 0)

    def test_oversize_file_rejected(self):
        code, _ = self.run_archive([
            self.file("Makefile"), self.file("config.h"),
            self.file("config_big.h", b"x" * (16 * 1024 * 1024 + 1)),
        ])
        self.assertNotEqual(code, 0)

    def test_required_files_enforced(self):
        code, _ = self.run_archive([self.file("Makefile")])
        self.assertNotEqual(code, 0)


if __name__ == "__main__":
    unittest.main()
