# PK-Adventure Development Status

Last inspected: 2026-12-20
Repository: https://github.com/pankajdabhi308-tech/PK-Adventure
Branch: main

## Latest development
- Latest gameplay change: 39306f1e95d68e9c436d2abb2a91ad6e54495be5 — added right-side touchscreen drag camera orbit and pitch control, plus desktop right-drag support.
- Automated source test update: 870d3a0df4a4e126ee4cf28bd17286606b868753 — added assertions for touch-camera input and pitch clamping.
- Godot validation #104 (run 50620690178), #105 (run 50620696902), and #106 (run 50620718507) completed successfully. Their Parse/import, main-scene smoke test, gameplay source checks and source archive steps all passed.
- Previous verified Godot validation #102, run ID 50617441724, and Android Debug APK build #97, run ID 50617441704, passed on commit 81487b1289fe718f0c543f6d41d32fa627065949. New Godot validations #104–#106 passed for the touchscreen camera change; Android APK build #101 (run 50620718495) subsequently passed all steps, including export, APK integrity/package/signature verification and artifact upload.
- Previous Debug APK artifact: PKAdventure-debug-apk, artifact ID 17361664488, size 23,916,678 bytes, SHA-256 70ce60d0627f01ded9ce4b462c2db4d2ce7b30b44bccdb809bea650c4f06507f; expires 2027-01-03.
- Package ID: com.pkadventure.game; versionName 1.0.0; versionCode 1.

## Autonomous development reliability
- Added `AUTONOMOUS_DEVELOPMENT.md` in commit b4235ae81e7ffd1e43ae1d695f67b36ee2c3d490. It defines a non-stalling task cycle, bounded retries, blocker isolation, evidence-based statuses, and security/release gates. It does not claim background execution or bypass owner/device/legal approvals.

## Gameplay / QA
- ✅ Verified Complete: Godot 4.3 headless import/validation and main-scene smoke test on the previously verified source commit.
- ✅ Verified Complete: automated source checks for the currently implemented progression and gameplay source markers on the previously verified source commit.
- ✅ Verified Complete: automated Godot validation and gameplay source assertions passed for the new right-side touchscreen camera drag/orbit and pitch clamp in validation #104–#106. This verifies source/import/smoke checks, not real phone ergonomics.
- 🔍 Needs Testing: actual gameplay feel, visual quality, mobile touch ergonomics, camera feel, frame rate, audio and stability on physical Redmi Android 15.
- 🔍 Needs Testing: automated source/static checks and headless startup do not prove every gameplay feature behaves correctly on a phone.
- Existing game contains three stages, a hero, third-person camera, movement buttons, coin collection, hazards, patrol enemies, lives/game-over, pause/restart, progress saving, timer/best-time and generated audio hooks. Feature presence is not equivalent to complete physical-device QA.

## Owner-signed release gate
- ⏳ Original owner-signed Release APK is blocked by the existing private GitHub secret PK_ADVENTURE_KEYSTORE_BASE64. The previous Release workflow run #4, ID 50593177683, failed at "Configure owner release signing" with the exact non-secret diagnostic: `base64: error: invalid input`.
- Required secrets are non-empty, but the Base64 value is malformed or contains non-Base64 data. GitHub does not return secret values, so the assistant cannot inspect or repair it.
- The workflow already strips whitespace and line breaks before strict Base64 decoding. Do not ignore invalid characters, bypass validation, or generate/substitute a new signing key.
- Preserve the original owner JKS and signing identity. Once the previously communicated owner-side secret correction is made, rerun the release workflow and verify keystore alias, APK integrity, package ID, signer certificate and artifact.
- Do not send keystore, password, alias or Base64 text in chat.

- Latest documentation-only workflow runs triggered by the autonomous protocol commit are queued; they do not change game binaries.

## Remaining delivery
- ✅ Verified Complete: Android Debug APK build #101 (run 50620718495) passed export, APK archive/package/signature checks and upload. Artifact ID 17364006766; size 23,917,093 bytes; SHA-256 7deec6ea23aa2e8b1ba9bfddd60bb121646ffb25574c7f4ed009e6a18ad0f9ef; expires 2027-01-03. This is CI debug-signed, not owner-signed.
- ⏳ Produce an owner-signed Release APK using the original signing identity.
- ⏳ Verify the release APK ZIP integrity, package ID, signer certificate and uploaded artifact.
- 🔍 Needs Testing: install and test on Redmi Android 15; compare signer certificate with any prior owner-signed installation before updating.
- ⏳ Prepare Play Store listing, privacy/data-safety declarations, screenshots, Android App Bundle/release requirements and owner legal/account approvals. No Play Store publication or revenue is claimed.

## Honest release gate
A successful Debug APK is not a signed Release APK. Do not claim final release readiness, Play Store readiness, device compatibility or income until corresponding verification is complete.

## V3 resume check — 2026-12-20

