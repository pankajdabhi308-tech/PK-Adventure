#!/usr/bin/env python3
"""Validate documented Google Ads data-safety facts against the merged APK report."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
doc = (ROOT / "docs/GOOGLE_ADS_DATA_SAFETY_AUDIT.md").read_text(encoding="utf-8")

required_doc = (
    "play-services-ads:24.9.0",
    "user-messaging-platform:3.2.0",
    "25.6.0",
    "IP address",
    "User product interactions",
    "Diagnostic information",
    "Device and account identifiers",
    "TLS",
    "ACCESS_ADSERVICES_AD_ID",
    "ACCESS_ADSERVICES_ATTRIBUTION",
    "ACCESS_ADSERVICES_TOPICS",
    "deprecated on 2025-10-17",
    "does not include packet capture",
)
for token in required_doc:
    assert token in doc, f"Data-safety audit document missing evidence boundary/fact: {token}"

if "--docs-only" not in sys.argv:
    report_path = ROOT / "build/manifest-permissions.txt"
    if not report_path.is_file():
        raise SystemExit(f"Merged APK permission report not found: {report_path}")
    report = report_path.read_text(encoding="utf-8")
    required_permissions = (
        "android.permission.INTERNET",
        "android.permission.ACCESS_NETWORK_STATE",
        "com.google.android.gms.permission.AD_ID",
        "android.permission.AD_ID",
        "android.permission.ACCESS_ADSERVICES_AD_ID",
        "android.permission.ACCESS_ADSERVICES_ATTRIBUTION",
        "android.permission.ACCESS_ADSERVICES_TOPICS",
    )
    for permission in required_permissions:
        assert permission in report, f"Merged APK missing observed Google Ads permission: {permission}"

    prohibited_permissions = (
        "android.permission.CAMERA",
        "android.permission.RECORD_AUDIO",
        "android.permission.READ_CONTACTS",
        "android.permission.WRITE_CONTACTS",
        "android.permission.READ_CALL_LOG",
        "android.permission.READ_PHONE_STATE",
        "android.permission.ACCESS_FINE_LOCATION",
        "android.permission.ACCESS_COARSE_LOCATION",
        "android.permission.READ_SMS",
        "android.permission.READ_EXTERNAL_STORAGE",
        "android.permission.MANAGE_EXTERNAL_STORAGE",
    )
    for permission in prohibited_permissions:
        assert permission not in report, f"Unexpected high-sensitivity permission in merged APK: {permission}"

print("Google Ads Data Safety documentation checks passed.")
if "--docs-only" not in sys.argv:
    print("Merged APK Google Ads/AdServices permission evidence checks passed.")
