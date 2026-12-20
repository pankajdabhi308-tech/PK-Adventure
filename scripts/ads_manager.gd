extends Node

signal rewarded_ad_loaded
signal rewarded_ad_failed(message: String)
signal reward_earned(points: int)

# Google's published Android test unit. Never replace this with a live unit
# until the owner has configured and approved production AdMob IDs.
const TEST_REWARDED_AD_UNIT_ID := "ca-app-pub-3940256099942544/5224354917"
const REWARD_POINTS := 50

var _consent_ready: bool = false
var _rewarded_ad: RewardedAd
var _reward_claimed_this_show: bool = false
var _rewarded_showing: bool = false
var _full_screen_callback := FullScreenContentCallback.new()

func _ready() -> void:
	if OS.get_name() != "Android":
		return
	if not _native_admob_available():
		push_warning("PK Adventure: AdMob native plugin is not installed; ads remain disabled.")
		rewarded_ad_failed.emit("AdMob plugin unavailable")
		return
	_full_screen_callback.on_ad_dismissed_full_screen_content = _on_rewarded_dismissed
	_full_screen_callback.on_ad_failed_to_show_full_screen_content = _on_rewarded_failed_to_show
	_begin_consent_flow()

func _native_admob_available() -> bool:
	return (
		Engine.has_singleton("PoingGodotAdMob")
		and Engine.has_singleton("PoingGodotAdMobRewardedAd")
		and Engine.has_singleton("PoingGodotAdMobConsentInformation")
		and Engine.has_singleton("PoingGodotAdMobUserMessagingPlatform")
	)

func _begin_consent_flow() -> void:
	# UMP consent information is refreshed on every app launch.
	var request := ConsentRequestParameters.new()
	UserMessagingPlatform.consent_information.update(
		request,
		_on_consent_update_success,
		_on_consent_update_failure
	)

func _on_consent_update_success() -> void:
	var consent_info = UserMessagingPlatform.consent_information
	if (
		consent_info.get_is_consent_form_available()
		and consent_info.get_consent_status() == ConsentInformation.ConsentStatus.REQUIRED
	):
		UserMessagingPlatform.load_consent_form(
			_on_initial_consent_form_loaded,
			_on_consent_form_load_failed
		)
		return
	_complete_consent_flow()

func _on_consent_update_failure(error: FormError) -> void:
	push_warning("PK Adventure: UMP consent update failed: %s" % error.message)
	# Fail closed: do not request ads when the current consent state is unknown.

func _on_initial_consent_form_loaded(form: ConsentForm) -> void:
	if (
		UserMessagingPlatform.consent_information.get_consent_status()
		== ConsentInformation.ConsentStatus.REQUIRED
	):
		form.show(_on_initial_consent_form_dismissed)
	else:
		_complete_consent_flow()

func _on_initial_consent_form_dismissed(error: FormError) -> void:
	if error:
		push_warning("PK Adventure: consent form closed with an error: %s" % error.message)
	_complete_consent_flow()

func _on_consent_form_load_failed(error: FormError) -> void:
	push_warning("PK Adventure: consent form could not load: %s" % error.message)
	# Fail closed if a required consent form cannot be presented.

func _complete_consent_flow() -> void:
	var status = UserMessagingPlatform.consent_information.get_consent_status()
	var allowed := (
		status == ConsentInformation.ConsentStatus.OBTAINED
		or status == ConsentInformation.ConsentStatus.NOT_REQUIRED
	)
	if not allowed:
		push_warning("PK Adventure: consent is not resolved; ad requests are disabled.")
		return
	_consent_ready = true
	MobileAds.initialize()
	_load_rewarded_ad()

func is_rewarded_ad_ready() -> bool:
	return is_instance_valid(_rewarded_ad) and not _rewarded_showing

func _load_rewarded_ad() -> void:
	if not _consent_ready or OS.get_name() != "Android":
		return
	if is_instance_valid(_rewarded_ad):
		_rewarded_ad.destroy()
		_rewarded_ad = null
	var callback := RewardedAdLoadCallback.new()
	callback.on_ad_loaded = func(ad: RewardedAd) -> void:
		_rewarded_ad = ad
		_rewarded_ad.full_screen_content_callback = _full_screen_callback
		rewarded_ad_loaded.emit()
	callback.on_ad_failed_to_load = func(error: LoadAdError) -> void:
		push_warning("PK Adventure: rewarded ad failed to load: %s" % error.message)
		rewarded_ad_failed.emit(error.message)
	RewardedAdLoader.new().load(TEST_REWARDED_AD_UNIT_ID, AdRequest.new(), callback)

func show_rewarded_ad() -> bool:
	if not _consent_ready:
		return false
	if not is_rewarded_ad_ready():
		_load_rewarded_ad()
		return false
	_reward_claimed_this_show = false
	_rewarded_showing = true
	var listener := OnUserEarnedRewardListener.new()
	listener.on_user_earned_reward = func(_item: RewardedItem) -> void:
		if _reward_claimed_this_show:
			return
		_reward_claimed_this_show = true
		reward_earned.emit(REWARD_POINTS)
	_rewarded_ad.show(listener)
	return true

func _on_rewarded_dismissed() -> void:
	_release_rewarded_ad()
	_load_rewarded_ad()

func _on_rewarded_failed_to_show(error: AdError) -> void:
	push_warning("PK Adventure: rewarded ad failed to show: %s" % error.message)
	rewarded_ad_failed.emit(error.message)
	_release_rewarded_ad()
	_load_rewarded_ad()

func _release_rewarded_ad() -> void:
	if is_instance_valid(_rewarded_ad):
		_rewarded_ad.destroy()
	_rewarded_ad = null
	_rewarded_showing = false


func can_show_privacy_options() -> bool:
	if OS.get_name() != "Android" or not _native_admob_available():
		return false
	return (
		UserMessagingPlatform.consent_information.get_privacy_options_requirement_status()
		== ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED
	)

func show_privacy_options() -> bool:
	if not can_show_privacy_options():
		return false
	UserMessagingPlatform.show_privacy_options_form(_on_privacy_options_dismissed)
	return true

func _on_privacy_options_dismissed(error: FormError) -> void:
	if error:
		push_warning("PK Adventure: privacy options form failed: %s" % error.message)
		return
	# Consent choices may have changed. Re-evaluate the state before any
	# subsequent ad request; never assume the previous consent remains valid.
	_consent_ready = false
	_complete_consent_flow()
