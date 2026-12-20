# PK-Adventure Development Status

Last inspected: 2026-12-20
Repository: https://github.com/pankajdabhi308-tech/PK-Adventure
Branch: main

## Latest verified source and CI
- Latest inspected source commit: eb19ceba9dd48ce249d7e36e828f8e2f9d71a1f2.
- Godot validation run #95, ID 50593550680: ✅ success on this commit.
- Android APK build run #90, ID 50593550671: ✅ success on this commit; job completed successfully.
- Latest Debug APK artifact: PKAdventure-debug-apk, artifact ID 17352188360, size 23,916,661 bytes, SHA-256 aeaecbd813549088f378e764e42a00cc70428c6413fa2fcf589fe2e638558bbc. Artifact is not expired; expiry 2027-01-03.
- Package ID: com.pkadventure.game; versionName 1.0.0; versionCode 1.
- CI validates Godot import, main game scene smoke test, source checks, Android export and APK checks. This is automated CI evidence, not physical-device gameplay evidence.

## Release signing gate
- Latest owner-signed Release workflow run #4, ID 50593177683, failed at step "Configure owner release signing", before Android export.
- Exact non-secret diagnostic recorded by the workflow: `base64: error: invalid input` while decoding `PK_ADVENTURE_KEYSTORE_BASE64`.
- Required secrets were present (non-empty checks passed), but the Base64 content is malformed or contains non-Base64 data. GitHub does not allow reading secret values back.
- The workflow already strips whitespace and line breaks before strict Base64 decoding. Do not use ignore-garbage, do not bypass validation, and do not generate or substitute a new signing key.
- Required secret names: `PK_ADVENTURE_KEYSTORE_BASE64`, `PK_ADVENTURE_KEYSTORE_PASSWORD`, `PK_ADVENTURE_KEY_ALIAS`.
- Preserve the original owner JKS and its signing identity.

## Game / QA status
- ✅ Verified Complete: Godot 4.3 headless import/validation and main-scene smoke test in CI.
- ✅ Verified Complete: automated source checks for the currently implemented progression and gameplay source markers, player controls, coins, hazards, enemies, lives/game-over, pause, save-progress markers, audio hooks and Android export preset.
- 🔍 Needs Testing: actual gameplay feel, visual quality, mobile touch ergonomics, camera feel, frame rate, audio and stability on physical Redmi Android 15.
- 🔍 Needs Testing: current checks are automated source/static checks plus headless startup; they do not prove every gameplay feature behaves correctly on a phone.

## Pending
- ⏳ Correct the existing GitHub secret `PK_ADVENTURE_KEYSTORE_BASE64` using the complete Base64 encoding of the original JKS file. Keep password and alias unchanged unless their own checks fail. Do not send any secret material in chat.
- ⏳ Rerun signed Release workflow after the secret correction.
- ⏳ Verify release APK ZIP integrity, package ID, apksigner certificate and artifact.
- ⏳ Install and test the signed APK on Redmi Android 15; compare signer certificate with any prior installed owner-signed build before update installation.
- ⏳ Prepare Play Store listing, privacy/data-safety declarations, screenshots, app bundle/release requirements and owner legal/account approvals. No Play Store publication or revenue is claimed.

## Owner action boundary
The assistant cannot inspect or repair the contents of a private GitHub Actions secret because GitHub never returns secret values. The one blocked owner action remains replacing the malformed value of the existing `PK_ADVENTURE_KEYSTORE_BASE64` secret with a valid Base64 encoding of the original JKS. Never share the keystore, password, alias or Base64 text in chat. Once corrected, the existing workflow can validate it.

## Honest release gate
A successful Debug APK is not a signed Release APK. Do not claim final release readiness, Play Store readiness, device compatibility or income until the corresponding real verification is complete.
