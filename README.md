# PK Adventure

An original offline 3D cartoon platform-adventure game for Android.

## Project goals
- Original hero, environments, collectibles, and level designs.
- Offline single-player gameplay.
- Touch controls designed for Android phones.
- Lightweight assets and responsive performance on mid-range devices.
- Automated validation and Android export pipeline.

## Engine
Godot 4.x (GDScript).

## Development status
Three playable stages are scaffolded with stage-specific platform, tree, flag, and ambient-light themes; increasing hazard challenges; five collectible coins per stage; level completion and next-stage progression; and locally saved unlocked-stage progress and best completion times. The game opens with a main menu and explicit Start Adventure action, and provides a dropdown for selecting previously unlocked stages. The player has three lives per stage, with hazards and falling consuming a life and a game-over/retry flow when lives run out. The original cartoon hero includes touch and keyboard controls and animated running limbs. The first stage has three reset hazards; later stages add more hazards. A finish gate, timer, pause/resume, replay, and locally generated background music and coin sound are included. Original procedurally generated looping background music and a coin-collection sound effect are included without third-party audio files. Godot headless validation and automated gameplay-source checks run on every push, including a headless startup smoke test.

An Android debug APK workflow is configured in GitHub Actions. It must complete successfully and produce a downloadable APK artifact before the build is considered ready for device testing. The current CI artifact is still a debug/testing build. Persistent owner-controlled release signing, full gameplay polish, and physical Android device testing remain before a final release.

## Copyright
All game characters, names, art, audio, and level designs are intended to be original. Do not include copied assets from third-party games.

## Android test build
When the **Android APK build** GitHub Actions workflow succeeds, download the `PKAdventure-debug-apk` artifact from that run. This is a debug/testing build, not a Play Store release.


## APK integrity checks
The Android APK workflow validates ZIP integrity, required game/runtime files, the ARM64 Godot runtime, the Android package ID, and APK signature before uploading the artifact. CI currently uses a temporary debug signing key, so that APK is for testing only. A manual owner-signed release workflow is prepared at `.github/workflows/android-release.yml`. It requires three private GitHub repository secrets: `PK_ADVENTURE_KEYSTORE_BASE64`, `PK_ADVENTURE_KEYSTORE_PASSWORD`, and `PK_ADVENTURE_KEY_ALIAS`. The release workflow verifies the keystore and signs and checks a release APK; it cannot run until the owner supplies their permanent keystore credentials. Keep the original keystore and password backed up securely because future updates must use the same signing identity.


## AdMob integration (test mode)
The Android CI pipeline installs a pinned, checksum-verified Godot 4.3-compatible Poing Studios AdMob wrapper and its Android library. UMP consent is refreshed on app launch; ad requests fail closed when consent is unresolved. The start menu exposes an optional rewarded test ad (+50 score) only on Android, and points are granted only from the SDK's earned-reward callback. Google test ad units are used; production ads are disabled until the owner configures an approved AdMob app and live ad units. Banner and interstitial loading/showing lifecycle code is present and checked against the pinned v4.3.1 wrapper API, but runtime behavior, placement, and lifecycle must still be verified on physical Android devices. The selected wrapper's inspected API does not expose a UMP privacy-options-form method; a compliant privacy-options/withdrawal path must be resolved before release where required. The Android Gradle build targets API 36 and has minSdk 24.
