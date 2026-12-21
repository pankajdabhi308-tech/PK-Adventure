# PK-Adventure Autonomous Work Ledger

Last reviewed: 2026-12-20
Branch: main
Last commit: a3ff3976011801445b2e06cd48cdb2dfab1953f8

## Completed Tasks (evidence)

- [x] Added `tests/validate_apk_permissions.py`: parses the merged APK permission report, requires INTERNET, rejects duplicate declarations, and blocks unexpected camera, microphone, contacts, call-log, phone, location, SMS and broad-storage permissions. Real merged APK execution passed in run 50639077270; artifact 17370409982 was downloaded and inspected.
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
- Later Godot validation run `50639409835` succeeded on commit `d0f96d988be0506698c48fa75e36eaf087c9583b`, but log inspection found a native Godot signal-11 crash report during AdMob editor plugin import and repeated dummy-renderer mesh errors during headless scene smoke test. Actions did not fail because the workflow only greps script parse errors. See `docs/CI_STARTUP_DIAGNOSTICS.md`; root cause and real-device impact are unconfirmed.
- Android APK run `50639409782` on commit `d0f96d988be0506698c48fa75e36eaf087c9583b` passed import, smoke-test and source-check steps; Gradle/export/artifact steps were still running when reviewed.

## New work recorded — 2026-12-20

- [x] Wired four startup-log classifier unit tests into both workflows; CI run 50639870696 shows all four passed.
- [x] Wired actual Godot import/smoke log auditing into both workflows; native signal-11 and script errors now fail CI instead of being hidden by successful shell pipelines. Commits: `73759d63b670e63068d77938ddda31936f08a118` and `2086f7c0f8d63a286e15d129a9acdaa7692a6311`.
- [x] Updated startup diagnostics with latest actual CI evidence and upstream source caveat in `docs/CI_STARTUP_DIAGNOSTICS.md`.

- [x] Re-reviewed the latest main-branch Godot CI log (run 50639530485) and confirmed the signal-11 marker and repeated dummy-renderer diagnostics persist even though Actions reports success.
- [x] Inspected the pinned upstream AdMob v4.3.1 editor source. Its `admob.gd` calls `BinaryInstaller.install_missing_binaries_sync()` from `_enter_tree()`; its iOS handler auto-starts installation when the iOS package is missing. This narrows the trigger to synchronous missing-binary setup, but does not prove the exact native crash cause. Evidence documented in `docs/CI_STARTUP_DIAGNOSTICS.md`.
- [x] Added `tests/validate_godot_startup_log.py` to classify native crash markers, script errors, and dummy-renderer diagnostics separately. Kept it out of workflows until the plugin startup behavior is safely isolated, so current Android build validation is not deliberately blocked.
- [x] Added `tests/test_startup_log_audit.py`; local Python unittest run passed 4/4 cases against the committed validator/test contents.

## Pending Tasks

- [ ] Execute the new AAB export and signed bundle validation in the owner release workflow after the owner signing secrets are securely configured.

- [ ] Isolate the AdMob editor plugin's synchronous missing-binary startup path and resolve the signal-11 crash without disabling required Android export integration.
- [ ] Determine whether dummy-renderer mesh diagnostics are headless-only or indicate a scene/resource issue; no gameplay scene edits before owner testing.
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

- Real APK permission audit passed in Android run 50639077270 on commit df864349b61a32eced8d70df3f3c39eaf3532545.
- Godot run 50639409835 passed Actions but its log contains native signal-11 and dummy-renderer errors; treat startup cleanliness as unresolved.

- Godot project validation run 50633494184: success (commit 708f7e007ed505b92e2d500bd3c812ad7b44be29).
- Android APK run 50633494165: success; archive checks, APK v2 signature and package/min/target SDK checks passed; artifact 17369336577 uploaded.
- Earlier successful APK run 50632570902 also recorded above.

## Current GitHub Actions Status

- Godot run 50639870696 on commit eb62d45436a3208299baa4107d6cf721dcb10d66: Actions success; all four startup audit unit tests passed. Raw logs still contain the signal-11 crash marker and dummy-renderer/ObjectDB diagnostics.
- Android run 50639870659 on commit eb62d45436a3208299baa4107d6cf721dcb10d66 was still running at the Gradle template installation step at last inspection; it was subsequently cancelled by newer pushes. No artifact was uploaded.
- Actual-log audit enforcement was added in commits 73759d63b670e63068d77938ddda31936f08a118 and 2086f7c0f8d63a286e15d129a9acdaa7692a6311. New runs on 9e09611619f17f6c6f3a890e9e2982300c59cc3e were queued at last inspection; check these results before claiming success.

## Next 5 Tasks

1. Inspect latest actual-log audit CI runs and confirm signal-11 markers now fail the correct workflows.
2. Isolate the AdMob editor plugin's missing-binary startup behavior without removing Android export integration.
3. Classify dummy-renderer mesh/ObjectDB diagnostics and establish whether they are headless-only.
4. Confirm Android APK export, signature, merged permission audit and artifact upload after startup is clean.
5. Verify UMP privacy-options support and complete owner-signed AAB only after owner configures signing secrets.


## New work — 2026-12-20 (headless import isolation)

- [x] Added `scripts/ci/run_headless_import.sh`: temporarily disables only the AdMob editor-plugin activation during Godot headless editor import, uses `pipefail`, and restores `project.godot` with an EXIT trap. Commit `d495ae437c1a6d325d232a28841c4f60cb13a3b0`.
- [x] Updated the Godot validation workflow to use the isolated import helper and verify the AdMob plugin setting is restored before continuing. Commit `698a48a2fe882519434cbe7d30c5075f8121703c`.
- [x] Updated the Android APK workflow with the same safe import isolation and strict smoke-test pipeline handling. Commit `0443f751132894c5301cc146ce5727880a87a594`.
- [x] Confirmed the enforced audit on prior commit `0fe560cfd026a5b5f85c45f8e0a11f7eb72fc8c0` correctly failed both workflows at the native signal-11 audit step: Godot run `50640034981`, Android run `50640035019`. No APK artifact was created from that failing run.
- [ ] Latest post-isolation CI validation is pending: Godot run `50640196203`, Android run `50640196202` (latest observed status: queued). The upstream editor plugin crash is isolated from the CI import path, not yet proven fixed; Android export/runtime still need validation.

## Updated Current GitHub Actions Status

