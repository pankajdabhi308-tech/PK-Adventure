"""Unit tests for the tracked-secret audit."""
import sys
from pathlib import Path
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
from validate_repository_secrets import audit_tracked_files


class RepositorySecretAuditTests(unittest.TestCase):
    def test_accepts_normal_source_and_secret_name_documentation(self):
        files = {
            "README.md": b"Set PK_ADVENTURE_KEYSTORE_BASE64 in repository secrets.",
            "scripts/game.gd": b"extends Node\nfunc _ready(): pass\n",
        }
        self.assertEqual(audit_tracked_files(files), [])

    def test_rejects_private_key_pem(self):
        files = {"private.pem": b"-" * 5 + b"BEGIN PRIVATE KEY" + b"-" * 5 + b"\\nexample"}
        self.assertTrue(audit_tracked_files(files))

    def test_rejects_github_token_signature(self):
        files = {"config.txt": b"token=ghp_" + b"A" * 36}
        self.assertTrue(audit_tracked_files(files))

    def test_rejects_aws_access_key_signature(self):
        files = {"settings.ini": b"access=AKIA" + b"1234567890ABCDEF"}
        self.assertTrue(audit_tracked_files(files))

    def test_rejects_keystore_file_extension(self):
        files = {"release.jks": b"not a real keystore"}
        self.assertTrue(audit_tracked_files(files))

    def test_rejects_openrouter_key_signature(self):
        files = {"settings.txt": b"sk-or-" + b"v1-" + b"a" * 48}
        self.assertTrue(audit_tracked_files(files))

    def test_scans_credentials_after_two_megabytes(self):
        files = {"large_asset.txt": b"x" * 2_000_001 + b" " + b"sk-or-" + b"v1-" + b"a" * 48}
        self.assertTrue(audit_tracked_files(files))


if __name__ == "__main__":
    unittest.main()
