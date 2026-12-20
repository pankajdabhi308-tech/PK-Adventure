#!/usr/bin/env python3
"""Check merged Android APK permissions against a conservative permission policy."""
from pathlib import Path
import re
import sys

if len(sys.argv) != 2:
    raise SystemExit("Usage: validate_apk_permissions.py <aapt-dump-permissions-output>")

report_path = Path(sys.argv[1])
if not report_path.is_file():
    raise SystemExit(f"Permission report not found: {report_path}")
report = report_path.read_text(encoding="utf-8", errors="strict")
permissions = re.findall(
    r"uses-permission(?:-sdk-\d+)?:\s+name='([^']+)'", report
)
if not permissions:
    raise SystemExit("No uses-permission entries found in aapt output; refusing to treat this as a clean manifest.")

unique = sorted(set(permissions))
if len(unique) != len(permissions):
    raise SystemExit("Merged Android manifest contains duplicate permission declarations.")

required = {"android.permission.INTERNET"}
missing = sorted(required - set(unique))
if missing:
    raise SystemExit(f"Required network permission missing for online AdMob requests: {missing}")

blocked = {
    "android.permission.CAMERA",
    "android.permission.RECORD_AUDIO",
    "android.permission.READ_CONTACTS",
    "android.permission.WRITE_CONTACTS",
    "android.permission.READ_CALL_LOG",
    "android.permission.WRITE_CALL_LOG",
    "android.permission.READ_PHONE_STATE",
    "android.permission.CALL_PHONE",
    "android.permission.ACCESS_FINE_LOCATION",
    "android.permission.ACCESS_COARSE_LOCATION",
    "android.permission.ACCESS_BACKGROUND_LOCATION",
    "android.permission.READ_SMS",
    "android.permission.SEND_SMS",
    "android.permission.RECEIVE_SMS",
    "android.permission.READ_EXTERNAL_STORAGE",
    "android.permission.WRITE_EXTERNAL_STORAGE",
    "android.permission.MANAGE_EXTERNAL_STORAGE",
}
unexpected_sensitive = sorted(blocked.intersection(unique))
if unexpected_sensitive:
    raise SystemExit(f"Unexpected sensitive Android permissions require owner/security review: {unexpected_sensitive}")

print("Merged APK permission policy passed.")
print("Declared permissions:")
for permission in unique:
    print(f" - {permission}")