- Latest commit before this ledger update: `3be93af2f431a7dca0d995b784d6a8948b95b6fa`.
- Latest Godot run `50640196203`: queued at last check.
- Latest Android run `50640196202`: queued at last check.
- Previous run pair `50640034981` / `50640035019`: failed at the new native-crash audit, as designed; no APK artifact.
- Dummy-renderer diagnostics remain unclassified beyond headless renderer/exit warnings. No gameplay scene changes made.

## Next 5 Tasks

1. Check queued post-isolation Godot and Android runs; inspect actual job conclusions.
2. If import passes, inspect scene smoke logs and determine whether dummy-renderer/ObjectDB messages are headless-only.
3. Confirm Android Gradle template installation and debug APK export now proceed with the AdMob plugin restored.
4. Validate the resulting APK archive, package, signature, merged permissions and uploaded artifacts.
5. Continue owner-signed AAB preparation only after required owner signing secrets are configured; keep gameplay frozen pending Redmi testing.


## Verified progress — 2026-12-20 (latest CI and release preflight)

- [x] Post-isolation Godot validation run `50640237829` completed successfully on main commit `7e1e75a71fa96ee41e90a9a9444d27912f95d5b5`; all 12 job steps succeeded, including actual startup-log audit and four startup-audit unit tests. Source archive artifact `pk-adventure-source` (ID `17371528578`) uploaded.
- [x] Post-isolation Android build run `50640237888` completed successfully on the same commit; all 21 job steps succeeded, including Android Gradle template install, SDK 36 configuration, debug APK export, APK archive/package/signature validation, merged permission audit and both uploads.
- [x] Latest CI debug APK artifact confirmed available: `PKAdventure-debug-apk`, artifact ID `17372310619`, artifact ZIP size 57,884,578 bytes, SHA-256 `adc710130ee6c2a9135bb1b8b0dcaf9652edc474ceffe8026a5148a5d39ffcda`, expires 2027-01-03 14:57:15 UTC. It is CI-debug signed, not a Play Store release.
- [x] Downloaded and inspected latest merged-manifest permission report artifact `17371498868`. Permissions are limited to INTERNET, ACCESS_NETWORK_STATE, AD_ID / Google Ads identifier, Android AdServices attribution/topics, WAKE_LOCK, FOREGROUND_SERVICE and the app's dynamic receiver permission. No camera, microphone, contacts, call-log, phone, location, SMS or broad-storage permission was present. CI permission validator passed.
- [x] Updated `.github/workflows/android-release.yml` to use the same temporary AdMob editor-plugin import isolation as the debug workflows, preserve the enabled plugin setting for export, run the strict scene smoke-test pipeline, and enforce the actual startup-log audit plus its unit tests before release export. Commit: `a3ff3976011801445b2e06cd48cdb2dfab1953f8`. This release workflow change still requires a subsequent workflow run for CI validation.

## Current status after latest changes

- Main branch latest commit: `a3ff3976011801445b2e06cd48cdb2dfab1953f8`.
- Godot validation run `50640237829`: success on parent commit `7e1e75a71fa96ee41e90a9a9444d27912f95d5b5`.
- Android APK run `50640237888`: success on parent commit `7e1e75a71fa96ee41e90a9a9444d27912f95d5b5`; debug APK artifact available and validated.
- Release workflow startup-audit change: committed, not yet run on the new commit.
- Owner-signed release APK/AAB remains blocked until owner configures the existing signing secrets securely: `PK_ADVENTURE_KEYSTORE_BASE64`, `PK_ADVENTURE_KEYSTORE_PASSWORD`, `PK_ADVENTURE_KEY_ALIAS`.
- The upstream AdMob editor-plugin path is bypassed only during headless editor import; do not claim the native plugin crash is fixed in Android runtime. Device runtime checks remain pending.

## Next 5 Tasks

1. Confirm Godot and Android workflows triggered by commit `a3ff3976011801445b2e06cd48cdb2dfab1953f8` and inspect all results.
2. Run/validate the updated signed-release workflow preflight after owner signing secrets are configured; do not expose secret values.
3. Investigate dummy-renderer diagnostics separately from native crash audit; avoid gameplay scene changes.
4. Verify AdMob/UMP consent and ad callbacks on Redmi only after owner testing begins; keep production IDs disabled.
5. Prepare Play Store policy/listing checklist and signed AAB validation, with release signing still owner-controlled.


## Verified progress — 2026-12-20 (follow-up run)

- [x] Rechecked repository access, main branch and latest commit before changes. Starting commit was `12a25822fc6608094cb9f48d95dbdb0a9e11dd01`.
- [x] Confirmed Godot validation run `50641775337` succeeded; all 14 job steps passed, including import, scene smoke test, actual startup-log audit and audit unit tests.
- [x] Confirmed Android debug run `50641775385` succeeded; all 21 job steps passed. Debug APK artifact `PKAdventure-debug-apk` ID `17372691308` is available (58,884,533 bytes; SHA-256 `61dfbfc02aacaad538095b4762c2213d6bc84732975aae779a5ac7edbde63dc0`; expires 2027-01-03). This is not a release-signed APK.
- [x] Inspected owner release run `50641775336` and its job logs. Signing preflight failed because the supplied `PK_ADVENTURE_KEYSTORE_BASE64` secret is not valid Base64 (`base64: error: invalid input`). No keystore values or passwords were exposed. Release APK/AAB export steps were skipped.
- [x] Corrected release workflow audit control: startup/project audit now runs only after signing preflight and prior steps succeed, avoiding a misleading secondary “missing startup logs” failure when signing stops the job. Commit: `acf77ce518a375aa2a9c35b693f93cea4659533a`. This workflow-only change does not alter gameplay.
- [ ] CI validation for commit `acf77ce518a375aa2a9c35b693f93cea4659533a` is pending at ledger update time.

## Updated status

- Last commit: `acf77ce518a375aa2a9c35b693f93cea4659533a`.
- Last successful Godot validation: run `50641775337` on commit `12a25822fc6608094cb9f48d95dbdb0a9e11dd01`.
- Last successful Android debug build: run `50641775385` on commit `12a25822fc6608094cb9f48d95dbdb0a9e11dd01`; artifact `17372691308`.
- Latest owner release attempt: run `50641775336`, failed at signing preflight due to malformed Base64 secret; no signed APK/AAB.
- Gameplay remains frozen pending owner Redmi testing. No gameplay files were edited.

## Next 5 Tasks

1. Verify Godot and Android Actions triggered by commit `acf77ce518a375aa2a9c35b693f93cea4659533a`.
2. Re-run release workflow only after the owner corrects the existing keystore Base64 secret; do not generate or replace the signing identity.
3. Continue non-gameplay CI/security checks and record any newly evidenced fixes.
4. Review remaining AdMob/UMP implementation against pinned plugin API; keep runtime claims pending device verification.
5. Prepare Play Store privacy, data-safety, age-rating and listing checklist; no production ad IDs or billing changes.