- Latest inspected main commit: `a86469225a99d4bf4af2791098f7647431c9b39e` (autonomous continuation policy V2). No game source was changed in this documentation/policy commit.
- `AUTONOMOUS_DEVELOPMENT.md` was re-read and the V2 mandatory continuation policy was confirmed present.
- ✅ Verified Complete: Godot validation workflow #111, run `50621012370`, on commit `a86469225a99d4bf4af2791098f7647431c9b39e`. Import, main-scene smoke test, required-file checks, gameplay source checks and source archive upload all succeeded.
- ✅ Verified Complete: Android Debug APK workflow #106, run `50621012363`, on the same commit. Godot import, smoke test, Android export, APK archive/package/signature verification and artifact upload all succeeded.
- Debug APK artifact: `PKAdventure-debug-apk`, artifact ID `17364590282`, size 23,917,100 bytes, SHA-256 `420835a4485ec947d2fffa4a42f9546c6fd0eea842c167132dc97a178e14fdd4`, expires 2027-01-03. This remains CI debug-signed, not owner-signed.
- Source artifact: `pk-adventure-source`, artifact ID `17364281231`, size 10,437 bytes, SHA-256 `996c77e1ce170901518ffd8e7f64e578dca5560577a0f811ba98f98595c64307`, expires 2027-03-20.
- 🔍 Needs Testing: gameplay visuals, touch ergonomics, camera feel, frame rate, audio, save/restore and stability still require physical Redmi Android 15 testing.
- ⏳ Pending: original owner-signed Release APK remains blocked by the previously recorded malformed Base64 content in private secret `PK_ADVENTURE_KEYSTORE_BASE64`. Do not read or reveal secret values, bypass validation, or replace the original key.
- ⏳ Pending: Play Store preparation and publication approvals remain outstanding. No physical-device test or Play Store publication is claimed.

## Save-system hardening — 2026-12-20

- Change commit: `3eef928c0a301b35cc58190b75d2f717716147f2` — save loader now attempts to quarantine malformed ConfigFile data under a timestamped `.corrupt-*` path rather than silently overwriting it; save/rename failures emit explicit errors.
- Test commit: `1f7fe5c75e4731e7b51c8e46ee00c4d66e683bc3` — static source assertions added for the quarantine path and save error reporting. These assertions are committed but have not yet been observed passing in a workflow for this exact test commit.
- 🔍 Needs Testing: Godot validation run #113, ID `50621211463`, completed successfully on game-fix commit `3eef928c0a301b35cc58190b75d2f717716147f2`. Godot 4.3 import, main-scene smoke test, required files, then-current gameplay source checks, and source archive upload passed. Source artifact ID `17363564557`, SHA-256 `632f7ef84ad8ab94f32335586682f6a58f93f1826f315150dc1e0b87a8a6e592`. Because this run's head SHA predates the test-only commit, it does not verify the newly added assertions.
- 🔍 Needs Testing: Android Debug APK workflow #108, run ID `50621211316`, is still in progress at Godot Android export-template installation; APK export and verification have not yet run.
- ⏳ Pending: owner-signed Release APK remains blocked by the existing malformed Base64 keystore secret previously recorded above.
- 🔍 Needs Testing: no physical Redmi Android 15 gameplay test has been performed; source checks and headless startup are not a substitute.

## Environment visual improvement and latest CI — 2026-12-20

- ✅ Verified Complete: Android Debug APK workflow #110, run `50621279539`, passed Godot import, main-scene smoke test, debug export, APK archive/package/signature verification and upload on commit `d8aa1515e49c9e35d3da29864cd394530de695cf`. Artifact `PKAdventure-debug-apk`, ID `17363679923`, size 23,918,121 bytes, SHA-256 `3c3ebeb3bf84230d9a06ac60812c4188a7818514981023d42ffdc9756dbb9f76`, expires 2027-01-03. This is a CI debug-signed APK, not owner-signed.
- Game source commit `de04d270cf2047c49ada5da7b13d8c22cfb0f4d3` adds four lightweight low-poly distant mountain silhouettes with pale summit details. These are decorative MeshInstances without added collision bodies, to improve scene framing while keeping collision cost low.
- Test source commit `90b9a735a27afcafe4a05740101555c7ae7e46db` adds source assertions for mountain helper and summit detail. These checks are not yet verified by a workflow for this exact latest test commit.
- 🔍 Needs Testing: Godot validation workflow #116, run `50621375727`, was queued; Android Debug APK workflow #111, run `50621375732`, had started. Their exact head SHA/results must be checked before marking the new mountain changes verified.
- 🔍 Needs Testing: no visual-quality, gameplay, touch-control, performance or stability claims are made from static source assertions. Actual Redmi Android 15 testing remains outstanding.
- ⏳ Pending: owner-signed Release APK still blocked by the previously documented malformed Base64 content in the existing private keystore secret. Preserve original signing identity; no replacement key.
- ⏳ Pending: Play Store assets, declarations, AAB/release validation and owner approvals.

