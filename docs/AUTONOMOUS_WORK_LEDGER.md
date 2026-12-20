# PK-Adventure Autonomous Work Ledger

Last reviewed: 2026-12-20
Branch: main
Last commit: dd44c856c872811a734d97acf13bb31bea1454ef

## Completed Tasks (evidence)

- [x] Godot 4.3 headless import and project validation passed in GitHub Actions run 50633189947 (commit f5faf5ecdfc69c27d8854bf1c6863c8173f9a103).
- [x] Game scene smoke test and gameplay/monetization source checks passed in run 50633189947.
- [x] Android export configuration test added and passed in run 50633189947: API 24–36, package ID com.pkadventure.game, arm64-v8a/armeabi-v7a, backup disabled, no custom permissions.
- [x] Android export configuration test wired into both Godot and Android workflows (commit f5faf5ecdfc69c27d8854bf1c6863c8173f9a103).
- [x] APK ZIP validation hardened to reject duplicate archive paths and unsafe absolute/parent-traversal paths (commit dd44c856c872811a734d97acf13bb31bea1454ef). Validation by CI for this commit is pending.
- [x] Earlier debug APK was successfully exported and validated in run 50632570902; artifact PKAdventure-debug-apk, 57,884,530 bytes, artifact ID 17368911045, SHA-256 e3fad0f3e447d4b0a373999deb3fa256d63cf719c2c4cf2bbbd93465df195b38 (historical artifact; expires 2027-01-03).

## Pending Tasks

- [ ] Verify AdMob banner and interstitial runtime behavior on a real Android device; source checks are not runtime proof.
- [ ] Verify rewarded-ad callback and consent-gating behavior on device.
- [ ] Investigate a supported UMP privacy-options entry point for the pinned Godot 4.3 plugin; current wrapper did not expose the previously assumed API.
- [ ] Verify ad lifecycle, consent edge cases, and ad placement on device.
- [ ] Complete release workflow and produce/validate a Play-Store-ready AAB.
- [ ] Complete Play Store listing, privacy disclosures, target audience and policy declarations.

## Failed Tasks

- [ ] An earlier UMP privacy-options API attempt failed CI because the pinned wrapper did not expose the assumed methods. Unsupported calls were removed; do not reintroduce without verified API documentation.

## Blocked Tasks

- [ ] Owner-signed release build is blocked until the owner securely configures existing signing secrets: PK_ADVENTURE_KEYSTORE_BASE64, PK_ADVENTURE_KEYSTORE_PASSWORD, PK_ADVENTURE_KEY_ALIAS.
- [ ] Production AdMob IDs and live monetization remain owner-controlled; no billing or production IDs configured.

## Waiting for Owner Testing

- [ ] Hero movement, jumping, touch controls, levels, coins, enemies, obstacles, lives, progression, gameplay UI and balance. Keep frozen until owner tests on Redmi Android 15 and approves changes.

## Last Successful Validation

- Godot project validation run 50633189947: success (commit f5faf5ecdfc69c27d8854bf1c6863c8173f9a103).
- Android APK run 50633189915: in progress at last check; APK export, signature verification and artifact upload not yet confirmed.
- Earlier successful APK run 50632570902 and artifact evidence recorded above.

## Current GitHub Actions Status

- Latest Godot validation at last check: success, run 50633189947.
- Latest Android APK build at last check: in progress, run 50633189915; no artifact had been published at last check.
- Commit dd44c856c872811a734d97acf13bb31bea1454ef adds APK archive hardening; its new CI runs are pending.
- Previous intermediate workflow runs on commits c18bee1823a0d66b5707e7b4f4119a96a645527e and ab7dd037f137a0279dcb70c0e218048574e0cb68 had Godot test failures/cancellations; corrected test passed in run 50633189947.

## Next 5 Tasks

1. Confirm latest APK build completion, archive/signature checks and uploaded artifact.
2. Verify the pinned AdMob plugin's exact banner/interstitial/rewarded APIs from source and official plugin documentation.
3. Audit Android merged manifest and permissions for least privilege using the built APK.
4. Review UMP consent implementation against supported pinned plugin/native APIs; avoid unsupported calls.
5. Prepare release/AAB readiness checks without accessing or changing owner signing secrets.
