# PK-Adventure Autonomous Work Ledger

Last reviewed: 2026-12-20
Branch: main
Last verified commit: 34318aa9607367726ba43c102dc36aa3169858b9

## Completed and evidenced

- [x] Godot 4.3 headless import and project validation passed. GitHub Actions run: 50632570939.
- [x] Game scene smoke test and automated gameplay/monetization source checks passed in run 50632570939.
- [x] Android debug APK exported successfully; package/signature/archive validation passed. GitHub Actions run: 50632570902.
- [x] Debug APK artifact uploaded: PKAdventure-debug-apk, 57,884,530 bytes; artifact ID 17368911045; expires 2027-01-03.
- [x] Added a persistent ledger and owner device-test checklist without changing gameplay.

## Pending technical work

- [ ] Verify AdMob banner and interstitial runtime behavior on a real Android device; source checks are not runtime proof.
- [ ] Investigate a supported UMP privacy-options entry point for the pinned Godot 4.3 plugin; current wrapper does not expose the assumed API.
- [ ] Verify ad lifecycle, consent edge cases, and ad placement on device.
- [ ] Run the owner-signed release workflow after the owner has securely configured the existing signing keystore secrets.
- [ ] Produce and validate a Play-Store-ready AAB, then complete store listing and policy declarations.

## Failed / blocked

- [ ] UMP privacy-options API attempt was rejected by CI because the pinned wrapper lacks those methods. Unsupported calls were removed; do not re-add them without verified plugin/native API documentation.
- [ ] Owner-signed release APK is blocked until these GitHub Actions secrets exist: PK_ADVENTURE_KEYSTORE_BASE64, PK_ADVENTURE_KEYSTORE_PASSWORD, PK_ADVENTURE_KEY_ALIAS.
- [ ] Production AdMob IDs and live monetization remain owner-controlled and are not configured.

## Waiting for owner game testing

- [ ] Hero movement, jumping, touch controls, levels, coins, enemies, obstacles, lives, progression, and gameplay balance. Do not edit these before owner feedback.

## Last successful validation

- Godot validation run 50632570939: success.
- Android debug APK run 50632570902: success.
- APK artifact SHA-256: e3fad0f3e447d4b0a373999deb3fa256d63cf719c2c4cf2bbbd93465df195b38.

## Current GitHub Actions status

- Latest Godot validation: success.
- Latest Android debug APK build: success.
- No claim of physical-device testing or release signing is made.

## Next 5 tasks

1. Inspect the pinned AdMob wrapper's exact supported API for banner/interstitial and privacy options.
2. Add/adjust source validation only where it checks documented APIs and real lifecycle guarantees.
3. Review Android permissions, manifest and export preset against least-privilege requirements.
4. Strengthen APK/AAB archive validation without changing gameplay.
5. Prepare release workflow readiness checks; do not access or replace owner signing secrets.
