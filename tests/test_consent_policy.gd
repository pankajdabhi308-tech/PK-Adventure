extends SceneTree

const Policy = preload("res://scripts/consent_policy.gd")


func _initialize() -> void:
	var failures := 0
	failures += _check(Policy.can_request_ads(true, true, true), "accepted/obtained permits ads")
	failures += _check(not Policy.can_request_ads(true, true, false), "denied/no ad permission blocks ads")
	failures += _check(not Policy.can_request_ads(false, true, false), "unknown consent blocks ads")
	failures += _check(not Policy.can_request_ads(false, true, true), "offline/update failure remains fail-closed")
	failures += _check(not Policy.can_request_ads(true, false, true), "missing native bridge blocks ads")
	failures += _check(not Policy.can_request_ads(false, false, true), "missing bridge plus unknown consent blocks ads")

	failures += _check(
		Policy.is_privacy_options_required(true, true, Policy.STATUS_REQUIRED),
		"privacy options visible only when UMP says REQUIRED"
	)
	failures += _check(
		not Policy.is_privacy_options_required(true, true, Policy.STATUS_NOT_REQUIRED),
		"privacy options hidden when NOT_REQUIRED"
	)
	failures += _check(
		not Policy.is_privacy_options_required(true, true, Policy.STATUS_UNKNOWN),
		"privacy options hidden when status UNKNOWN"
	)
	failures += _check(
		not Policy.is_privacy_options_required(false, true, Policy.STATUS_REQUIRED),
		"privacy options hidden before successful UMP update"
	)
	failures += _check(
		not Policy.is_privacy_options_required(true, false, Policy.STATUS_REQUIRED),
		"privacy options hidden when native bridge is unavailable"
	)

	failures += _check(
		Policy.should_load_initial_consent_form(true, true, true),
		"initial consent form loads when updated, available and required"
	)
	failures += _check(
		not Policy.should_load_initial_consent_form(false, true, true),
		"initial form does not load after offline/update failure"
	)
	failures += _check(
		not Policy.should_load_initial_consent_form(true, false, true),
		"initial form does not load when form unavailable"
	)
	failures += _check(
		not Policy.should_load_initial_consent_form(true, true, false),
		"initial form does not load when consent is not required"
	)

	if failures > 0:
		printerr("Consent policy tests failed: %d" % failures)
		quit(1)
	else:
		print("Consent policy tests passed: 15 cases.")
		quit(0)


func _check(condition: bool, description: String) -> int:
	if condition:
		print("PASS: %s" % description)
		return 0
	printerr("FAIL: %s" % description)
	return 1