## Verified progress — 2026-12-20 (Play release readiness preparation)

- [x] Added `docs/PLAY_STORE_RELEASE_CHECKLIST.md` covering permanent signing identity, store listing assets, privacy policy, Data safety, Ads declaration, target audience/age declarations, UMP/device QA, test-ad verification, internal testing and owner approval. The checklist explicitly marks itself as preparation only and records current blockers.
- [x] Added `tests/validate_play_store_checklist.py`, requiring 11 owner-controlled release gates and preventing the checklist from claiming production approval/readiness.
- [x] Wired the checklist validator into all three GitHub workflows: Godot validation, Android debug APK, and owner-signed Android release. Workflow commits: `2623b4de5f29b8f7943eaeb0f7f8eee93cc4bd7d`, `7f88252bd5907ffb919a267f800b84493494cf27`, `8a87db4ae371166397ce53b244d925c02c436638`.
- [ ] CI validation for the final workflow commit is pending. Latest observed run IDs before this ledger commit: Godot `50642434061` queued; Android debug `50642434067` pending; owner release `50642434043` queued. Earlier overlapping runs were cancelled by newer pushes; those are not validation successes.
- No gameplay files or gameplay behavior were changed.

## Current status update

- Last code/workflow commit before this ledger update: `8a87db4ae371166397ce53b244d925c02c436638`.
- New Play Store checklist and its static validator are committed and included in all CI workflows, but CI proof is pending.
- Existing owner signing secret blocker remains: prior release job reported malformed Base64 input. No new signing attempt can succeed until the owner securely corrects the existing secret; do not replace the keystore.
- Gameplay remains frozen pending owner Redmi testing.

## Next 5 Tasks

1. Confirm final CI runs execute the Play Store checklist validator successfully in Godot, debug APK and release workflows.
2. Inspect the latest Android debug artifact and permission report after successful CI.
3. Review privacy/age/ads declarations against the actual final SDK and data behavior; keep owner-supplied declarations pending.
4. Continue non-gameplay AdMob/UMP source and lifecycle audit; device runtime remains pending.
5. Retry owner-signed APK/AAB only after existing signing secrets are valid; retain the same signing identity.


## Verified progress — 2026-12-20 (Play checklist validator correction)

- [x] Investigated failed Godot run `50642454739` and Android APK run `50642454700` on commit `d88e5c2786398ccde351d93a5d4a076f0d2e9e8f`. Both reached the new Play Store checklist validator and failed because its broad substring check incorrectly treated the checklist's explicit "not ... ready to publish" disclaimer as an affirmative readiness claim. The preceding Android configuration and AdMob API checks passed.
- [x] Corrected `tests/validate_play_store_checklist.py` to reject only standalone affirmative approval/readiness declarations, allowing explanatory negative disclaimers. Commit: `f0f9fa0e55aed83e58546c6b0577a5ceff6135f1`.
- [x] Added regression assertions proving that an explicit "not ready to publish" disclaimer is allowed while a standalone "Status: ready to publish" declaration is rejected. Commit: `d1acd08dd2dc97b4f44638bbcb4fe7cd395125ce`.
- [x] Inspected owner-release run `50642454825`: signing preflight still fails because existing `PK_ADVENTURE_KEYSTORE_BASE64` is invalid Base64. No secret value was exposed and no signing identity was changed.
- [ ] Validation of the corrected validator is pending on latest commit `d1acd08dd2dc97b4f44638bbcb4fe7cd395125ce`: Godot run `50642622795`, Android debug run `50642622683`, owner release run `50642622847`. They were queued/pending at ledger update time. Runs on intermediate commit `f0f9fa0e55aed83e58546c6b0577a5ceff6135f1` were still in progress and may be superseded; do not count them as final proof.
- [ ] The previous Godot/Android failures on `d88e5c...` are recorded as failed validation attempts, not successful builds. Release run `50642454825` is blocked by signing preflight; no signed APK/AAB was produced.
- Godot dummy-renderer `mesh_get_surface_count` diagnostics and ObjectDB exit warning remain visible during headless smoke test; current startup audit classifies these as warnings requiring device investigation, not confirmed gameplay defects.
- No gameplay files or gameplay behavior were changed.

## Current GitHub Actions status

- Main branch latest commit: `d1acd08dd2dc97b4f44638bbcb4fe7cd395125ce`.
- Latest queued validation: Godot `50642622795`; Android debug `50642622683`; owner release `50642622847`.
- Last successful validation remains Godot `50640237829` and Android APK `50640237888` on commit `7e1e75a71fa96ee41e90a9a9444d27912f95d5b5`; this is older than the latest checklist changes.
- Latest owner release attempt failed before export due to malformed existing Base64 signing secret; release APK/AAB remains unavailable.

## Next 5 Tasks

1. Inspect the three latest Actions runs on `d1acd08dd2dc97b4f44638bbcb4fe7cd395125ce`; verify checklist validator and regression guards pass.
2. If Godot and Android debug workflows pass, inspect the newly produced APK and permission-audit artifacts for that exact commit.
3. Continue non-gameplay startup diagnostics review; classify dummy-renderer/ObjectDB messages without changing scenes or gameplay.
4. Continue source-only AdMob/UMP lifecycle and privacy-compliance review; physical-device verification remains pending.
5. Resume owner-signed APK/AAB workflow only after the owner securely corrects the existing keystore Base64 secret; never create or substitute a signing key.


## Verified progress — 2026-12-20 (Android permissions QA and documentation)

