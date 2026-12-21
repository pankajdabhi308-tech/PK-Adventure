# Android AdMob / UMP Device QA Plan

Date: 2026-12-21  
App: `com.pkadventure.game`  
Engine: Godot 4.3  
Test build: GitHub Actions Android Debug APK run #274 (run ID `50831152187`)  
Device target: Redmi, Android 15  
Ad configuration: Google's official TEST ad unit IDs only. Never use test impressions as revenue evidence.

## Evidence boundary

The current CI has passed Godot import/scene smoke checks, 15 consent-policy tests, AdMob/Android source checks, Android Gradle export, APK archive/package/signature checks, native UMP bridge packaging and merged-manifest permission audit. The latest lifecycle guards are source assertions in `tests/validate_ads.py`; they do not execute Google's ad UI or prove runtime lifecycle behavior. Complete this plan on a physical device before calling runtime QA complete.

## Install and capture diagnostics

1. Download the `PKAdventure-debug-apk` artifact from Android APK workflow run #274.
2. Install it on the Redmi. If Android reports an update/signature conflict, do not uninstall an existing owner-signed installation without owner approval; this CI APK is debug-signed.
3. Launch with a stable network connection and note Android version, device model, app version, install result and first-launch result.
4. Optional USB diagnostic capture:
   - `adb logcat -c`
   - `adb logcat | grep -iE 'PK Adventure|Ads|AdMob|UMP|Consent|AndroidRuntime|FATAL'`
5. Record screenshots or a screen recording for visible UI issues. Redact personal account/device identifiers before sharing logs.

## Test cases

### A. Startup and UMP consent
- Fresh install, online: launch and wait for UMP update. A consent form is expected only when UMP says it is required and available; do not force an expectation that every region must show a form.
- If a form is shown, test each available choice and confirm the game remains usable.
- Relaunch online: confirm UMP refreshes and the game does not become stuck behind consent UI.
- Disable network before launch or interrupt the network during update: confirm the game remains playable and no ad request is made while consent state is unknown.
- If the native bridge is unavailable or UMP update/form loading fails, confirm ads remain disabled (fail closed).

### B. Banner
- After UMP allows ad requests, confirm at most one Google TEST banner appears at the bottom.
- Confirm the banner does not cover movement/jump controls, score/lives, pause, or other essential UI on portrait and landscape/resized layouts if supported.
- Navigate through start, gameplay, pause, restart and level changes; confirm no duplicate banner is created.
- Denied/unknown consent: confirm no banner is requested or displayed.

### C. Interstitial
- Complete a level and observe the natural level-completion break. The game must continue normally when an interstitial is not loaded or cannot be shown.
- Confirm no more than one interstitial is shown for the same level number.
- Close the ad and complete/re-enter a level; confirm the next eligible level can load/show one ad.
- Simulate load/show failure where possible; confirm progression is not blocked and the next load is attempted.

### D. Rewarded ad
- From the start menu, request the Google TEST rewarded ad.
- Close before earning: confirm score does not increase.
- Complete a rewarded ad: confirm exactly +50 points, once only.
- Repeated callback or repeated taps must not grant duplicate points; after close, confirm the next rewarded ad can load.
- Load/show failure: confirm no reward is granted and the game remains usable.

### E. UMP privacy options / withdrawal
- Only when UMP reports Privacy Options REQUIRED, open the visible Privacy Options entry from the pre-game menu.
- Change the available privacy choice and dismiss the form.
- If `canRequestAds()` becomes false, confirm banner, rewarded and interstitial objects are destroyed and no further ad is shown.
- If consent remains allowed, confirm ad initialization/reload occurs once, without duplicate ad objects.
- If Privacy Options is not required in the test region, record “not available by UMP status”; do not treat that as a failure or invent a manual override.

### F. Lifecycle and stability
- While the game is running, switch to another app, lock/unlock the phone and return. Confirm movement/jump inputs are released and the game pauses/resumes as designed.
- Repeat pause/resume, restart and level navigation several times. Watch for duplicate ads, stale full-screen overlays, stuck controls, crashes or steadily growing memory.
- Leave the app idle, background it, then return. Confirm no ad appears unexpectedly over active gameplay.
- Run at least 10 minutes of gameplay across all three stages; record crashes, visual glitches, audio problems and touch-control misses.

## Result record (fill only after physical execution)

| Area | Result | Evidence / notes |
|---|---|---|
| Install and launch | Pending | |
| UMP first/repeat launch | Pending | |
| Offline / fail-closed | Pending | |
| Banner placement / duplicates | Pending | |
| Interstitial natural break / once-per-level | Pending | |
| Rewarded +50 exactly once / no reward on failure | Pending | |
| Privacy Options / withdrawal | Pending | |
| Pause / resume / restart / navigation | Pending | |
| 10-minute gameplay / crash / audio / touch | Pending | |

## Release restrictions

- This plan uses TEST ad unit IDs only. Production AdMob IDs, live ad delivery and revenue are not configured or approved.
- CI debug signing is not the original owner signing identity. Do not distribute it as a release update over an owner-signed app.
- Do not mark physical-device QA complete from source assertions, CI export, screenshots of code or headless smoke tests.