## V3 continuation — camera-relative movement verification — 2026-12-20

- Latest gameplay commit: `67bbe992f7dd767e67dd5855db27530d712e07f0` — player movement direction is resolved against the third-person camera's horizontal basis, so movement input follows camera orbit rather than fixed world axes.
- Latest source-test commit: `962e88f3b5db6763c091f4e075f5e7c0a9f441e4` — added source assertions for camera-relative basis and horizontal movement projection.
- ✅ Verified Complete: Godot validation #119, run `50627017327`, passed on gameplay commit `67bbe992f7dd767e67dd5855db27530d712e07f0`.
- ✅ Verified Complete: Godot validation #120, run `50627025130`, passed on latest source-test commit `962e88f3b5db6763c091f4e075f5e7c0a9f441e4`; source artifact ID `17366900030`, size 11,340 bytes.
- ✅ Verified Complete: Android Debug APK build #114, run `50627017321`, passed on gameplay commit `67bbe992f7dd767e67dd5855db27530d712e07f0`; artifact ID `17366417444`, size 23,916,324 bytes.
- ✅ Verified Complete: Android Debug APK build #115, run `50627025192`, passed on latest source-test commit `962e88f3b5db6763c091f4e075f5e7c0a9f441e4`; artifact ID `17366661724`, size 23,919,312 bytes. This is CI debug-signed, not owner-signed.
- 🔍 Needs Testing: camera-relative movement feel, hero facing orientation, touch ergonomics and actual gameplay still require physical Redmi Android 15 testing; CI source/import/smoke checks do not prove touch behavior.
- ⏳ Pending: owner-signed Release APK remains blocked by the previously recorded malformed Base64 value in private secret `PK_ADVENTURE_KEYSTORE_BASE64`. Preserve the original signing identity; do not bypass validation or generate a replacement key.
- ⏳ Pending: physical-device QA and Play Store preparation/publication approvals.

## V3 continuation — hero facing improvement — 2026-12-20

- Gameplay commit: `312c8fb48ac08a9195ded5bdea0ccc67baca9691` — added smooth yaw interpolation so the cartoon hero turns toward the current movement direction.
- Test commit: `715e275dc664b2bacf959832791dfc3796637358` — added source assertions for movement-facing yaw and smoothed rotation.
- 🔍 Needs Testing: Godot validation #122 (run `50627171543`) and Android Debug APK build #117 (run `50627171509`) were queued for gameplay commit `312c8fb48ac08a9195ded5bdea0ccc67baca9691`.
- 🔍 Needs Testing: Godot validation #123 (run `50627178381`) and Android Debug APK build #118 (run `50627178422`) were queued for latest test commit `715e275dc664b2bacf959832791dfc3796637358`.
- Previous camera-relative movement evidence remains: validation #120 and Android Debug APK build #115 passed on test commit `962e88f3b5db6763c091f4e075f5e7c0a9f441e4`; see prior section for artifact IDs and sizes.
- 🔍 Needs Testing: visual/physical confirmation that turning the hero while the camera is parented to the hero feels stable is still required on Redmi Android 15. Source assertions do not prove in-device camera feel.
- ⏳ Pending: owner-signed Release APK remains blocked by the existing malformed Base64 content in private secret `PK_ADVENTURE_KEYSTORE_BASE64`; preserve the original signing key and identity.

## Android lifecycle recovery — 2026-12-20

- Gameplay commit: `f5516f4ac200983c9f518b0ad215b17747620fa6` — on Android application focus loss, release all virtual movement/jump actions and pause active gameplay. The pause control remains available to resume explicitly after returning, preventing stuck movement or gameplay continuing invisibly in the background.
- Source-test commit: `5cfd2062baeefb7a6bd71eea453c3b2ada87d825` — added static assertions for focus-loss notification handling, virtual action release and safe pause state.
- 🔍 Needs Testing: Godot validation #125 (run `50627369831`) and Android Debug APK build #120 (run `50627369888`) are queued/running for gameplay commit `f5516f4ac200983c9f518b0ad215b17747620fa6`.
- 🔍 Needs Testing: Godot validation #126 (run `50627374561`) is queued for source-test commit `5cfd2062baeefb7a6bd71eea453c3b2ada87d825`. Verify the actual run result before treating the new assertions as passed.
- Previous hero-facing checks are now confirmed: Godot validation #123 (run `50627178381`) and Android Debug APK build #118 (run `50627178422`) both completed successfully on commit `715e275dc664b2bacf959832791dfc3796637358`. This remains automated CI evidence, not physical camera/gameplay QA.
- 🔍 Needs Testing: focus loss, resume, multi-touch and stuck-input behavior still require physical Redmi Android 15 testing.
- ⏳ Pending: original owner-signed Release APK remains blocked by the previously recorded malformed Base64 content in private secret `PK_ADVENTURE_KEYSTORE_BASE64`; preserve the original signing identity and do not replace or bypass it.

## Verified Android focus-loss source checks — 2026-12-20

