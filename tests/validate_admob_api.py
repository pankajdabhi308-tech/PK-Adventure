#!/usr/bin/env python3
"""Guard the AdMob/UMP calls against the pinned Poing Studios v4.3.1 GDScript API."""
from pathlib import Path

root = Path(__file__).resolve().parents[1]
ads = (root / "scripts/ads_manager.gd").read_text(encoding="utf-8")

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
}
for label, token in required.items():
    assert token in ads, f"Missing pinned v4.3.1 API usage: {label}"

unsupported = (
    "show_privacy_options_form",
    "PrivacyOptionsRequirementStatus",
)
for token in unsupported:
    assert token not in ads, f"Unverified/unsupported UMP API must not be used: {token}"

assert "if not allowed:" in ads and "ad requests are disabled" in ads, "Consent must fail closed"
assert "_reward_claimed_this_show" in ads, "Reward callback must be duplicate guarded"
assert "_interstitial_showing" in ads, "Interstitial lifecycle guard is missing"

print("Pinned AdMob v4.3.1 source API checks passed.")
print("Verified UMP, banner, interstitial, rewarded callback, fail-closed consent, and unsupported privacy-options API exclusion.")
