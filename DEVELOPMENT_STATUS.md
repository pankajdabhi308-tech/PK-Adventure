# PK-Adventure Development Status

Last inspected: 2026-12-20
Repository: https://github.com/pankajdabhi308-tech/PK-Adventure
Branch: main
Latest inspected source/status commit: 5bb6cf766668c3be00822e380c1bc45138e63277

## Verified complete
- Godot 4.3 validation passed: run #92, run ID 50592268457, on commit 5bb6cf766668c3be00822e380c1bc45138e63277.
- Android Debug APK build passed: run #87, run ID 50592268392, on the same commit.
- Debug build job completed all steps successfully: Godot import, main-scene startup smoke test, APK export, archive/package/signature validation, and artifact upload.
- Debug APK artifact: PKAdventure-debug-apk, artifact ID 17351779802, size 23,916,670 bytes, SHA-256 55bc4d8ec5040184fa1df49c2de709b44318df51953242c7c8f75fa2fd0e308c. Artifact expires 2027-01-03.
- Package ID: com.pkadventure.game; versionName 1.0.0; versionCode 1.
- Earlier validated gameplay/source fixes remain: strict GDScript parse-error checks, main-scene smoke test, typed GDScript corrections, supported cone-shaped hazard geometry, and regression coverage.

## Release signing
- The current main-branch release workflow is configured to decode the original owner keystore after stripping whitespace, validate the JKS and alias, export a Release APK, and verify the APK signature/package.
- Required repository secrets are named PK_ADVENTURE_KEYSTORE_BASE64, PK_ADVENTURE_KEYSTORE_PASSWORD, and PK_ADVENTURE_KEY_ALIAS. Secret values are private and were not read or exposed.
- The previous recorded release attempt (run 50584820834) failed during Base64 decode on the older workflow. No successful workflow_dispatch release run is currently evidenced for the latest commit.
- Preserve the original JKS; do not generate or substitute a new signing key.

## Pending / needs testing
- ⏳ Run the current Android signed release APK workflow on main.
- ⏳ Verify Release APK artifact, ZIP integrity, package ID, and apksigner certificate against the original owner signing identity.
- 🔍 Install and test on Redmi Android 15: startup, touch movement, camera, levels, missions, pause/restart, sound, save progress, frame rate, and stability.
- 🔍 Visual quality, camera feel, touch controls, and actual device performance require physical-device testing.
- ⏳ Confirm update/install compatibility with any previously installed owner-signed build by comparing signing certificates.

## Failed / diagnosed
- Release run 50584820834 failed at Base64 decoding before JKS/alias validation; it predates the whitespace-hardened release workflow.
- Earlier intermediate GDScript and shell-guard errors were corrected; the latest validation and debug APK runs now pass.

## Remaining owner action
- Open https://github.com/pankajdabhi308-tech/PK-Adventure/actions/workflows/android-release.yml
- Select branch main, press Run workflow, and wait for the run to finish. Do not paste any secret values into chat.
- After the Release APK and certificate are verified, install it on Redmi for real-device QA.

## Honest release gate
A successful Debug APK build is not a signed Release APK. Do not claim final Android release readiness or Redmi compatibility until original-owner-key signing, Release APK verification, and physical-device testing all pass.