- [x] Corrected the README AdMob status: banner/interstitial lifecycle code is already present and source-checked; only physical-device runtime/placement/lifecycle verification remains. Clarified that the selected pinned wrapper does not expose the inspected UMP privacy-options-form API and that a compliant privacy-options/withdrawal route remains a release blocker where required. Commit: `649b23bdd59ed1dd59ece6d327542fb7fb6fc509`.
- [x] Refactored `tests/validate_apk_permissions.py` to expose a reusable `validate_permission_report()` policy function while preserving CLI behavior. The policy still requires INTERNET and rejects duplicate or unexpected sensitive permissions. Commits: `4c7ac264632941136ba3a05357d102697aa38059`, `ddf3fa644e1ad444534c7fe766bdb0306cfac5e8`, final parser expression correction `a071c2323d4ec5e8aaaa724c14686469091acec6`.
- [x] Added six unit tests for accepted baseline permissions, SDK-scoped permission syntax, missing/empty reports, missing INTERNET, duplicates, and sensitive permissions. Test file: `tests/test_android_permission_policy.py`; commit `f0c10086e9ee07afd674d67bd7435c90f4cc3e2f`.
- [x] Wired the permission-policy unit tests into Godot validation, Android debug APK, and signed-release GitHub Actions workflows. Workflow commits: `92851d7e21dca6e59b20acf9b1b4e3f5af3a6d2c`, `3e62b134132ed7c6378479fa2825cf69269dc914`, `968ce71a15e518eb69f90de74c93df96edb14b2b`.
- [ ] Final CI validation after the parser correction is pending; the parser correction is latest code commit `a071c2323d4ec5e8aaaa724c14686469091acec6`. Newer workflow runs are expected from this commit; do not mark the unit tests passed until their logs show all six tests pass.
- [x] Confirmed Godot validation run `50642649603` succeeded on commit `e04b214d7c106bc08ddffc7e2aa52e2fb1fe3aa9`; its Play Store checklist validator reported all 11 required gates present. This is not validation of the later permission-policy test changes.
- [x] Confirmed owner-signed release run `50642649684` failed at the signing preflight: existing `PK_ADVENTURE_KEYSTORE_BASE64` still returns `base64: error: invalid input`. No signing key was generated/replaced and no secret values were disclosed.
- [ ] Android debug APK run `50642649630` was cancelled after later commits superseded it; it did not produce a verified artifact for the latest code.
- No gameplay files, scenes, controls, rewards, levels, or balance were edited.

## Current status

- Latest main commit at ledger update: `a071c2323d4ec5e8aaaa724c14686469091acec6` (permission parser expression correction).
- Last successful Godot validation: `50642649603` on `e04b214d7c106bc08ddffc7e2aa52e2fb1fe3aa9`; later than prior validator fix but before the new permission unit-test integration.
- Latest Android debug artifact for the new commits: not yet verified.
- Release APK/AAB: blocked by malformed existing Base64 keystore secret.
- AdMob/UMP source API checks exist; runtime checks and privacy-options compliance remain pending.
- Gameplay remains frozen until owner Redmi testing and approval.

## Next 5 Tasks

1. Inspect Godot, Android debug and release Actions triggered by `a071c2323d4ec5e8aaaa724c14686469091acec6`; confirm the six permission unit tests pass.
2. If Android debug succeeds, inspect its exact-commit APK artifact and merged-permission audit output.
3. Resolve the UMP privacy-options/consent withdrawal requirement using only a documented supported API or a compatible approved wrapper approach; do not invent SDK methods.
4. Continue non-gameplay startup diagnostics and Android memory/performance preparation; no gameplay edits.
5. Resume owner-signed APK/AAB only after the owner securely corrects the existing keystore Base64 secret, retaining the same signing identity.


## Verified progress — 2026-12-20 (Android debug APK and merged manifest)

- [x] Latest Godot project validation on commit `ffb4979415610ae87c6f8704d4c4df7495a89152` completed successfully: run `50642887852`.
- [x] Android debug APK workflow on the same exact commit completed successfully: run `50642887838`; all job steps passed, including Godot import/scene smoke test, AdMob/config source checks, startup-log audit, Android Gradle template setup, SDK 36 configuration, APK export, archive/package/signature validation, merged-permission policy audit, and both artifact uploads.
- [x] Downloaded and inspected the actual APK artifact `PKAdventure-debug-apk` (artifact ID `17373440668`). ZIP contained `PKAdventure-debug.apk`, 159,210,430 bytes. Local SHA-256: `e13cc08f1290a6cbf0d34579cf7cab393a1abcd49df62ead5810d2f9083b0a65`. File utility recognizes it as an Android package. CI's `validate_apk.py`, `apksigner verify`, and aapt checks passed for package `com.pkadventure.game`, min SDK 24 and target SDK 36. This is a CI debug APK, not a Play Store release-signed APK.
- [x] Downloaded and inspected merged manifest permission audit artifact `PKAdventure-android-permission-audit` (artifact ID `17373480268`). Permissions observed: `AD_ID`, `ACCESS_NETWORK_STATE`, `INTERNET`, Google Play Services `AD_ID`, Android ad-services `AD_ID/ATTRIBUTION/TOPICS`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, and the app's `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. No CAMERA, RECORD_AUDIO, contacts, call-log, phone, location, SMS or external-storage permissions appeared. Policy audit passed. Ad/attribution identifiers are relevant to the final Play Console Data safety and Ads declarations; permissions alone do not establish data collection behavior.
- [ ] Owner-signed release run `50642887855` failed at `Configure owner release signing`: `base64: error: invalid input` while decoding the existing `PK_ADVENTURE_KEYSTORE_BASE64` secret. No signed release APK/AAB was produced. Preserve the existing signing identity.
- [ ] UMP privacy-options/consent withdrawal path remains unresolved for the pinned wrapper and requires documented compatible integration before release where applicable.
- No gameplay code, scenes, movement, controls, levels, rewards, enemies, progression or balance were changed. Gameplay remains frozen pending owner Redmi testing.

## Current GitHub Actions status

- Latest verified main code commit: `ffb4979415610ae87c6f8704d4c4df7495a89152`.
- Godot validation `50642887852`: success.
- Android debug APK `50642887838`: success; artifact IDs `17373440668` (APK) and `17373480268` (permission report), both not expired at verification time.
- Owner-signed release `50642887855`: failure at signing preflight due invalid Base64 input.
- Actual debug APK SHA-256: `e13cc08f1290a6cbf0d34579cf7cab393a1abcd49df62ead5810d2f9083b0a65`.

## Next 5 Tasks

1. Resolve the UMP privacy-options/withdrawal requirement with an officially documented compatible API/wrapper; add source-level tests for the selected path before integrating.
2. Review the merged manifest's ad identifier and ad-services permissions against the pinned Google Mobile Ads SDK's current policy/data disclosures; document exact data behavior rather than inferring from permission names.
3. Continue non-gameplay Android startup, memory and performance checks; classify headless renderer warnings without modifying gameplay scenes.
4. Re-run debug APK CI after any necessary technical changes and retain APK + merged manifest evidence for the exact commit.
5. Retry owner-signed APK/AAB only after the owner securely corrects the existing Base64 secret while preserving the same permanent keystore; no production ad IDs, billing, Play Console submission or rollout without owner approval.


## New technical work — 2026-12-20 (archive validation tests and exact UMP tag audit)

