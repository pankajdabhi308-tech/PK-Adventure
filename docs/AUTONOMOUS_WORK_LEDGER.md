# PK-Adventure Autonomous Work Ledger

Last reviewed: 2026-12-20
Branch: main
Last commit: 70afbd3aa1bf69581ac785a688c1d97cf7f13482

## Completed Tasks (evidence)

- [x] Added `tests/validate_apk_permissions.py`: parses the merged APK permission report, requires INTERNET, rejects duplicate declarations, and blocks unexpected camera, microphone, contacts, call-log, phone, location, SMS and broad-storage permissions. Parser fixture passed locally on 2026-12-20; real APK execution is pending CI.
- [x] Wired merged-manifest permission auditing into debug APK and owner-release APK workflows; each workflow now saves a human-readable permission report as a separate artifact (commits 98be90389c8327b6fc17977222f72932dcb12810 and 2b14af7cd0235f1aa3dc835caafe729ecba5df11).
- [x] Aligned the release workflow's project preflight with the current debug/Godot checks by adding pinned AdMob API and Android export configuration validation before release export (commit 2b14af7cd0235f1aa3dc835caafe729ecba5df11).
- [x] Added `tests/validate_aab.py` to validate AAB ZIP integrity, safe/unique paths, bundle metadata, base manifest, both Android ABIs, and required Godot game resources; a synthetic AAB fixture passed locally.
- [x] Added `scripts/ci/set_android_export_format.py` to set Godot 4.3's documented APK/AAB export format without committing a changed export preset; the release workflow restores the original preset after AAB export.
- [x] Extended the owner release workflow to export a signed Play Store AAB, validate its bundle structure, verify its JAR signature, and upload it as `PKAdventure-owner-signed-play-store-aab`. Static workflow review and local AAB-validator fixture passed; actual release execution remains blocked on owner signing secrets.


- [x] Reviewed pinned Poing Studios AdMob v4.3.1 source samples and UMP GDScript wrappers; documented supported banner/interstitial/rewarded/UMP calls and confirmed the previously attempted privacy-options API is absent from this version: `docs/ADMOB_PLUGIN_API_AUDIT.md` (commit 18db5ac552956cbf3a3b0a5ce9476c288321b5a9).
- [x] Added `tests/validate_admob_api.py` to guard supported API usage, fail-closed consent, reward callback guarding and exclusion of unsupported privacy-options methods (commit 0c337242ca73ba8abd8e823c053b795ec829174e).
- [x] Wired AdMob API compatibility checks into both Godot and Android workflows (commits 61c6fd0ff038e3824861ed470c06c58186378241 and a872568ffab346663239ec3df061d6e9aa7f1986); latest workflow runs passed on main commit 708f7e007ed505b92e2d500bd3c812ad7b44be29 (Godot run 50633494184, Android run 50633494165).

- [x] Godot 4.3 headless import and project validation passed in GitHub Actions run 50633189947 (commit f5faf5ecdfc69c27d8854bf1c6863c8173f9a103).
- [x] Game scene smoke test and gameplay/monetization source checks passed in run 50633189947.
- [x] Android export configuration test added and passed in run 50633189947: API 24–36, package ID com.pkadventure.game, arm64-v8a/armeabi-v7a, backup disabled, no custom permissions.
- [x] Android export configuration test wired into both Godot and Android workflows (commit f5faf5ecdfc69c27d8854bf1c6863c8173f9a103).
- [x] APK ZIP validation hardened to reject duplicate archive paths and unsafe absolute/parent-traversal paths (commit dd44c856c872811a734d97acf13bb31bea1454ef). Validation by CI for this commit is pending.
- [x] Earlier debug APK was successfully exported and validated in run 50632570902; artifact PKAdventure-debug-apk, 57,884,530 bytes, artifact ID 17368911045, SHA-256 e3fad0f3e447d4b0a373999deb3fa256d63cf719c2c4cf2bbbd93465df195b38 (historical artifact; expires 2027-01-03).

- [x] Latest Godot CI passed all steps, including Godot 4.3 import, scene smoke test, Android config, existing Ads source checks and new pinned-plugin API checks: run 50633494184, commit 708f7e007ed505b92e2d500bd3c812ad7b44be29.
- [x] Latest Android debug APK exported; archive validation passed (159,210,358 bytes), required manifest/game files and both ABI runtimes present; APK signature verified using v2; package com.pkadventure.game, min SDK 24, target SDK 36 confirmed: run 50633494165.
- [x] APK artifact uploaded and available: artifact ID 17369336577, name PKAdventure-debug-apk, artifact archive size 57,884,487 bytes, SHA-256 4d52e6403c580457ca378bd48142be09543921285679ce660feb94d587fb1214, expires 2027-01-03 13:53 UTC.

