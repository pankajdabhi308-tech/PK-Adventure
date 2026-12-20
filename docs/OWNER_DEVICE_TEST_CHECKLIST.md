# PK-Adventure Owner Device Test Checklist

This checklist is intentionally for the owner's later Redmi Android 15 test. It does not authorize gameplay edits.

## Install and launch
- [ ] Install the debug APK from the latest successful GitHub Actions artifact.
- [ ] Confirm installation completes and the app launches.
- [ ] Note any crash, blank screen, missing assets, or audio issue.

## Gameplay — observe only, do not change yet
- [ ] Hero movement and jump feel correct.
- [ ] Touch controls respond reliably.
- [ ] Each existing stage loads and can be completed.
- [ ] Coins, score, lives, retry, and saved progression behave correctly.
- [ ] Enemies, hazards, platforms, and finish gates behave as expected.
- [ ] Pause, resume, replay, and stage selection work.

## Ads and consent — test environment only
- [ ] Record whether the consent form appears when required.
- [ ] Confirm ads do not appear before consent is resolved.
- [ ] Confirm banner does not cover gameplay controls or essential HUD.
- [ ] Confirm interstitial appears only at the intended natural level-completion break.
- [ ] Confirm rewarded score is granted only after the SDK reports a completed reward.
- [ ] Record device logs or screenshots for failures; do not enable production ad IDs.

## Report back
Record the APK version/commit, test date, and exact issue/step. Do not share passwords, keystore files, or secret values.
