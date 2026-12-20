# Google Play release readiness checklist

Status: preparation only — not a declaration that the app is approved or ready to publish.
Last reviewed: 2026-12-20

## Identity and signing
- [ ] Confirm final application ID is `com.pkadventure.game` and versionCode/versionName are intentionally incremented for the first public release.
- [ ] Owner verifies the permanent upload/release keystore is backed up securely and its credentials work in GitHub Actions.
- [ ] Produce an owner-signed Android App Bundle (AAB); verify its signature and retain the exact uploaded bundle.
- [ ] Keep the same signing identity for every update. Never replace the owner's existing key as a workaround.

## Store listing
- [ ] Owner supplies final app title, short description, full description, support email and website/privacy-policy URL.
- [ ] Prepare original high-resolution app icon, phone screenshots and any required feature graphic.
- [ ] Verify all listing artwork and text are original or properly licensed; do not imply affiliation with other games or brands.
- [ ] Confirm app category, contact details and country availability with the owner.

## Privacy, data safety and consent
- [ ] Publish an accessible privacy policy describing actual app behavior, advertising SDKs, identifiers, retention, sharing and contact/deletion process.
- [ ] Complete the Play Console Data safety form from the final dependency inventory and observed network/data behavior; do not infer answers from permissions alone.
- [ ] Complete the Ads declaration accurately because the project integrates Google Mobile Ads test functionality.
- [ ] Decide target audience and complete Families / age-related declarations accurately; do not target children by default.
- [ ] Verify UMP consent behavior, applicable regions, consent withdrawal/options and privacy messaging on physical devices. The currently pinned wrapper lacks the inspected privacy-options-form API; resolve before release where required.
- [ ] Keep production ad unit IDs disabled until the owner's AdMob account, app registration, policy setup and approval are complete.

## Quality and release testing
- [ ] Owner completes Redmi Android 15 gameplay acceptance: movement, jumping, touch controls, every stage, coins, hazards, lives, retry, save/load, pause/resume and audio.
- [ ] Run clean-install, upgrade-install, offline-start, low-memory/resume and crash checks on supported Android devices.
- [ ] Verify banner/interstitial placement and rewarded-ad callbacks with Google test ads; confirm no ad interrupts active gameplay and rewards are granted once only after earned callback.
- [ ] Verify Android target API, supported ABIs, merged permissions, APK/AAB structure and signatures from the final release artifacts.
- [ ] Complete Play Console app-content declarations, content rating questionnaire, app access instructions (if any), and review submission requirements.
- [ ] Use an internal testing track first; owner reviews the actual Play Console preview and explicitly approves production rollout.

## Current project evidence and blockers
- Debug APK CI builds are not Play Store release artifacts.
- Owner-signed release APK/AAB is blocked by invalid existing `PK_ADVENTURE_KEYSTORE_BASE64` secret; correct the existing secret securely without sharing its value in chat.
- AdMob/UMP source API checks are not physical-device runtime verification.
- Gameplay remains frozen until owner testing and approval.
- No Play Console submission, production ad activation, payment, or billing action is authorized by this checklist.
