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
The first playable level is under active development; additional levels, audio/polish, release signing, and device testing remain future work. The first level currently includes a hero, touch controls, five collectible coins, a finish gate, and a replay action. It now also has original procedurally generated looping background music and a coin-collection sound effect, so no third-party audio files are required. Godot headless validation and automated gameplay-source checks run on every push. The source checks verify the main scene, player controls, five-coin collection flow, finish trigger, replay action, in-game timer, pause/resume controls, locally saved best completion time, and Android export preset. A headless startup smoke test also runs in CI.

An Android debug APK workflow is configured in GitHub Actions. It must complete successfully and produce a downloadable APK artifact before the build is considered ready for device testing. A signed Play Store release build is a separate later step.

## Copyright
All game characters, names, art, audio, and level designs are intended to be original. Do not include copied assets from third-party games.

## Android test build
When the **Android APK build** GitHub Actions workflow succeeds, download the `PKAdventure-debug-apk` artifact from that run. This is a debug/testing build, not a Play Store release.


## APK integrity checks
The Android APK workflow validates ZIP integrity, required game/runtime files, the ARM64 Godot runtime, the Android package ID, and APK signature before uploading the artifact. CI currently uses a temporary debug signing key, so that APK is for testing only. A persistent owner-controlled signing key is required for an updatable Play Store release build.