- [x] Refactored APK archive validation into importable `validate_apk_archive()`; preserves CLI checks and now explicitly rejects Windows-style backslash paths as well as absolute/traversal paths.
- [x] Refactored AAB archive validation into importable `validate_aab_archive()` with the same unsafe-path hardening and explicit malformed-ZIP errors.
- [x] Added `tests/test_android_artifact_validation.py`: nine unit tests cover valid APK/AAB archives, missing required files, duplicate ZIP entries, path traversal, and corrupt ZIP data.
- [x] Wired the new artifact-validation unit suite into Android debug and signed-release workflows, before artifact export.
- [x] Rechecked exact Poing Studios v4.3.1 tagged UMP GDScript files through the GitHub API. Confirmed the pinned wrapper does not expose privacy-options form or privacy-options requirement status methods. Confirmed native Google UMP Android API supports the native operation, but wrapper API does not expose it. v5 migration docs list these methods but v5 requires Godot 4.5+ and Next-Gen SDK, so it is not a safe drop-in upgrade for this Godot 4.3 project.
- [ ] New archive-validation tests and APK workflow after this commit require fresh GitHub Actions success before being marked CI-verified.
- [ ] UMP privacy-options route remains a release blocker until an officially supported v4-compatible wrapper or a separately reviewed native bridge is implemented and validated.
- Gameplay remains frozen; no gameplay scenes, controls, rewards, level logic, balance, or design changed.

## Current run checkpoint

- Previous verified code commit: `0abd5e0244807a2ef93ef813ddbe67930de6f7f0`.
- Godot validation run `50643392007`: success on `0abd5e0244807a2ef93ef813ddbe67930de6f7f0`.
- Android debug APK run `50643391996`: in progress when inspected; APK export/artifact steps pending.
- Android signed release run `50643391951`: failed at owner signing preflight; export steps skipped. Existing `PK_ADVENTURE_KEYSTORE_BASE64` remains invalid Base64. No secret value was accessed or disclosed.
- Next 5 tasks:
  1. Verify fresh CI run for the new APK/AAB archive unit tests.
  2. Inspect latest debug APK artifact and merged permission audit if the run succeeds.
  3. Continue a documented v4-compatible UMP privacy-options bridge investigation; do not upgrade plugin/Godot versions without a full compatibility plan.
  4. Add only non-gameplay startup/performance diagnostics that can be validated in CI.
  5. Retry owner-signed release only after the owner securely fixes the existing keystore Base64 secret, retaining the same keystore identity.


## New work — 2026-12-20 (repository secret-material guard)

- [x] Added `tests/validate_repository_secrets.py` to scan all Git-tracked files for private-key PEM headers, common GitHub/AWS/OpenAI/OpenRouter token signatures, and forbidden signing/credential file extensions.
- [x] Added six focused unit tests covering safe secret-name documentation and detection of private key material, GitHub token signature, AWS access key signature, keystore file extension, and OpenRouter key signature.
- [x] Added `docs/SECURITY_AUDIT.md` describing coverage and limitations; explicitly states the scanner does not inspect GitHub Actions secret values and is not a full secret-scanning service.
- [x] Wired the secret-material audit and its unit tests into Godot, Android debug and signed-release workflows.
- [ ] CI validation for the new security guard is pending on the current commit.
- [ ] New APK/AAB archive validator suite is also pending fresh CI success.
- [ ] UMP privacy-options API remains unavailable in pinned Godot 4.3 v4.3.1 wrapper; do not upgrade to v5 without Godot 4.5+ migration plan.
- Gameplay freeze preserved; no gameplay source, scene, level, controls, rewards, enemy, progression or balance edits.

## Current Actions checkpoint

- Main commit before this change: `f75c9d60bd91366f3eecdf14ab8554549007577d`.
- Godot validation on that commit: `50643577664` success.
- Android debug run `50643577551`: in progress at Android export template installation; new artifact-validation tests not yet reached.
- Signed release run `50643577595`: in progress at export template installation when last inspected. Previous run `50643391951` failed at owner signing preflight with `base64: error: invalid input`; no release artifact.
- Next 5 tasks:
  1. Verify new APK/AAB archive unit suite in CI and inspect actual artifact file layout.
  2. Verify the repository secret-material audit passes all three workflows.
  3. Add a non-gameplay project-footprint/performance baseline report with transparent measurements (no unverified device-performance claims).
  4. Continue v4-compatible UMP privacy-options/native-bridge feasibility review and tests; keep consent fail-closed.
  5. Revisit owner-signed release only after the existing keystore Base64 secret is corrected securely, preserving signing identity.


## Follow-up — 2026-12-20 (secret-audit regression test correction)

- [x] Inspected exact CI logs for commit 206c008a0e74af407edd1e0041aeb3b5ec559a67. Godot import, scene smoke test, AdMob/API checks, Android config, Play checklist, six permission tests, repository scan (37 tracked files), and six original secret-audit tests passed.
- [x] Identified the new >2 MB regression test used an AWS-like value that did not match the scanner pattern. Replaced the fixture with a valid OpenRouter signature beyond the 2 MB boundary; scanner implementation remains unchanged.
- [ ] Re-run CI for corrected test; do not count the failed seven-test suite as passed.
- [ ] Godot run 50644044279 failed only at test_scans_credentials_after_two_megabytes; Android APK run 50644044313 reached the same source-check failure, so APK export was skipped. Owner release run 50644044299 failed at Configure owner release signing due malformed existing Base64 secret; no release artifact.
- [ ] APK/AAB archive tests are not proven by this run because the workflow stopped earlier in the same test step.
- Gameplay remains frozen; no gameplay files changed.

## Current checkpoint
- Main commit: 206c008a0e74af407edd1e0041aeb3b5ec559a67.
- Next: verify corrected secret-audit test; verify APK/AAB tests; inspect next debug APK and permission artifact; continue performance/startup and UMP compatibility work; retry signing only after owner securely corrects the existing keystore Base64 secret.


## CI follow-up — 2026-12-20 (large-file fixture self-detection)

