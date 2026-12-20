# AdMob / UMP API Audit — Godot Plugin v4.3.1

Audit date: 2026-12-20  
Pinned plugin: Poing Studios Godot AdMob v4.3.1  
Pinned installer: `scripts/ci/install_admob_plugin.sh` (SHA-256 checked archives)

## Source files inspected

- Interstitial sample: https://github.com/poingstudios/godot-admob-plugin/blob/v4.3.1/platforms/godot_editor/addons/admob/gdscript/sample/tabs/Interstitial.gd
- Banner sample: https://github.com/poingstudios/godot-admob-plugin/blob/v4.3.1/platforms/godot_editor/addons/admob/gdscript/sample/tabs/Banner.gd
- Rewarded sample: https://github.com/poingstudios/godot-admob-plugin/blob/v4.3.1/platforms/godot_editor/addons/admob/gdscript/sample/tabs/Rewarded.gd
- UMP sample: https://github.com/poingstudios/godot-admob-plugin/blob/v4.3.1/platforms/godot_editor/addons/admob/gdscript/sample/tabs/Ump.gd
- UMP implementation: https://github.com/poingstudios/godot-admob-plugin/tree/v4.3.1/platforms/godot_editor/addons/admob/gdscript/src/ump

## API findings

- Banner API is demonstrated as `AdView.new(unit_id, ad_size, position)`, assigning `ad_listener`, then `load_ad(AdRequest.new())`. Banner listener signals include loaded and failed-to-load callbacks.
- Interstitial API is demonstrated as `InterstitialAdLoader.new().load(unit_id, AdRequest.new(), callback)`; the loaded ad accepts `full_screen_content_callback`, then `show()` and `destroy()`.
- Rewarded API is demonstrated as `RewardedAdLoader.new().load(...)`; rewards are delivered through `OnUserEarnedRewardListener.on_user_earned_reward`. The sample uses `full_screen_content_callback`, `show(listener)`, and `destroy()`.
- UMP API supports `UserMessagingPlatform.consent_information.update(request, success, failure)`, `get_consent_status()`, `get_is_consent_form_available()`, `UserMessagingPlatform.load_consent_form(success, failure)`, and `ConsentForm.show(dismissed_callback)`.
- The inspected v4.3.1 UMP GDScript source does not expose the previously assumed privacy-options-form method or `PrivacyOptionsRequirementStatus` enum. Do not call these methods unless a future pinned version explicitly adds them.

## Project implementation review

The current `scripts/ads_manager.gd` uses the documented banner, interstitial, rewarded and UMP entry points above. Reward points are emitted only from the earned-reward listener and guarded against duplicate callbacks during one show. Consent failure and unresolved consent leave ad requests disabled.

## Limitations

This is a source/API compatibility review, not proof of native runtime behavior, actual consent-region behavior, ad fill, or physical-device rendering. Those remain pending Android device testing. Production ad IDs and billing remain owner-controlled.
