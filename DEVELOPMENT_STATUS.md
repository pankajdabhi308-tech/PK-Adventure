# PK-Adventure Development Status

Last inspected: 2026-12-20
Repository: https://github.com/pankajdabhi308-tech/PK-Adventure
Branch: main
Latest status commit: c22e1b4747e4c3d3b1a626452c83a941ae041357

## Verified complete
- Godot 4.3 validation run #92 (50592268457) succeeded on source commit 5bb6cf766668c3be00822e380c1bc45138e63277.
- Android Debug APK run #87 (50592268392) succeeded on the same source commit.
- Debug APK export, APK archive/package/signature checks and artifact upload passed.
- Debug artifact: PKAdventure-debug-apk, artifact ID 17351779802, size 23,916,670 bytes, SHA-256 55bc4d8ec5040184fa1df49c2de709b44318df51953242c7c8f75fa2fd0e308c.
- Package ID com.pkadventure.game; versionName 1.0.0; versionCode 1.
- Latest Godot validation after status commit also passed: run #93, ID 50593049941.

## Latest owner-signed Release attempt
- Release workflow run #4, ID 50593177683, was triggered manually on main at commit c22e1b4747e4c3d3b1a626452c83a941ae041357.
- ❌ Failed at "Configure owner release signing" before Godot project validation or APK export.
- Exact non-secret diagnostic: `base64: error: invalid input` while decoding secret PK_ADVENTURE_KEYSTORE_BASE64.
- The three secret variables were present (the workflow passed the non-empty checks), but the Base64 content is malformed or contains non-Base64 data. GitHub masks secret values; their contents cannot be read back. No APK artifact was produced.
- Do not bypass decoding errors, ignore invalid Base64 characters, generate a replacement key, or substitute a debug key. Any of those could destroy signing identity or create an unusable update path.

## Release signing
- Preserve the owner's original JKS keystore.
- Required secret names: PK_ADVENTURE_KEYSTORE_BASE64, PK_ADVENTURE_KEYSTORE_PASSWORD, PK_ADVENTURE_KEY_ALIAS.
- The next valid attempt must decode the original JKS, pass keytool JKS+alias validation, export the Release APK, verify APK archive/package, and verify the signer certificate with apksigner.

## Pending / needs testing
- ⏳ Correct PK_ADVENTURE_KEYSTORE_BASE64 using the complete Base64 encoding of the original JKS keystore, without line breaks or extra text; keep the password and alias secrets unchanged unless their own validation later fails.
- ⏳ Rerun the signed Release workflow after the Base64 secret is corrected.
- ⏳ Verify the signed Release APK artifact and certificate.
- 🔍 Physical Redmi Android 15 testing: installation, startup, touch controls, camera, levels, missions, pause/restart, sound, save progress, performance and stability.
- ⏳ Compare the Release signer certificate with any previously installed owner-signed version before treating it as an update.

## Failed / diagnosed
- Release run #4 (50593177683): Base64 decoder rejected PK_ADVENTURE_KEYSTORE_BASE64. The failure is confirmed from the job log. No APK was exported.
- Earlier Release run #3 (50584820834) also failed in the signing setup, before current whitespace hardening.

## Owner action (only because the original signing secret is private and unreadable to the assistant)
The original JKS must be re-encoded as valid Base64 and replace the value of the existing GitHub Actions secret PK_ADVENTURE_KEYSTORE_BASE64. Never send the keystore, password, alias, or Base64 text in chat. After this single correction, the assistant can rerun and verify the pipeline if repository Actions write permission is available; otherwise the owner must trigger the workflow.

## Honest release gate
Debug APK success is not Release APK success. Do not claim a signed Release APK, final release readiness, or Redmi compatibility until original-key signing, APK verification, and physical-device testing pass.
