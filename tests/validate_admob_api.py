#!/usr/bin/env python3
"""Guard pinned AdMob v4.3.1 calls and the separately verified native UMP bridge."""
from pathlib import Path

root = Path(__file__).resolve().parents[1]
ads = (root / "scripts/ads_manager.gd").read_text(encoding="utf-8")
bridge = (root / "scripts/android/PKPrivacyOptionsPlugin.java").read_text(encoding="utf-8")

required = {
    "UMP consent information update": "UserMessagingPlatform.consent_information.update(",
    "UMP consent status lookup": "get_consent_status()",
    "UMP form availability lookup": "get_is_consent_form_available()",
    "UMP consent form loader": "UserMessagingPlatform.load_consent_form(",
    "UMP consent form display": "form.show(_on_initial_consent_form_dismissed)",
    "banner constructor": "AdView.new(TEST_BANNER_AD_UNIT_ID, AdSize.BANNER, AdPosition.Values.BOTTOM)",
    "banner request": "_banner_ad.load_ad(AdRequest.new())",
    "interstitial loader": "InterstitialAdLoader.new().load(TEST_INTERSTITIAL_AD_UNIT_ID",
    "interstitial display": "_interstitial_ad.show()",
    "rewarded loader": "RewardedAdLoader.new().load(TEST_REWARDED_AD_UNIT_ID",
    "rewarded display with listener": "_rewarded_ad.show(listener)",
    "reward callback": "listener.on_user_earned_reward",
    "reward grant": "reward_earned.emit(REWARD_POINTS)",
    "native UMP permission gate": "_privacy_options_plugin.can_request_ads()",
    "privacy options entry point hook": "_privacy_options_plugin.show_privacy_options_form()",
}
for label, token in required.items():
    assert token in ads, f"Missing required API/bridge usage: {label}"

# These APIs are intentionally absent from the pinned v4.3.1 GDScript wrappers.
# The same Google UMP APIs are called only by our separately compiled Android bridge.
unsupported_in_gdscript = (
    "UserMessagingPlatform.show_privacy_options_form",
    "ConsentInformation.PrivacyOptionsRequirementStatus",
)
for token in unsupported_in_gdscript:
    assert token not in ads, f"Do not call unsupported pinned-wrapper API from GDScript: {token}"

wrapper_root = root / "addons/admob/gdscript/src/ump/api"
user_messaging = wrapper_root / "UserMessagingPlatform.gd"
consent_information = wrapper_root / "ConsentInformation.gd"
if user_messaging.is_file():
    assert "show_privacy_options_form" not in user_messaging.read_text(encoding="utf-8")
if consent_information.is_file():
    wrapper = consent_information.read_text(encoding="utf-8")
    assert "get_privacy_options_requirement_status" not in wrapper
    assert "PrivacyOptionsRequirementStatus" not in wrapper

assert "if not can_request_ads():" in ads and "ad requests are disabled" in ads, "Consent must fail closed"
assert "getPrivacyOptionsRequirementStatus()" in bridge
assert "UserMessagingPlatform.showPrivacyOptionsForm(activity" in bridge
assert "canRequestAds()" in bridge
assert "_reward_claimed_this_show" in ads, "Reward callback must be duplicate guarded"
assert "_interstitial_showing" in ads, "Interstitial lifecycle guard is missing"

print("Pinned AdMob v4.3.1 source API checks passed.")
print("Verified existing UMP wrapper calls, separately bridged native privacy options, canRequestAds fail-closed gate, ads formats, and reward guard.")
