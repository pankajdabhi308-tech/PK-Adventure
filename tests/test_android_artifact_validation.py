"""Unit tests for APK and AAB archive integrity validation."""
from pathlib import Path
import sys
import tempfile
import unittest
import warnings
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
from validate_apk import REQUIRED_MEMBERS as APK_REQUIRED, validate_apk_archive
from validate_aab import REQUIRED_MEMBERS as AAB_REQUIRED, validate_aab_archive


class AndroidArtifactValidationTests(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.root = Path(self.temp_dir.name)

    def tearDown(self):
        self.temp_dir.cleanup()

    def make_archive(self, filename, required, extras=(), duplicate=None):
        path = self.root / filename
        with zipfile.ZipFile(path, "w", compression=zipfile.ZIP_STORED) as archive:
            for name in sorted(required):
                archive.writestr(name, b"fixture")
            for name in extras:
                archive.writestr(name, b"fixture")
            if duplicate:
                with warnings.catch_warnings():
                    warnings.simplefilter("ignore", UserWarning)
                    archive.writestr(duplicate, b"duplicate")
            # Keep fixture over the production validator's 1 MB minimum.
            archive.writestr("assets/ci-size-fixture.bin", b"x" * 1_000_100)
        return path

    def test_accepts_valid_apk(self):
        path = self.make_archive("valid.apk", APK_REQUIRED)
        self.assertIn("AndroidManifest.xml", validate_apk_archive(path))

    def test_rejects_apk_missing_required_file(self):
        path = self.make_archive("missing.apk", APK_REQUIRED - {"AndroidManifest.xml"})
        with self.assertRaisesRegex(ValueError, "missing required"):
            validate_apk_archive(path)

    def test_rejects_apk_duplicate_member(self):
        path = self.make_archive("duplicate.apk", APK_REQUIRED, duplicate="AndroidManifest.xml")
        with self.assertRaisesRegex(ValueError, "duplicate ZIP"):
            validate_apk_archive(path)

    def test_rejects_apk_unsafe_path(self):
        path = self.make_archive("unsafe.apk", APK_REQUIRED, extras=("../escape",))
        with self.assertRaisesRegex(ValueError, "unsafe ZIP"):
            validate_apk_archive(path)

    def test_rejects_corrupt_apk_zip(self):
        path = self.root / "corrupt.apk"
        path.write_bytes(b"not a zip archive" + b"x" * 1_000_001)
        with self.assertRaisesRegex(ValueError, "not a valid ZIP"):
            validate_apk_archive(path)

    def test_accepts_valid_aab(self):
        path = self.make_archive("valid.aab", AAB_REQUIRED)
        self.assertIn("BundleConfig.pb", validate_aab_archive(path))

    def test_rejects_aab_missing_required_file(self):
        path = self.make_archive("missing.aab", AAB_REQUIRED - {"BundleConfig.pb"})
        with self.assertRaisesRegex(ValueError, "missing required"):
            validate_aab_archive(path)

    def test_rejects_aab_duplicate_member(self):
        path = self.make_archive("duplicate.aab", AAB_REQUIRED, duplicate="BundleConfig.pb")
        with self.assertRaisesRegex(ValueError, "duplicate ZIP"):
            validate_aab_archive(path)

    def test_rejects_aab_unsafe_path(self):
        path = self.make_archive("unsafe.aab", AAB_REQUIRED, extras=("base/../../escape",))
        with self.assertRaisesRegex(ValueError, "unsafe ZIP"):
            validate_aab_archive(path)

    def test_rejects_corrupt_aab_zip(self):
        path = self.root / "corrupt.aab"
        path.write_bytes(b"not a zip archive" + b"x" * 1_000_001)
        with self.assertRaisesRegex(ValueError, "not a valid ZIP"):
            validate_aab_archive(path)


if __name__ == "__main__":
    unittest.main()
