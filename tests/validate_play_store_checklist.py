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

# Reject affirmative readiness declarations, not explanatory phrases such as
# "not a declaration that the app is ready to publish".
import re

forbidden_claims = (
    r"^\s*(?:status\s*:\s*)?approved for production\s*[.!]?\s*$",
    r"^\s*(?:status\s*:\s*)?ready to publish\s*[.!]?\s*$",
    r"^\s*(?:status\s*:\s*)?play store approved\s*[.!]?\s*$",
)
for pattern in forbidden_claims:
    assert not re.search(pattern, text, re.IGNORECASE | re.MULTILINE), (
        f"Checklist must not make an affirmative approval/readiness declaration: {pattern}"
    )

# Regression guards: a warning that says "not ready" is allowed, while a
# standalone affirmative readiness declaration must be rejected.
assert not any(
    re.search(pattern, "Status: preparation only — not a declaration that the app is ready to publish.", re.IGNORECASE | re.MULTILINE)
    for pattern in forbidden_claims
), "Validator incorrectly rejected an explicit not-ready disclaimer"
assert any(
    re.search(pattern, "Status: ready to publish", re.IGNORECASE | re.MULTILINE)
    for pattern in forbidden_claims
), "Validator failed to reject an affirmative readiness declaration"

print(f"Play Store release checklist validation passed ({len(required)} required gates).")