- ✅ Verified Complete: Godot validation #125, run `50627369831`, passed on gameplay commit `f5516f4ac200983c9f518b0ad215b17747620fa6`.
- ✅ Verified Complete: Godot validation #126, run `50627374561`, passed on test commit `5cfd2062baeefb7a6bd71eea453c3b2ada87d825`; the focus-loss and touch-release source assertions passed in the workflow.
- 🔍 Needs Testing: Android Debug APK build #120 (run `50627369888`) on `f5516f4ac200983c9f518b0ad215b17747620fa6` and build #121 (run `50627374574`) on `5cfd2062baeefb7a6bd71eea453c3b2ada87d825` were still in progress at the last status inspection. Do not treat either as passed until its final conclusion and artifact are checked.
- 🔍 Needs Testing: Godot validation #127 (run `50627394197`) and Android Debug APK build #122 (run `50627394166`) were triggered by this status-document update and were still in progress at the last inspection.
- ⏳ Pending: physical Redmi Android 15 testing remains required for background/resume, multi-touch, movement feel, screen scaling and performance.
- ⏳ Pending: owner-signed Release APK remains blocked by the previously recorded malformed Base64 content in the existing private secret `PK_ADVENTURE_KEYSTORE_BASE64`. Do not change or replace the owner's signing identity.
- Next independent task: inspect and strengthen automated save/progression behavior tests without altering the existing save format; then run Godot validation and Debug APK verification.


## V4 global Android delivery and save/progression QA — 2026-12-20

- Owner requirement clarified: PK-Adventure is intended as a free-to-play game for public worldwide distribution through Google Play, not a Redmi-only build. Redmi remains one QA target, not the compatibility limit.
- Compatibility target is now documented as a release gate: test a practical Android device/OS matrix, support the Android ABIs actually exported, validate small/normal/large screens and varied aspect ratios, and set the minimum Android version based on Godot 4.3 support and real QA. No software can guarantee every Android phone; unsupported OS versions, hardware, GPU drivers and memory limits must be disclosed. The current export preset enables only arm64-v8a, so broader 32-bit/other-ABI support is not yet established. iPhone/iOS is a separate port and is not included in the current Android project.
- Public Play Store release requires the owner's Google Play developer account, identity/verification, store listing, privacy/data-safety declarations, content rating, testing tracks and policy compliance. Account registration may involve a one-time fee and/or verification requirements; no account has been created or fee paid by the assistant. The game itself is planned as free-to-play; this does not mean publishing and maintenance are guaranteed to cost zero.
- Save/progression QA improvement: commit `f61d71b9c4c9b4017ec7277aaea793116bdc994d` adds assertions for clamped unlock/selection/score values, per-level best-time storage, only replacing best time with a faster run, locked-level selection rejection, final-level bounds and explicit corrupted-save/write failure handling. These are source-level invariants; runtime save/restore and corrupted-file recovery still need engine/device tests.
- Previously queued automation is now confirmed:
  - ✅ Verified Complete: Android Debug APK build #120, run `50627369888`, passed on gameplay commit `f5516f4ac200983c9f518b0ad215b17747620fa6`.
  - ✅ Verified Complete: Android Debug APK build #121, run `50627374574`, passed on test commit `5cfd2062baeefb7a6bd71eea453c3b2ada87d825`. Artifact `PKAdventure-debug-apk`, ID `17367100082`, 23,919,817 bytes, SHA-256 `352461492c0e17e472b4e3df58f07b259f053d1f22fa8ca45101e4b4e9b0d7a8`, expires 2027-01-03.
  - ✅ Verified Complete: Godot validation #127, run `50627394197`, passed on commit `6bec98d0e08e7e473b6a9f0f8e7661172790dbdf`.
  - ✅ Verified Complete: Android Debug APK build #122, run `50627394166`, passed on commit `6bec98d0e08e7e473b6a9f0f8e7661172790dbdf`. Artifact `PKAdventure-debug-apk`, ID `17365724512`, 23,919,824 bytes, SHA-256 `49cbc3719f0136da514d9ad113e9d85a8a53df3202d63a1b72663f36b3035d35`, expires 2027-01-03.
- 🔍 Needs Testing: the newly added save/progression assertions on commit `f61d71b9c4c9b4017ec7277aaea793116bdc994d` have not yet been verified by a workflow for that exact commit.
- 🔍 Needs Testing: worldwide Android compatibility, device GPU/driver behavior, touch layouts, performance, battery/thermal behavior and real save/restore remain unverified on a device matrix.
- ⏳ Pending: original owner-signed Release APK remains blocked by the existing malformed Base64 keystore secret recorded above; preserve the original signing identity.
- ⏳ Pending: Play Store account, developer verification, store assets, privacy/data-safety and content declarations, AAB/release checks and owner approvals.
- Next independent task: run Godot validation and Debug APK build on the new save/progression test commit, then inspect export configuration and CI verification for ABI/minimum-SDK coverage before expanding compatibility safely.


