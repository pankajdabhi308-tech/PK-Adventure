# PK-Adventure Development Status

Last inspected: 2026-12-20
Repository: https://github.com/pankajdabhi308-tech/PK-Adventure
Branch: main
Latest inspected commit: 965e5a5dd6394e118bc27acbe364e6256dc9217b

## Verified complete
- Godot 4.3 headless project import and validation passed (Actions run #79).
- Main game scene smoke test passed.
- Gameplay source checks passed.
- Android debug APK exported successfully (Actions run #74).
- APK archive validation passed; Android package ID verified as `com.pkadventure.game`.
- Debug APK signature verified by apksigner (v1, v2 and v3); one signer.
- Debug APK artifact uploaded: [PKAdventure-debug-apk](https://github.com/pankajdabhi308-tech/PK-Adventure/actions/runs/50590820315/artifacts/17351652585).
- Debug APK artifact SHA-256 (artifact ZIP): `bd7c47e729185cd3d349d9bf5460909f43d6aedf7f5084e9efed3266324b5ac9`.
- Android build job completed successfully on commit `965e5a5dd6394e118bc27acbe364e6256dc9217b`.

## Pending / needs testing
- Owner-signed Release APK: pending; release workflow has not succeeded.
- Real Redmi Android 15 install and gameplay testing: needs owner device test.
- Gameplay visual quality, controls, frame rate and device performance: needs real-device testing; headless smoke test is not equivalent.
- Confirm installation/update compatibility with the owner's original signing certificate after Release APK is available.

## Failed / diagnosed
- Previous signed release workflow run # (ID 50584820834) failed at `Configure owner release signing` with `base64: error: invalid input`.
- Workflow was hardened in commit `965e5a5dd6394e118bc27acbe364e6256dc9217b` to strip pasted whitespace before Base64 decoding.
- The secret's value cannot be read back by the workflow tools; the corrected decoder has not yet been verified by a new signed-release run. Do not assume the signing secret is valid.

## Signing status
- CI debug key: verified for the debug APK only; it is not the owner's release key.
- Owner release keystore: original key is intended to be preserved; release signing remains unverified until the release workflow successfully decodes the keystore, lists the expected alias, exports the release APK, and verifies its signature.

## Latest evidence
- Godot validation run: https://github.com/pankajdabhi308-tech/PK-Adventure/actions/runs/50590820313
- Android debug APK run: https://github.com/pankajdabhi308-tech/PK-Adventure/actions/runs/50590820315
- Earlier failed signed release run: https://github.com/pankajdabhi308-tech/PK-Adventure/actions/runs/50584820834

## Remaining owner action
- Replace the GitHub Actions secret `PK_ADVENTURE_KEYSTORE_BASE64` with the complete Base64 text generated from the existing original JKS keystore (no missing characters; whitespace is acceptable because the workflow now strips it). Do not share the secret or keystore password in chat.
- After the secret is corrected, manually run the **Android signed release APK** workflow from GitHub Actions.
- Install the resulting release APK on the Redmi only after its signature and package checks pass, then report any crash, control or performance issue.

## Honest release gate
A successful debug APK build does not mean a signed release is complete. Do not mark the game Android-release-ready or Redmi-compatible until owner-key signing, release APK verification, and real-device testing are all successful.