- [x] Inspected the completed workflows for commit `dc24df087525561fb2aa0aad260f702edebffb3a`: Godot run `50644218972` and Android debug run `50644218987` both failed in the combined source-check step; no debug APK artifact was produced. Release run `50644218983` failed before export because the existing owner keystore Base64 secret is malformed; no release APK/AAB was produced.
- [x] Diagnosed the corrected >2 MB regression fixture: the test constructed a complete credential signature as one literal in the tracked test source, so the repository-wide secret scanner detected the test fixture itself. The test should construct the same runtime byte sequence from split literals so the scanner validates behavior without storing a scanner-matching token signature in source.
- [ ] Fixture self-detection correction and next CI validation are pending. Do not mark the seven-test security suite or APK/AAB artifact suite as passed yet.
- [ ] Godot and Android job logs also show 93 dummy-renderer/exit diagnostics during headless smoke testing; the workflow classifies these as warnings for target-device investigation, not confirmed runtime defects. No gameplay scene/source edits are authorized.
- [ ] Owner signing remains blocked by invalid Base64 in the existing keystore secret; preserve the current signing identity.
- Main commit at this checkpoint: `dc24df087525561fb2aa0aad260f702edebffb3a`.


## Immediate follow-up — 2026-12-20

- [x] Commit `7a48de87a4696fd66ff1febaf7e16fd6e167e26a` split the short OpenRouter fixture, but follow-up inspection found the >2 MB fixture still contained the complete signature as a contiguous literal. This is corrected in the next commit; prior commit is not treated as validated.
- [ ] Re-run the security scanner and seven unit tests through GitHub Actions after the complete fixture split.
- Godot run `50644218972` and Android debug run `50644218987` failed in the source-check step; Android APK export did not occur. Release run `50644218983` failed at existing owner keystore Base64 decoding.


## CI diagnosis and correction — 2026-12-20

- [x] Inspected Godot validation run `50644424162` log. Six permission tests passed; tracked repository scan passed for 37 files; six other secret-audit tests passed. The seventh large-file test failed because its token-like value immediately followed an `x` word character, so the scanner's intentional leading word-boundary did not recognize the token. This is a test-fixture boundary issue, not evidence of scanner truncation.
- [x] Corrected the fixture by adding a delimiter space before the runtime-constructed signature. No scanner rule was weakened and no production/gameplay files were changed.
- [ ] New CI must verify the corrected seven-test suite; do not mark it passed until Actions confirms.
- [ ] Android debug run `50644424149` was still installing Android SDK when inspected; release run `50644424106` was still installing export templates. Artifact outcome pending.
- [ ] Existing owner release signing remains blocked by malformed Base64 keystore secret, previously confirmed; preserve current signing identity.
- Gameplay freeze preserved.
- Main commit before correction: `3286b4a33fffc923d921a67ab858d736ab288b27`.


## Latest verified checkpoint — 2026-12-20 (secret-audit CI and debug APK)

- [x] Corrected the >2 MB secret-audit test fixture by placing a non-word delimiter before the runtime-constructed token pattern; scanner rules were not weakened. Commit: `3ca9cc4b4aaf6765945324cf628861bffe20ccd3`.
- [x] Godot validation run `50644528047` succeeded on this exact commit; all 14 steps passed, including project import, scene smoke test, actual startup-log audit, seven secret-audit tests and source archive upload. Source artifact: `17373428229`.
- [x] Android debug APK run `50644527963` succeeded on the same commit; all 24 steps passed, including Android Gradle template setup, SDK 36 configuration, APK export, archive/package/signature checks, merged-manifest permission audit and uploads.
- [x] Latest debug APK artifact: `PKAdventure-debug-apk`, ID `17373571815`, artifact archive size 57,884,478 bytes, SHA-256 `290eb2fc36ac5fe4b620b5763501e44243055c5fd7265dc605931f61f5dd730d`, expires 2027-01-03. CI debug-signed only; not a release APK.
- [x] Permission audit artifact `17373357618` uploaded for the exact same commit. This confirms the validator ran; review of the report contents is still separate from runtime privacy/data-safety validation.
- [ ] Owner release run `50644528053` failed at `Configure owner release signing`: existing `PK_ADVENTURE_KEYSTORE_BASE64` is invalid Base64 (`base64: error: invalid input`). All release export steps were skipped; no signed release APK/AAB exists.
- No gameplay code, scenes, movement, controls, levels, rewards, enemies, progression, UI or balance were changed.

## Remaining-work register (owner's 17-item plan)

The CI fixture correction and exact-commit Godot/debug APK validation above complete one previously open technical item. It is now recorded only under Completed Tasks and is not repeated in this open list. The 16 items below remain open:

1. [ ] Investigate a Godot 4.3-compatible, officially supported UMP privacy-options integration; do not invent methods or upgrade the pinned plugin blindly.
2. [ ] Implement a supported privacy-options / consent-withdrawal route if the compatibility investigation confirms a safe path.
3. [ ] Add automated tests for consent state, fail-closed behavior and privacy-options availability.
4. [ ] Verify Google Ads / Android AdServices data behavior and document accurate Play Console data-safety disclosures.
5. [ ] Verify banner and interstitial display, lifecycle and placement on a physical Android device.
6. [ ] Verify rewarded-ad completion callbacks and reward-grant guarding on a physical device.
7. [ ] Verify consent gating, denial, withdrawal and offline/error edge cases on device.
8. [ ] Verify ad lifecycle across app pause/resume, navigation and repeated scene entry; keep production ads disabled pending owner approval.
9. [ ] Investigate headless dummy-renderer / ObjectDB warnings and determine whether they have any device-runtime significance, without changing gameplay scenes.
10. [ ] Add or run non-gameplay Android startup, memory and performance diagnostics with measured evidence; do not claim device performance before measurement.
11. [ ] Owner installs and tests the current debug APK on Redmi Android 15; record actual launch, screen, touch and runtime results. Gameplay remains frozen until this test.
12. [ ] Owner securely corrects the existing keystore Base64 GitHub Actions secret while preserving the same signing identity; never share the secret or password in chat.
13. [ ] Run and verify the owner-signed release APK workflow after the signing secret is corrected.
14. [ ] Run and verify owner-signed Play Store AAB export, bundle structure, package metadata and signature.
15. [ ] Complete Play Store listing, privacy policy, Ads declaration, Data safety, target-audience and content-rating declarations using verified app behavior.
16. [ ] After technical gates and owner gameplay approval, perform final release QA and deliver the correctly signed final APK/AAB; no Play submission or rollout without explicit owner approval.

## Current exact checkpoint

- Main branch commit: `3ca9cc4b4aaf6765945324cf628861bffe20ccd3`.
- Godot validation: `50644528047` success.
- Android debug APK: `50644527963` success; artifact `17373571815`.
- Owner release: `50644528053` failed before export due to invalid existing keystore Base64 secret.
- Completed in this checkpoint: one previously open CI-validation item.
- Open items in the owner 17-item plan after that completion: 16.
- Owner Redmi gameplay test remains a mandatory later gate; all gameplay changes remain frozen.