## Android ARM device coverage improvement — 2026-12-20

- Latest compatibility changes on `main`:
  - `b40e3f79be5b6fa299b1010ae59460ba1b965a02`: enabled both `armeabi-v7a` (32-bit ARM) and `arm64-v8a` (64-bit ARM) in the existing Godot Android export preset.
  - `f2407be30a690bcdf63856e62140be1b26c320f2`: added a source assertion that both ARM architectures remain enabled.
  - `d5527e6e4bc5af328f094a266d252b3a77170ff0`: strengthened APK archive validation to require both Godot Android runtime libraries.
- Rationale: wider Android hardware coverage than arm64-only. This does not prove every phone is supported; x86/x86_64 devices, Android API compatibility, GPU/driver differences, screen layouts and physical gameplay remain separate validation items. Multi-ABI APK size and actual export success must be checked by the newly triggered CI.
- Existing CI workflow review: Debug workflow performs Godot 4.3 import and scene smoke test, then APK archive integrity, package ID and Android signature checks. Its APK validator previously required only arm64; it now requires both ARM runtime libraries. Current release workflow remains manual and owner-signed; no signing identity was changed.
- On the previous save/progression test commit `f61d71b9c4c9b4017ec7277aaea793116bdc994d`, Godot validation #129 (run `50627604988`) passed. Debug APK build #129 (run `50627605035`) was still in progress at the last check.
- On status commit `a8f25920cb93ea8a190b324f0e9a721c56ce1298`, Godot validation #130 (run `50627621269`) passed. Debug APK build #130 (run `50627621170`) was still in progress at the last check.
- 🔍 Needs Testing: both-ABI export and APK contents on latest compatibility commits; wait for the newest Godot validation and APK build outcomes before marking complete.
- 🔍 Needs Testing: Android API minimum/target behavior and actual device compatibility across manufacturers/OS versions.
- ⏳ Pending: original owner-signed release remains blocked by the previously documented malformed Base64 signing secret. No replacement key or bypass.
- ⏳ Pending: Play Store owner account and verification, store listing, policy declarations, content rating, release AAB/signature validation and publication approvals.
- Next task: verify the newest multi-ABI APK build and artifact; then review Android manifest/API-level configuration and implement only changes supported by Godot 4.3 and CI evidence.

## Master-system continuation — 2026-12-20

