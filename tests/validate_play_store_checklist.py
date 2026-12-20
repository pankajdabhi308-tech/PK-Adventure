#!/usr/bin/env python3
"""Ensure the Play release checklist keeps mandatory owner-controlled gates visible."""
from pathlib import Path

root = Path(__file__).resolve().parents[1]
doc = root / "docs/PLAY_STORE_RELEASE_CHECKLIST.md"
text = doc.read_text(encoding="utf-8")

required = {
    "owner-signed AAB gate": "owner-signed Android App Bundle (AAB)",
    "privacy policy": "privacy policy",
    "Data safety": "Data safety form",
    "Ads declaration": "Ads declaration",
    "target audience": "target audience",
    "UMP device verification": "Verify UMP consent behavior",
    "owner gameplay acceptance": "Owner completes Redmi Android 15 gameplay acceptance",
    "test ads": "Google test ads",
    "internal testing": "internal testing track",
    "production rollout approval": "explicitly approves production rollout",
    "signing blocker": "PK_ADVENTURE_KEYSTORE_BASE64",
}
for label, phrase in required.items():
    assert phrase.lower() in text.lower(), f"Play release checklist missing {label}: {phrase}"

forbidden_claims = ("approved for production", "ready to publish", "play store approved")
lower = text.lower()
for phrase in forbidden_claims:
    assert phrase not in lower, f"Checklist must not claim approval/readiness: {phrase}"

print(f"Play Store release checklist validation passed ({len(required)} required gates).")
