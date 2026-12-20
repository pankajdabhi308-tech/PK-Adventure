# PK-Adventure Development Status

Last inspected: 2026-12-20
Repository: https://github.com/pankajdabhi308-tech/PK-Adventure
Branch: main
Latest status commit: 40341a7890db33e30382b7feb2ac5ddbb8533670

## Verified complete
- Godot 4.3 headless project import and validation passed on latest inspected commit (Actions run #80, run ID 50591196432).
- Main game scene smoke test passed.
- Required project files and gameplay source checks passed.
- Android debug APK exported successfully on latest inspected commit (Actions run #75, run ID 50591196444).
- APK archive validation passed; manifest, arm64-v8a Godot runtime, project data, main scene and gameplay scripts verified.
- Package ID: `com.pkadventure.game`; versionName `1.0.0`; versionCode `1`.
- Debug APK signature verified with apksigner: v1, v2 and v3 true; one signer. This is a CI debug key, not the owner's release key.
- Latest debug APK artifact: [PKAdventure-debug-apk](https://github.com/pankajdabhi308-tech/PK-Adventure/actions/runs/50591196444/artifacts/17351344494).
- Artifact ZIP SHA-256: `af3144b1dd63cf42ff857212fbdad50cce1df71859ea65163ac25d9339943587`.
- Latest validation source artifact: [pk-adventure-source](https://github.com/pankajdabhi308-tech/PK-Adventure/actions/runs/50591196432/artifacts/17351548476).

## Pending / needs testing
- Owner-signed Release APK: pending; no successful signed release workflow is evidenced yet.
- Real Redmi Android 15 installation and gameplay testing: needs owner device test.
- Visual quality, touch controls, camera feel, frame rate and device performance: needs real-device testing.
- Update/install compatibility with the owner's original signing certificate: pending signed Release APK.

## Failed / diagnosed
- Earlier signed release workflow run ID 50584820834 failed at `Configure owner release signing` with `base64: error: invalid input`.
- Decoder whitespace hardening was committed in `965e5a5dd6394e118bc27acbe364e6256dc9217b`.
- The secret value cannot be read back; no evidence yet confirms that the current Base64 secret decodes correctly.

## Signing status
- CI debug key: verified for debug APK only.
- Original owner release keystore: preserve it; release signing remains unverified until the workflow decodes it, validates expected alias, exports the Release APK and verifies its signature.

## Latest evidence
- Latest Godot validation: https://github.com/pankajdabhi308-tech/PK-Adventure/actions/runs/50591196432
- Latest Android debug build: https://github.com/pankajdabhi308-tech/PK-Adventure/actions/runs/50591196444
- Earlier failed signed release: https://github.com/pankajdabhi308-tech/PK-Adventure/actions/runs/50584820834

## Remaining owner action
- Replace GitHub Actions secret `PK_ADVENTURE_KEYSTORE_BASE64` with the complete Base64 text generated from the existing original JKS keystore. Do not share the secret or keystore password in chat.
- Then run the **Android signed release APK** workflow from GitHub Actions.
- Install the Release APK on Redmi only after owner-key signature and package checks pass; report any crash, control or performance issue.

## Honest release gate
Successful debug build does not mean signed release is complete. Do not claim Android-release-ready or Redmi-compatible until owner-key signing, Release APK verification and real-device testing all pass.