- Latest main status inspected at commit `23fb92ee5bd03e1818d458aa49b4ba2c77ee5c62`; no restart or replacement of the existing project.
- ✅ Verified Complete: Godot validation run `50627714587` on `23fb92ee5bd03e1818d458aa49b4ba2c77ee5c62` completed successfully.
- ✅ Verified Complete: Android Debug APK run `50627714571` on the same commit completed successfully. The APK validator now requires both `lib/arm64-v8a/libgodot_android.so` and `lib/armeabi-v7a/libgodot_android.so`; job `android-apk` passed. Artifact `PKAdventure-debug-apk`, ID `17366548234`, size 47,654,023 bytes, SHA-256 `ef846361a2a7d4c0014179a5d4f2a55ec24aa0d6d14010ad7dea5fdbbd7c9256`, expires 2027-01-03. This is CI debug-signed and not an owner-signed release.
- Android multi-ABI source/export check is now verified by the successful workflow on the current main commit. It broadens ARM32/ARM64 coverage but does not establish compatibility with every Android phone or x86 devices.
- Monetization research: Google documents that Godot integrations are third-party wrappers around Google Mobile Ads SDK, not a Google-maintained official Godot plugin. Poing Studios plugin release `v4.3.1` provides a Godot 4.3 Android package and its versioned docs state Godot 4.2+, Android minSdk 24+, compileSdk 36+, Android Build Template installation and Gradle export are prerequisites. The current project export preset has `gradle_build/use_gradle_build=false`; these prerequisites must be implemented and CI-verified before ads can be enabled.
- Monetization implementation is not yet complete: no plugin binary/addon, AdMob App ID, production Ad Unit IDs, UMP configuration or ad runtime tests are present/verified. Keep production ads disabled; use Google test ads only during integration. Do not invent IDs or count test impressions as earnings.
- Next task: integrate a pinned Godot-4.3-compatible AdMob plugin release into the existing project, enable the required Android Gradle export/template and API configuration, add UMP consent gating, and add automated checks for test/production ID separation and rewarded-ad reward-on-earned-callback behavior. Preserve the existing project and both ARM ABIs. Build and verify the debug APK before proceeding to owner-provided AdMob IDs.
- External technical references: Poing Studios Godot 4.3 setup guide (https://poingstudios.github.io/godot-admob-plugin/4.3/); Google AdMob platform note (https://developers.google.com/admob/other-platforms); Google UMP consent requirements (https://developers.google.com/admob/android/privacy?consent=legacy).
- ⏳ Pending: owner-signed release remains blocked by malformed existing `PK_ADVENTURE_KEYSTORE_BASE64`; do not replace the owner's key. Physical-device QA and Play Store owner/account/policy actions remain pending.


## AdMob integration phase 1 — 2026-12-20

- Implementation commits: `a69fb3e9ab1ebb8d44b8ab2602046168d8b3a711` (AdsManager), `1121dd92c39379ef34c0b48aa6347e2a8a05d405` (pinned dependency installer), `40b7e3f6f138fe7424d559e3018a6569ed8d163d` (AdMob source tests), followed by project/CI configuration commits.
- Adds a pinned, checksum-verified Poing Studios AdMob plugin dependency installer for Godot 4.3, an Android AdsManager autoload, UMP consent refresh/fail-closed gating, and an optional rewarded test ad that grants +50 score only from the SDK earned-reward callback. The start menu includes a rewarded-ad action and a privacy-options re-open action when a consent form is available.
- Android export is switched to Gradle so native AdMob AAR dependencies can be included. Export preset is set to minSdk 24 and targetSdk 36; CI installs Android SDK platform/build-tools 36 and checks the exported manifest values.
- Plugin dependency is pinned to editor release v4.3.1 (SHA-256 `59d005134b5275a317231582e294c7e4ae3e2242aa467459004fcd90285b20b8`) and Android binary v4.3.0 (SHA-256 `b2429ce2f10c06bec55d3de5273eec6942e4129cf64fccf730d865b5e7d0bfb6`). No live AdMob IDs are added; only Google's official rewarded test unit is used.
- 🔍 Needs Testing: plugin package extraction layout, Godot 4.3 Gradle template compatibility with SDK 36, both-ABI APK export, APK signature and target/min SDK checks. Do not mark integration complete until the workflows prove it.
- 🔍 Needs Testing: actual UMP form display, rewarded ad playback/reward callback, privacy options, and no-ad fallback on a physical Android device.
- ⏳ Pending: Banner and interstitial integration; production AdMob App ID/ad units and policy configuration require owner AdMob account setup. Ads are not earning revenue while using test IDs.
- References: Poing Studios Godot 4.3 setup/rewarded docs; Google UMP Android requirements; Google Play new-app target API 36 requirement effective 2026-08-31.


## Android API 36 correction — 2026-12-20

- The first Gradle AdMob APK export succeeded and contained both ARM ABIs, minSdk 24, and the AdMob Android AARs, but the exported manifest still reported targetSdk 34 and compileSdk 34. The initial CI check correctly failed because Godot 4.3 reads the Gradle target override from `gradle_build/target_sdk`, not `version/target_sdk`; the template's compile SDK/build tools are separately configured in `android/build/app/config.gradle`.
- Fix in progress: set `gradle_build/min_sdk=24` and `gradle_build/target_sdk=36`; after bootstrapping the Gradle template, patch its compileSdk/targetSdk/buildTools to 36/36/36.0.0 and perform the final APK export. Do not call target API 36 complete until the APK manifest and CI checks verify it.
- Prior AdMob-enabled Gradle APK build evidence (pre-correction): Gradle build succeeded, APK size 159,208,517 bytes, both ARM ABIs present, APK v2 signature verified, package `com.pkadventure.game`, minSdk 24. It was not uploaded as a passing artifact because the required targetSdk 36 assertion failed; the run is therefore ❌ Failed for release-readiness validation.


## UMP privacy-options API audit — 2026-12-20

- Audited the pinned wrapper's Android implementation: its UMP bridge exposes consent-info update, load-consent-form and show-consent-form only. It does not expose Google's dedicated `showPrivacyOptionsForm` call or privacy-options requirement status.
- Removed the misleading in-game `Privacy options` button rather than presenting the ordinary consent form as a compliant privacy-options entry point. Initial UMP consent refresh and required consent form remain in place; ad requests remain fail-closed unless consent is OBTAINED or NOT_REQUIRED.
- ⏳ Production ads remain blocked until a native bridge exposes UMP privacy-options requirement status and `showPrivacyOptionsForm`, then that entry point is wired into the game and tested. Rewarded ads currently use Google's test unit only.


## Gradle template path correction — 2026-12-20

- Bootstrap Gradle template export passed using Godot 4.3 and AdMob dependencies. The SDK patch step initially failed because Godot 4.3 copies the contents of the Android `app` template directly into `android/build/`; the correct config path is `android/build/config.gradle`, not `android/build/app/config.gradle`.
- The CI patcher path is corrected. Next run must verify compileSdk 36, targetSdk 36, buildTools 36.0.0, final APK manifest, both ARM ABIs, signature and artifact before this API-level milestone can be marked verified.


## Verified AdMob-enabled Android CI — 2026-12-20

- Latest verified code commit: `e1013d76d55680e31ef3c2410d2fabb5bf07e47a`.
- ✅ Godot project validation run `50629235501`: plugin and Android binary installer passed SHA-256 verification; Godot 4.3 editor import, main-scene smoke test, gameplay source checks and AdMob/UMP source checks all passed.
- ✅ Android Debug APK run `50629235463`: pinned plugin installation, Godot 4.3 Gradle template bootstrap, SDK 36 Gradle configuration, APK export, APK archive validation, package ID and APK signature verification all passed.
- ✅ The APK validator explicitly found both `lib/arm64-v8a/libgodot_android.so` and `lib/armeabi-v7a/libgodot_android.so`. Android manifest checks passed for package `com.pkadventure.game`, minSdk 24 and targetSdk 36. CI also installed the pinned AdMob Android AAR dependencies.
- Debug artifact: `PKAdventure-debug-apk`, artifact ID `17367586665`, size 57,882,273 bytes (artifact archive), SHA-256 digest `be9e447208581ce59d864d21674761b5ed2d5339e147868b72b93565f6722245`, expires 2027-01-03. This is CI debug-signed, not owner-signed release output.
- The above is CI evidence, not physical-device proof. Rewarded-ad playback, UMP form display and earned callback still need a real Android device and an AdMob test setup.
- UMP privacy-options requirement/status and the dedicated `showPrivacyOptionsForm` API are not exposed by the pinned wrapper. The misleading privacy-options button was removed; do not claim privacy-options compliance complete. A native bridge or upgraded verified wrapper is still required before production ads.
- ⏳ Still pending: banner and interstitial formats; UMP privacy-options native bridge; real-device ad QA; owner AdMob App ID and production ad units; valid original release keystore secret; owner-signed APK/AAB; privacy policy, store listing and Play Console owner actions.


## TASK 02 — UMP Privacy Options implementation verified — 2026-12-20

- Candidate code commit: `2a76b5b64f9552921303e01c100a731323194529`.
- Implementation details: `docs/UMP_PRIVACY_OPTIONS_BRIDGE.md`.
- Added native Godot 4.3 Android Plugin v2 bridge `scripts/android/PKPrivacyOptionsPlugin.java` for UMP privacy-options requirement status, `canRequestAds()`, user-action-only privacy form presentation and completion/error callback.
- Added fail-closed ad gating and ad-object cleanup after consent changes in `scripts/ads_manager.gd`.
- Added a Privacy Options button to the pre-game start menu, visible on Android only when UMP status is REQUIRED. Gameplay HUD, movement, jumping, touch controls, levels, coins, rewards, enemies and progression were not changed.
- Corrected the installer to use Godot 4.3's actual flattened generated template at `android/build`; explicit UMP 3.2.0 dependency, plugin v2 manifest metadata and Java source are installed into the actual Gradle app source root.
- Godot validation run `50647655588`: success.
- Android APK run `50647655584`: success. Native Java compilation passed; template/source integration checks passed; APK export, package and signature checks passed; final APK merged manifest contains `org.godotengine.plugin.v2.PKPrivacyOptions`; DEX contains `PKPrivacyOptionsPlugin`; artifact uploads passed.
- Debug APK artifact `17374692854`, 57,885,589-byte artifact ZIP; contained APK 159,216,372 bytes; SHA-256 `18d4348694982e0c40b9442e131073b09484d39f0892e6e7ddbbc3fdc946c6cb`. CI debug-signed only, not owner-signed.
- TASK 02 is marked complete in the authoritative ledger. Progress: **20 completed / 15 remaining**.
- Verification boundary: the native bridge is compiled and packaged, but actual UMP form display, selection and withdrawal effects still require physical-device consent tests under TASK 07 / TASK 11. Do not claim Redmi runtime verification yet.
- Existing owner release blocker remains: private `PK_ADVENTURE_KEYSTORE_BASE64` secret previously failed strict Base64 validation. Do not request or reveal its value; do not replace the original signing key.


## TASK 03 — Consent Automated Tests verified — 2026-12-20

- Candidate commit: `d26bbb81f8eef124bf6d54fb5c9abe61b78b3961`.
- Added pure consent decision policy `scripts/consent_policy.gd` and integrated it into AdsManager so the tested policy is the production ad/privacy gate.
- Added `tests/test_consent_policy.gd` with 15 executable headless cases:
  - UMP allows ads after successful update (accepted/obtained).
  - UMP does not allow ads (denied/no ad permission).
  - Unknown consent and offline/update failure block ads.
  - Missing native bridge blocks ads.
  - Privacy Options is visible only for REQUIRED status after successful update and with bridge available.
  - Initial consent form loads only when update succeeded, form is available and consent is required.
- Godot validation run `50648998689`: success; log confirms all 15 cases passed.
- Android APK run `50648998727`: success; same 15 tests passed before export; APK export, package/signature validation, UMP manifest/DEX verification and artifact uploads passed.
- Debug APK artifact `17374888035`, 57,889,193-byte artifact ZIP; APK size 159,220,256 bytes; SHA-256 `a134a0ae25013dbc2d096ff882e6ab444a476dc1b0d36f453070f4b317b64e80`. CI debug-signed only, not owner-signed.
- Progress: **21 completed / 14 remaining — VERSION 1.3**.
- Verification boundary: automated policy tests cover the decision gates; they do not simulate the live Google UMP UI, network stack, or physical consent withdrawal. Those runtime cases remain in TASK 07 / TASK 11.
- Gameplay code, scenes, controls, levels and progression were not changed.


## Latest continuation — 2026-12-21

- Main test commit inspected: `baf568a180eed55b8d7f7bc6d14fa75a32025170`.
- ✅ Godot validation #279 / run `50831152234`: all steps passed, including 15 UMP policy cases, gameplay/AdMob source checks and startup-log audit.
- ✅ Android Debug APK #274 / run `50831152187`: all steps passed, including SDK 36 Gradle export, APK archive/package/signature checks, native UMP bridge packaging and permission audit.
- Latest CI Debug APK artifact ID `17451161077`, SHA-256 `8c19e99d2987772aa7c754d5108b81008dd5c4f506f3c1b8c6951c037ef5b20a`. It is debug-signed, not owner-signed.
- Added `docs/ANDROID_ADMOB_DEVICE_TEST_PLAN.md` for reproducible Redmi testing of UMP, banner, interstitial, rewarded ads, privacy withdrawal and app lifecycle. Physical execution remains pending.
- Lifecycle source guards passed in the latest workflows; they are not physical-device runtime proof.
- ❌ Owner Release workflow #42 / run `50831152276` failed at signing preflight: existing `PK_ADVENTURE_KEYSTORE_BASE64` secret produced `base64: error: invalid input`. Release APK/AAB export was skipped.
- ⏳ Pending: owner correction of the original signing secret, physical Redmi gameplay/ad/consent QA, signed APK/AAB, final policy declarations and Play Store owner approval.
- No gameplay code was changed in this checkpoint.


## QA coverage follow-up — 2026-12-21

- Added `tests/validate_ads.py` assertions covering player-facing Privacy Options menu wiring, Android/UMP-required visibility, callback connection, native form invocation and rewarded-ad load/failure UI state.
- Test commit: `167035a9411b4fa1b5a13f1cdce17ddd792c9a62`.
- ⏳ CI has not yet reported a run/status for this latest test-only commit. Earlier successful workflows are for its parent code commit, so this new test change remains unverified by CI.


## Latest CI recheck — 2026-12-21

- Latest Privacy Options/rewarded-ad UI regression-test commit `167035a9411b4fa1b5a13f1cdce17ddd792c9a62`: Godot Validation run #283 (`50832176792`) passed all 15 workflow steps, including import, scene smoke test, UMP tests and source/startup audits.
- Android APK run #278 (`50832176853`) was cancelled; its job retry was accepted but is not yet verified complete.
- Owner Release run #46 (`50832176912`) failed before export because decoding the existing owner keystore Base64 secret returned `base64: error: invalid input`.
- ⏳ Owner-signed Release APK/AAB, device runtime QA, packet capture, Play Console declarations and publication are not complete.


## Android build retry update — 2026-12-21

- Android APK workflow run #278 (`50832176853`) job retry was accepted and latest observed state is `queued`; completion/artifact not yet verified.
- Godot Validation #283 is successful; Owner Release #46 remains blocked by invalid Base64 in the existing owner signing secret.


## Verified CI continuation — 2026-12-22

- Main branch latest inspected commit: `8a1bc8b70deee9eaee3cbef84b77d26fae16c77c` (`docs: record Android build retry state`). No gameplay source changes were made in this checkpoint.
- ✅ Godot Validation run `50832679892`: all 15 steps passed, including Godot 4.3 import/startup smoke test, UMP policy tests, gameplay/monetization source checks, and source archive upload.
- ✅ Android Debug APK run `50832679885`: all 23 substantive steps passed, including Godot 4.3/Gradle export, native UMP bridge compilation and packaging, APK archive/package/signature checks, and merged permission audit.
- Debug artifact `PKAdventure-debug-apk`, artifact ID `17449644820`, SHA-256 `acd0e68b0236b46e872fb165c5e5d64b4b63d60bebe9ccdf67e65a84a303a552`. This is CI debug-signed and is not an owner-signed release.
- ❌ Owner Release run `50832680184`: failed at `Configure owner release signing`; runner log confirms `base64: error: invalid input`. The release APK and AAB export steps did not run.
- Root cause is the current repository secret value for `PK_ADVENTURE_KEYSTORE_BASE64` not being valid Base64 input. The secret is masked in logs, so its exact contents cannot be diagnosed from GitHub output. The original keystore must be re-encoded locally by its owner; do not replace or regenerate the signing key.
- ⏳ Still pending: correction of the existing original keystore Base64 secret, owner-signed APK/AAB, Redmi physical-device gameplay/UMP/ad lifecycle QA, packet-capture/privacy verification, Play Console declarations and publication. No device-runtime or production-ad claims are made.
