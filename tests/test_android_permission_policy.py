"""Unit tests for the merged Android APK permission policy."""
import unittest

from validate_apk_permissions import validate_permission_report


class AndroidPermissionPolicyTests(unittest.TestCase):
    def test_accepts_required_internet_and_non_sensitive_permission(self):
        report = """uses-permission: name='android.permission.INTERNET'
uses-permission: name='android.permission.VIBRATE'
"""
        self.assertEqual(
            validate_permission_report(report),
            ["android.permission.INTERNET", "android.permission.VIBRATE"],
        )

    def test_accepts_sdk_scoped_permission_line(self):
        report = "uses-permission-sdk-23: name='android.permission.INTERNET'\n"
        self.assertEqual(
            validate_permission_report(report),
            ["android.permission.INTERNET"],
        )

    def test_rejects_empty_or_unrecognized_report(self):
        with self.assertRaisesRegex(ValueError, "No uses-permission entries"):
            validate_permission_report("package: com.pkadventure.game\n")

    def test_rejects_missing_internet_permission(self):
        report = "uses-permission: name='android.permission.VIBRATE'\n"
        with self.assertRaisesRegex(ValueError, "Required network permission missing"):
            validate_permission_report(report)

    def test_rejects_duplicate_permissions(self):
        report = (
            "uses-permission: name='android.permission.INTERNET'\n"
            "uses-permission: name='android.permission.INTERNET'\n"
        )
        with self.assertRaisesRegex(ValueError, "duplicate permission"):
            validate_permission_report(report)

    def test_rejects_sensitive_permissions(self):
        report = (
            "uses-permission: name='android.permission.INTERNET'\n"
            "uses-permission: name='android.permission.CAMERA'\n"
        )
        with self.assertRaisesRegex(ValueError, "sensitive Android permissions"):
            validate_permission_report(report)


if __name__ == "__main__":
    unittest.main()