## Authoritative task tracker — VERSION 1.3 — 2026-12-20

This section supersedes earlier "17-item plan" and "16 items remain" snapshots above. Task accounting follows the owner's 17-task master command. Two tasks are now fully satisfied by committed source-audit documentation and native implementation plus CI evidence; they are removed from the open list. Historical entries above are retained as audit history, not current status.

### Completed tasks in VERSION 1.1

- [x] TASK 01 — UMP compatibility investigation completed. Evidence: `docs/ADMOB_PLUGIN_API_AUDIT.md` documents the exact pinned Poing Studios v4.3.1 source files and supported UMP methods; confirms absence of privacy-options form/status APIs; records native Google UMP API capability and explains why v5 is not a safe Godot 4.3 drop-in. Existing CI API-compatibility checks were wired into Godot and Android workflows and passed in runs `50633494184` and `50633494165`. No unsupported method was introduced. This task is now removed from Remaining Tasks.
- This is a documentation/source compatibility investigation only. It does not implement privacy options and does not prove native runtime consent behavior.

- [x] TASK 02 — Privacy Options Implementation completed on candidate commit `2a76b5b64f9552921303e01c100a731323194529`. Added `scripts/android/PKPrivacyOptionsPlugin.java` using Godot 4.3 plugin v2 and Google UMP 3.2.0; integrated it into the flattened Android Gradle template; exposed requirement status, `canRequestAds()`, user-action-only privacy form display and completion/error callback; wired fail-closed ad gating and ad cleanup after consent withdrawal; added an Android-only Privacy Options button in the pre-game start menu when UMP reports REQUIRED. Evidence and runtime boundary are documented in `docs/UMP_PRIVACY_OPTIONS_BRIDGE.md`.
- Godot validation run `50647655588` succeeded. Android APK build run `50647655584` succeeded, including actual Godot 4.3 Android Java compilation, Gradle/template integration checks, final APK package/signature validation, merged-manifest verification of `org.godotengine.plugin.v2.PKPrivacyOptions`, DEX verification of `PKPrivacyOptionsPlugin`, and artifact upload. Debug APK artifact `17374692854`, 57,885,589 bytes; contained APK 159,216,372 bytes; SHA-256 `18d4348694982e0c40b9442e131073b09484d39f0892e6e7ddbbc3fdc946c6cb`.
- This verifies implementation, compilation, packaging and callback wiring; it does not claim physical-device form presentation/withdrawal behavior. Redmi runtime consent edge cases remain in TASK 07 / TASK 11.
- Gameplay movement, jump, touch controls, levels, coins, rewards, enemies, progression and gameplay HUD were not changed. The new entry point is confined to the pre-game start menu.

- [x] TASK 03 — Consent Automated Tests completed on candidate commit `d26bbb81f8eef124bf6d54fb5c9abe61b78b3961`. Added pure decision logic in `scripts/consent_policy.gd`, used by AdsManager, and a headless GDScript suite `tests/test_consent_policy.gd` with 15 cases covering accepted permission, denied/no ad permission, unknown, offline/update failure, missing bridge, privacy-options REQUIRED/NOT_REQUIRED/UNKNOWN, and initial consent form availability.
- Wired the 15-case test script into both Godot and Android workflows. Godot validation run `50648998689` passed; its log records all 15 PASS results. Android APK run `50648998727` passed and ran the same consent policy test suite before export; APK archive/package/signature checks and UMP manifest/DEX checks also passed.
- Android debug APK artifact `17374888035`, 57,889,193-byte artifact ZIP; contained APK 159,220,256 bytes; SHA-256 `a134a0ae25013dbc2d096ff882e6ab444a476dc1b0d36f453070f4b317b64e80`. CI debug-signed only, not owner-signed.
- Denial is tested as UMP `canRequestAds() == false`; no assumption is made that UMP has a standalone DENIED consent-status enum. Offline/update failure and unavailable bridge remain fail-closed.

### Current authoritative totals

- Initial completed tasks: 18
- Newly completed through VERSION 1.3: 3
- Total completed: 21
- Initial remaining tasks: 17
- Remaining tasks now: 14
- Owner gameplay testing remains a separate required gate and is not counted as completed.

### Remaining tasks — VERSION 1.3 (14)

1. [ ] TASK 04 — Google Ads Data Safety Audit: inspect pinned Google Mobile Ads SDK behavior, advertising identifier and AdServices use; document verified data behavior for Play Console disclosures.
2. [ ] TASK 05 — Banner and Interstitial Runtime Verification: verify load/display, lifecycle, placement, duplicate prevention and navigation behavior on a physical Android device; prepare reproducible Redmi test steps.
3. [ ] TASK 06 — Rewarded Ads Verification: verify load, earned-reward callback, exactly-once reward guarding and no reward on failure; add automated tests and device test plan.
4. [ ] TASK 07 — Consent Edge Case Verification: verify denied/withdrawn consent, offline/network errors, first/repeat launch and app restart; preserve fail-closed behavior.
5. [ ] TASK 08 — Ad Lifecycle Verification: verify pause/resume, scene navigation, repeated scene entry, reload, duplicate prevention and memory/lifecycle behavior; production ads stay disabled pending owner approval.
6. [ ] TASK 09 — Godot Headless Diagnostics: classify dummy-renderer, mesh and ObjectDB warnings as headless-only or potentially runtime-relevant using evidence; do not modify gameplay scenes.
7. [ ] TASK 10 — Android Performance Diagnostics: collect startup, memory, APK size, resource-loading and crash evidence; no physical-device performance claims without measurement.
8. [ ] TASK 11 — Owner Redmi Device Testing: owner installs current debug APK on Redmi Android 15 and reports launch, screen, touch and runtime results; keep gameplay frozen until owner approves.
9. [ ] TASK 12 — Existing Keystore Secret Correction: owner securely corrects Base64 encoding of the existing keystore secret while preserving signing identity; never request secret/password in chat.
10. [ ] TASK 13 — Signed Release APK: after owner secret correction, export and verify owner-signed APK package, archive and signature; upload artifact.
11. [ ] TASK 14 — Signed Play Store AAB: after signing is available, export and verify AAB integrity, metadata, manifest, ABIs, resources and signature; upload artifact.
12. [ ] TASK 15 — Play Store Listing and Policy Preparation: prepare accurate listing, screenshots, privacy policy, Ads declaration, Data Safety, target audience and content-rating materials based on verified app behavior.
13. [ ] TASK 16 — Final Release QA: run Godot, Android, signed APK/AAB, permission, consent and security checks; include owner gameplay approval before final release QA is accepted.
14. [ ] TASK 17 — Final APK/AAB Delivery: provide final owner-signed APK/AAB, verify signatures and SHA-256, publish release artifacts and provide download links; no Play Store publication without explicit owner approval.

