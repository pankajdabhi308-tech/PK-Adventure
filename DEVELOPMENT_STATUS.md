# PK-Adventure Development Status

Last inspected: 2026-12-20
Repository: https://github.com/pankajdabhi308-tech/PK-Adventure
Branch: main
Latest inspected commit before this documentation refresh: afb68224322b5725e78df3a12cfe1b5505109cee

## Verified complete
- Godot 4.3 validation passed on commit afb68224322b5725e78df3a12cfe1b5505109cee (run 50591586132).
- Main game scene startup smoke test and strict GDScript parse-error checks passed.
- Android Debug APK build passed on the same commit (run 50591586126).
- APK archive, manifest/package, arm64-v8a Godot runtime, project assets, main scene and gameplay script remaps were validated.
- APK signature verification passed for the CI debug signing key. This is not the owner's original release key.
- Package ID: com.pkadventure.game; versionName 1.0.0; versionCode 1.
- Latest debug artifact: https://github.com/pankajdabhi308-tech/PK-Adventure/actions/runs/50591586126/artifacts/17352440063
- Artifact size: 23,916,673 bytes. SHA-256: 5a0b9dc1e1a64893f975c9d67a954b9546f446a3c1cd7c9a9ff450f483a50bdd.
- Static type issues in audio_manager.gd and game.gd were corrected; unsupported ConeMesh was replaced with supported CylinderMesh cone geometry and regression coverage was added.
- Strict script parse-error detection and game scene startup smoke tests are included in validation, debug and release workflows.

## Latest automation
- Godot validation: run 50591586132, completed successfully on afb68224322b5725e78df3a12cfe1b5505109cee.
- Android Debug APK: run 50591586126, completed successfully on the same commit.
- Latest debug APK artifact ID: 17352440063 (not expired at last inspection).

## Release signing
- Owner confirmed all three repository signing secrets were updated: PK_ADVENTURE_KEY_ALIAS, PK_ADVENTURE_KEYSTORE_BASE64, PK_ADVENTURE_KEYSTORE_PASSWORD. Secret values are not readable and must never be copied into chat.
- The most recent recorded signed-release dispatch (run 50584820834, run #3) failed in Configure owner release signing with `base64: error: invalid input`.
- That run used commit d98826342756c26b7e402f8836bae5d498bca9bc, whose workflow still used the old direct base64 decode command.
- The current main-branch release workflow has since been hardened to strip whitespace before Base64 decoding and explicitly validate the JKS keystore and alias. This corrected workflow has not yet been demonstrated in a new successful release run.
- Preserve the original JKS. Do not create or substitute a new signing key.

## Pending / needs testing
- ⏳ Dispatch a new Android signed release APK workflow run using the current main-branch workflow and verify the owner's original certificate.
- ⏳ Verify the signed Release APK archive, package ID and apksigner certificate before delivery.
- 🔍 Install and test on Redmi Android 15: startup, touch movement, camera, levels, missions, pause/restart, sound, save progress, frame rate and stability.
- 🔍 Visual quality, camera feel, touch controls and actual device performance require real-device testing.
- ⏳ Update/install compatibility with any previously installed owner-signed build requires certificate match verification.

## Failed / diagnosed
- Signed-release run 50584820834 failed at Base64 decode before keystore alias validation. It is not evidence that the current corrected workflow or newly updated secrets have been tested.
- Earlier intermediate CI failures from malformed shell guards and GDScript parse issues were corrected; latest validation and debug build are successful.

## Remaining owner action
- Open https://github.com/pankajdabhi308-tech/PK-Adventure/actions/workflows/android-release.yml
- Run the workflow on main using the current corrected workflow. Do not edit or paste any secret values into chat.
- After a verified owner-signed APK is available, install it on Redmi and report any crash, control or performance issue.

## Honest release gate
A successful Debug APK build is not a signed Release APK. Do not claim final Android release readiness or Redmi compatibility until owner-key signing, Release APK signature verification and real-device testing all pass.
