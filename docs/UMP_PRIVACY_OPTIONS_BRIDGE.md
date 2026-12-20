# UMP Privacy Options Bridge — TASK 02

Date: 2026-12-20
Engine: Godot 4.3
Pinned AdMob plugin: Poing Studios v4.3.1
Pinned Google Mobile Ads dependency: `com.google.android.gms:play-services-ads:24.9.0`
Explicit UMP dependency: `com.google.android.ump:user-messaging-platform:3.2.0`

## Compatibility decision

The pinned Poing Studios v4.3.1 GDScript UMP wrappers expose the existing consent update and initial consent-form flow, but do not expose the UMP privacy-options requirement-status or privacy-options presentation methods. Calling guessed GDScript methods would therefore be unsupported.

A small native Android plugin v2 bridge was added instead. It uses the Google UMP APIs directly and leaves the existing AdMob plugin and its versions unchanged.

## Native bridge

Source: `scripts/android/PKPrivacyOptionsPlugin.java`

- Extends Godot's `GodotPlugin`.
- Registers as singleton `PKPrivacyOptions`.
- Exposes `get_privacy_options_requirement_status()`, mapping UMP UNKNOWN / NOT_REQUIRED / REQUIRED to stable integer values 0 / 1 / 2.
- Exposes `can_request_ads()`, delegating to UMP `ConsentInformation.canRequestAds()`.
- Exposes `show_privacy_options_form()`; dispatches to Godot 4.3's host UI thread using `runOnUiThread`, and calls UMP `UserMessagingPlatform.showPrivacyOptionsForm(Activity, listener)` only when the requirement status is REQUIRED.
- Emits `privacy_options_form_dismissed(success, error, canRequestAds, requirementStatus)` after the UMP callback.

The implementation uses Godot 4.3's plugin v2 initializer, `@UsedByGodot`, `getPluginSignals()`, `SignalInfo`, `getActivity()`, `runOnUiThread()` and `emitSignal()`. The Android compile step verified these against the actual Godot 4.3 Android template dependency. Do not replace `runOnUiThread` with newer host-thread APIs without rechecking the pinned 4.3 binary.

## Gradle and manifest integration

Godot 4.3's generated Android build template is flattened at `android/build` in the exported project. The installer therefore patches:

- `android/build/config.gradle`
- `android/build/build.gradle`
- `android/build/AndroidManifest.xml`
- `android/build/src/com/pkadventure/privacy/PKPrivacyOptionsPlugin.java`

The installer fails closed if the expected template files, dependency block, application element, or Java source root are absent or duplicated. It adds the explicit UMP 3.2.0 dependency, plugin v2 manifest metadata, and copies the Java source into the actual app source root.

The UMP 3.2.0 pin matches the UMP version resolved by the project's pinned Google Mobile Ads 24.9.0 dependency line; no AdMob plugin upgrade was performed.

## GDScript integration and user access

- `scripts/ads_manager.gd` discovers the native singleton and connects its completion signal.
- Ad requests remain disabled unless consent information has been updated and the native UMP `canRequestAds()` returns true.
- On privacy-form dismissal, AdsManager refreshes its allowed state. If ads are no longer allowed, it destroys loaded banner, rewarded and interstitial objects.
- The user-facing Privacy Options button is in the pre-game start menu only and is visible on Android only when UMP reports REQUIRED. It is not placed over gameplay or touch controls.
- If the native bridge is missing or the consent update fails, the app fails closed and does not request ads.

## CI evidence

Final candidate commit: `2a76b5b64f9552921303e01c100a731323194529`

- Godot project validation run `50647655588` — success.
- Android APK build run `50647655584` — success.
- The Android run installed the generated template, configured SDK 36, verified bridge dependency/manifest/source placement, compiled the Java bridge, exported the APK, checked APK archive/package/signature, verified the plugin metadata in the final merged APK manifest and verified the bridge class descriptor exists in DEX.
- Debug APK artifact ID: `17374692854`, artifact archive size: 57,885,589 bytes.
- Downloaded artifact ZIP was inspected; contained APK size: 159,216,372 bytes.
- APK SHA-256: `18d4348694982e0c40b9442e131073b09484d39f0892e6e7ddbbc3fdc946c6cb`.
- The artifact is CI debug-signed and is not an owner-signed release APK.

## Verification boundary

TASK 02 implementation and Android build integration are verified by source checks, Godot validation, native Java compilation, final APK manifest/DEX checks and artifact upload.

The actual UMP form presentation, user selection, consent withdrawal effect and callback behavior have not yet been exercised on a physical Redmi device. Those runtime consent edge cases remain in TASK 07, and owner device testing remains in TASK 11. No physical-device or Play Store readiness claim is made here.
