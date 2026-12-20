#!/usr/bin/env python3
"""Static and generated-template checks for the PK UMP privacy options bridge."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
bridge = (ROOT / "scripts/android/PKPrivacyOptionsPlugin.java").read_text(encoding="utf-8")
patcher = (ROOT / "scripts/ci/configure_android_gradle.py").read_text(encoding="utf-8")
ads = (ROOT / "scripts/ads_manager.gd").read_text(encoding="utf-8")
game = (ROOT / "scripts/game.gd").read_text(encoding="utf-8")

required_bridge = (
    "extends GodotPlugin",
    'return "PKPrivacyOptions"',
    "@UsedByGodot",
    "getPrivacyOptionsRequirementStatus()",
    "ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED",
    "canRequestAds()",
    "UserMessagingPlatform.showPrivacyOptionsForm(activity",
    "runOnUiThread",
    '"privacy_options_form_dismissed"',
    "emitSignal(",
)
for token in required_bridge:
    assert token in bridge, f"Native UMP bridge missing required API/guard: {token}"

required_patcher = (
    'APP_GRADLE = APP_DIR / "build.gradle"',
    'MANIFEST = APP_DIR / "AndroidManifest.xml"',
    "com.google.android.ump:user-messaging-platform:3.2.0",
    "org.godotengine.plugin.v2.PKPrivacyOptions",
    "java.srcDirs = ['src']",
    "copy2(BRIDGE_SOURCE, BRIDGE_DEST)",
)
for token in required_patcher:
    assert token in patcher, f"Android template patcher missing integration: {token}"

required_ads = (
    'Engine.has_singleton("PKPrivacyOptions")',
    "ConsentPolicy.is_privacy_options_required(",
    "ConsentPolicy.can_request_ads(",
    "_privacy_options_plugin.can_request_ads()",
    "_privacy_options_plugin.show_privacy_options_form()",
    "privacy_options_availability_changed.emit",
    "_disable_ads_after_consent_change()",
    "if not can_request_ads():",
)
for token in required_ads:
    assert token in ads, f"AdsManager missing UMP privacy/withdrawal handling: {token}"

# The user-facing entry point is confined to the pre-game start menu.
for token in (
    'privacy_options_button.text = "PRIVACY OPTIONS"',
    'privacy_options_button.pressed.connect(_on_privacy_options_pressed)',
    'AdsManager.privacy_options_availability_changed.connect(_on_privacy_options_availability_changed)',
    '_on_privacy_options_availability_changed(AdsManager.is_privacy_options_required())',
    'privacy_options_button.visible = OS.get_name() == "Android" and required',
    'AdsManager.show_privacy_options_form()',
):
    assert token in game, f"Start-menu privacy options integration missing: {token}"
assert "func _add_touch_button(" in game and 'for action in ["move_left", "move_right", "move_forward", "move_back", "jump"]' in game

# The tested policy must be the same policy used by AdsManager.
policy = (ROOT / "scripts/consent_policy.gd").read_text(encoding="utf-8")
for token in (
    "static func can_request_ads(",
    "static func is_privacy_options_required(",
    "static func should_load_initial_consent_form(",
    "return consent_info_updated and bridge_available and ump_allows_ads",
):
    assert token in policy, f"Consent policy missing tested decision: {token}"

# Keep the pinned v4.3.1 wrapper contract explicit: do not call missing GDScript APIs.
assert "UserMessagingPlatform.show_privacy_options_form" not in ads
assert "ConsentInformation.PrivacyOptionsRequirementStatus" not in ads

if "--template" in sys.argv:
    app = ROOT / "android/build"
    manifest = (app / "AndroidManifest.xml").read_text(encoding="utf-8")
    gradle = (app / "build.gradle").read_text(encoding="utf-8")
    installed = app / "src/com/pkadventure/privacy/PKPrivacyOptionsPlugin.java"
    assert manifest.count("org.godotengine.plugin.v2.PKPrivacyOptions") == 1
    assert gradle.count('implementation "com.google.android.ump:user-messaging-platform:3.2.0"') == 1
    assert installed.is_file() and installed.read_bytes() == (ROOT / "scripts/android/PKPrivacyOptionsPlugin.java").read_bytes()

print("PK UMP privacy-options bridge static checks passed.")
if "--template" in sys.argv:
    print("Generated Godot 4.3 Android template bridge/dependency/manifest checks passed.")