## Latest verified run — 2026-12-20

- Main branch was reviewed at commit `df864349b61a32eced8d70df3f3c39eaf3532545` before this update.
- Godot project validation run `50639077301` completed successfully on that commit. Godot 4.3 import, scene smoke test, required project files, gameplay/monetization source checks and source archive upload all passed. Source artifact ID: `17371297609`.
- Android APK build run `50639077270` completed successfully on the same commit. Godot import/smoke checks, AdMob and Android configuration checks, APK export, APK archive/package/signature validation, merged-manifest permission audit and both artifact uploads passed.
- Latest debug APK artifact: `PKAdventure-debug-apk`, artifact ID `17370978654`, size 57,884,529 bytes, SHA-256 `93f3d8822364951d98b283f4e48d6f911293c0f9e4245a43449427aad224818e`, expires 2027-01-03 14:45:47 UTC. This is CI-debug signed and is for device testing only, not Play Store release.
- Latest merged APK permission report artifact: `PKAdventure-android-permission-audit`, artifact ID `17370409982`. Downloaded and inspected report. It contains INTERNET, ACCESS_NETWORK_STATE, AD_ID / Google advertising identifier and Android AdServices attribution/topics permissions, WAKE_LOCK, FOREGROUND_SERVICE and the app's dynamic receiver permission. No camera, microphone, contacts, call-log, phone, location, SMS or broad-storage permission appeared. The permission validator passed on the real merged APK.
- Godot and Android workflow results are successful for commit `df864349b61a32eced8d70df3f3c39eaf3532545`; no owner-signed release APK/AAB was produced by these debug workflows.

## Pending Tasks

- [ ] Execute the new AAB export and signed bundle validation in the owner release workflow after the owner signing secrets are securely configured.

- [ ] Verify AdMob banner and interstitial runtime behavior on a real Android device; source checks are not runtime proof.
- [ ] Verify rewarded-ad callback and consent-gating behavior on device.
- [ ] UMP privacy-options UI remains unavailable in pinned v4.3.1 GDScript wrapper; investigate native extension or later compatible plugin only after source verification.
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

- Latest new permission-check parser fixture passed locally; workflow execution for commits 258ffb879d74ec57142737301bb51827f2399c8c / 98be90389c8327b6fc17977222f72932dcb12810 / 2b14af7cd0235f1aa3dc835caafe729ecba5df11 was queued/in progress at last check, so no new CI pass is claimed.

- Godot project validation run 50633494184: success (commit 708f7e007ed505b92e2d500bd3c812ad7b44be29).
- Android APK run 50633494165: success; archive checks, APK v2 signature and package/min/target SDK checks passed; artifact 17369336577 uploaded.
- Earlier successful APK run 50632570902 also recorded above.

## Current GitHub Actions Status

- Latest fully validated code commit: df864349b61a32eced8d70df3f3c39eaf3532545. Godot run 50639077301 and Android APK run 50639077270 both succeeded; real merged APK permission audit and both artifacts are verified.
- Current main commit: 70afbd3aa1bf69581ac785a688c1d97cf7f13482. New Godot run 50639394453 and Android APK run 50639394473 were queued immediately after the ledger-only documentation commit; their results are pending. The prior successful run remains valid evidence for df864349b61a32eced8d70df3f3c39eaf3532545.

- Latest Godot validation: success, run 50633494184.
- Latest Android APK build: success, run 50633494165; APK artifact 17369336577 is available until 2027-01-03.
- The Android workflow confirmed package com.pkadventure.game, min SDK 24, target SDK 36, APK archive integrity, required game files/ABIs and v2 signature.

## Next 5 Tasks

1. Review the next workflow runs triggered by the latest ledger-only commit and confirm no documentation-only regression.
2. Review Android export/startup logs for non-gameplay warnings and record only actionable defects.
3. Verify a supported UMP privacy-options implementation path without using methods absent from the pinned v4.3.1 wrapper.
4. Run the owner-signed APK/AAB workflow after the owner securely configures the three required signing secrets; do not request secrets in chat.
5. Prepare Play Store policy, privacy, data-safety, and target-audience declarations; keep owner-controlled declarations pending approval.