### Current verified CI / release checkpoint

- Main branch after TASK 02 merge: `a846fd509b5a83b0b816e50ac82dc753b12826f7`; TASK 03 candidate commit: `d26bbb81f8eef124bf6d54fb5c9abe61b78b3961`.
- Godot validation run `50648998689`: success; all 15 consent-policy cases passed.
- Android APK run `50648998727`: success; all 15 consent-policy cases passed, Android template/native bridge compiled, APK archive/package/signature checks passed, merged manifest and DEX plugin checks passed, and artifacts uploaded.
- Debug APK artifact `17374888035`, artifact archive size 57,889,193 bytes; APK size 159,220,256 bytes; SHA-256 `a134a0ae25013dbc2d096ff882e6ab444a476dc1b0d36f453070f4b317b64e80`. CI debug-signed only, not a release APK.
- TASK 02 and TASK 03 are removed from the remaining list. Current total: 21 completed / 14 remaining (VERSION 1.3).
- Owner release run `50648653927` failed at signing preflight because existing `PK_ADVENTURE_KEYSTORE_BASE64` is invalid Base64; no signed release APK/AAB produced.
- Actual UMP form presentation and consent withdrawal have not been physically exercised; remain in TASK 07 / TASK 11.
- No gameplay controls, levels, coins, rewards, enemies, progression or gameplay HUD were changed. Privacy Options entry point is only in the pre-game start menu.


## Continuation checkpoint — 2026-12-21 (latest main CI and ad lifecycle guards)

- Main code commit inspected: `baf568a180eed55b8d7f7bc6d14fa75a32025170` — test-only change strengthening AdMob lifecycle source guards in `tests/validate_ads.py`. No gameplay code or assets changed.
- [x] Godot validation run #279 (`50831152234`) passed all 15 job steps on that commit, including Godot 4.3 import, main-scene smoke, UMP consent policy tests, gameplay/monetization source checks, actual startup-log audit and source artifact upload.
- [x] Android Debug APK run #274 (`50831152187`) passed all 27 job steps on that commit, including Gradle/SDK 36 configuration, Android export, APK archive/package/signature validation, native UMP bridge packaging, permission audit and artifact uploads.
- Latest Debug APK artifact: `PKAdventure-debug-apk`, ID `17451161077`, archive size 57,889,251 bytes, SHA-256 `8c19e99d2987772aa7c754d5108b81008dd5c4f506f3c1b8c6951c037ef5b20a`, expires 2027-01-04. This is CI debug-signed only; it is not the owner-signed release.
- Permission audit artifact: ID `17449673569`, 379 bytes, SHA-256 `b54f13c49e1bc7f28995106079574038c22fd375bafbca4eaa9b9e8693ea4061`.
- [x] Added `docs/ANDROID_ADMOB_DEVICE_TEST_PLAN.md` (commit `9ab0591cbc08a08b449f6e3d45769fc575cf9f89`) with reproducible Redmi checks for UMP, offline fail-closed behavior, banner/interstitial placement, rewarded +50 exactly-once behavior, privacy withdrawal, app lifecycle and crash/touch/audio observations.
- [x] The new source guards assert rewarded-ad duplicate-callback protection, interstitial per-level duplicate prevention, dismissal/failure cleanup, consent-withdrawal cleanup and exit-tree release. Latest Godot and Android workflows passed these guards.
- [ ] Physical-device ad/UMP runtime verification remains open. Source guards and CI do not prove actual ad rendering, UMP form behavior, callbacks or lifecycle on Redmi.
- [ ] TASK 04 Data Safety audit is documented in `docs/GOOGLE_ADS_DATA_SAFETY_AUDIT.md`, including exact merged APK permission observations and explicit SDK-version/runtime-capture limitations. It is suitable as a draft evidence record, not a final submitted Play Console declaration; packet capture/runtime API tracing and owner declaration remain pending.
- [ ] Owner release run #42 (`50831152276`) failed at `Configure owner release signing`; exact diagnostic: `base64: error: invalid input`. APK/AAB export and all subsequent verification steps were skipped. No owner-signed release artifact exists. Preserve the original key; do not bypass validation or generate a replacement.
- Current release secret action remains owner-only: correct the existing `PK_ADVENTURE_KEYSTORE_BASE64` value using the original keystore, without sharing the key/password in chat.
- No physical Redmi testing, owner-signed APK/AAB, Play Console submission or Play Store publication is claimed.


## QA coverage follow-up — 2026-12-21

- [x] Added static regression assertions to `tests/validate_ads.py` for the actual player-facing Privacy Options button: Android-only visibility gated by UMP REQUIRED status, signal connection, button callback, native privacy-form invocation, and rewarded-ad menu load/failure state wiring.
- Test change commit: `167035a9411b4fa1b5a13f1cdce17ddd792c9a62`.
- [ ] CI for this newest test-only commit has not yet produced a run/status in the connector evidence. Previous successful Android/Godot runs apply to parent code commit `baf568a180eed55b8d7f7bc6d14fa75a32025170`, not this new test commit. Do not claim the new assertions passed until a workflow executes.


## Latest CI recheck — 2026-12-21

- New test commit `167035a9411b4fa1b5a13f1cdce17ddd792c9a62` now has Godot project validation run #283 (`50832176792`) completed SUCCESS. The run passed Godot import, game scene smoke test, UMP policy tests, source checks, startup log audit, and archive upload.
- Android APK workflow run #278 (`50832176853`) was cancelled; its job was explicitly re-run using GitHub Actions job retry (job `156882172787`). The retry was accepted; completion is not yet confirmed here.
- Owner Release run #46 (`50832176912`) failed at owner signing setup before export. Log confirms `base64: error: invalid input` while decoding the existing `RELEASE_KEYSTORE_BASE64` secret. This is the same invalid original-key Base64 blocker; no key was generated or replaced.
- No owner-signed APK/AAB exists from this run. Android runtime/Redmi, packet capture, Play Console declarations and publication remain pending.


## Android build retry update — 2026-12-21

- The cancelled Android APK job from run #278 (`50832176853`) was re-queued successfully via GitHub Actions job retry. Latest observed run state: `queued`; no successful completion or artifact has been verified yet.
- Godot Validation #283 remains successful.
- Owner Release #46 remains failed at Base64 decoding of the existing owner keystore secret. No replacement key was created.
