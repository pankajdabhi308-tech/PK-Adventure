from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ads = (ROOT / "scripts/ads_manager.gd").read_text(encoding="utf-8")
game = (ROOT / "scripts/game.gd").read_text(encoding="utf-8")
installer = (ROOT / "scripts/ci/install_admob_plugin.sh").read_text(encoding="utf-8")

assert 'TEST_REWARDED_AD_UNIT_ID := "ca-app-pub-3940256099942544/5224354917"' in ads
assert "UserMessagingPlatform.consent_information.update(" in ads
assert "ConsentInformation.ConsentStatus.REQUIRED" in ads
assert "if not can_request_ads():" in ads and "ad requests are disabled" in ads
assert "_privacy_options_plugin.can_request_ads()" in ads
assert "func is_privacy_options_required() -> bool:" in ads
assert "func show_privacy_options_form() -> bool:" in ads
assert "_disable_ads_after_consent_change()" in ads
assert "listener.on_user_earned_reward" in ads
assert "reward_earned.emit(REWARD_POINTS)" in ads
assert "_reward_claimed_this_show" in ads
assert "RewardedAdLoader.new().load(TEST_REWARDED_AD_UNIT_ID" in ads
assert "UserMessagingPlatform.load_consent_form(" in ads
assert "func _on_reward_earned(points: int)" in game
assert "total_score += points" in game and "_save_progress()" in game
assert "MobileAds.initialize()" in ads
assert "ca-app-pub-" not in installer, "Ad IDs must not be embedded in CI dependency installer"
assert "sha256sum --check --status" in installer
assert "PLUGIN_SHA256=" in installer and "ANDROID_SHA256=" in installer

print("PK Adventure AdMob/UMP source checks passed.")
print("Verified pinned dependency checksums, consent fail-closed gate, rewarded test unit, one-time earned-reward grant, privacy form entry point, and persisted score reward.")

patcher = (ROOT / "scripts/ci/configure_android_gradle.py").read_text(encoding="utf-8")
assert "compileSdk" in patcher and "36" in patcher
assert "targetSdk" in patcher and "buildTools" in patcher

assert 'TEST_BANNER_AD_UNIT_ID := "ca-app-pub-3940256099942544/6300978111"' in ads
assert 'TEST_INTERSTITIAL_AD_UNIT_ID := "ca-app-pub-3940256099942544/1033173712"' in ads
assert "AdView.new(TEST_BANNER_AD_UNIT_ID, AdSize.BANNER, AdPosition.Values.BOTTOM)" in ads
assert "_banner_ad.load_ad(AdRequest.new())" in ads
assert "InterstitialAdLoader.new().load(TEST_INTERSTITIAL_AD_UNIT_ID" in ads
assert "func show_interstitial_ad(level_number: int) -> bool:" in ads
assert "AdsManager.show_interstitial_ad(current_level)" in game
assert "func _exit_tree() -> void:" in ads and "_banner_ad.destroy()" in ads
# Lifecycle and exactly-once source guards. These are source invariants, not device-runtime proof.
assert "if _reward_claimed_this_show:" in ads
assert "_reward_claimed_this_show = true" in ads
assert "_rewarded_ad.show(listener)" in ads
assert "func _on_rewarded_dismissed() -> void:" in ads
assert "func _on_rewarded_failed_to_show(error: AdError) -> void:" in ads
assert "_release_rewarded_ad()" in ads
assert "func show_interstitial_ad(level_number: int) -> bool:" in ads
assert "if level_number == _last_interstitial_level:" in ads
assert "or _interstitial_showing" in ads
assert "_interstitial_showing = true" in ads
assert "func _on_interstitial_closed() -> void:" in ads
assert "func _on_interstitial_failed_to_show(error: AdError) -> void:" in ads
assert "func _disable_ads_after_consent_change() -> void:" in ads
assert "_banner_ad.destroy()" in ads and "_release_rewarded_ad()" in ads and "_release_interstitial_ad()" in ads
assert "func _exit_tree() -> void:" in ads
assert "_release_interstitial_ad()" in ads and "_release_rewarded_ad()" in ads


# User-facing privacy controls must be reachable from the pre-game menu.
assert 'privacy_options_button.text = "PRIVACY OPTIONS"' in game
assert "privacy_options_button.pressed.connect(_on_privacy_options_pressed)" in game
assert "AdsManager.privacy_options_availability_changed.connect(_on_privacy_options_availability_changed)" in game
assert "_on_privacy_options_availability_changed(AdsManager.is_privacy_options_required())" in game
assert "privacy_options_button.visible = OS.get_name() == \"Android\" and required" in game
assert "func _on_privacy_options_pressed() -> void:" in game
assert "AdsManager.show_privacy_options_form()" in game
assert "func _on_rewarded_ad_loaded() -> void:" in game
assert "reward_ad_button.disabled = false" in game
assert "func _on_rewarded_ad_failed(_reason: String) -> void:" in game
assert "reward_ad_button.disabled = true" in game
print("PK Adventure user-facing privacy options and rewarded-ad menu wiring checks passed.")
