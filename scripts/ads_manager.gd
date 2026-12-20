extends Node

const ConsentPolicy = preload("res://scripts/consent_policy.gd")

signal privacy_options_availability_changed(required: bool)
signal privacy_options_form_dismissed(success: bool, error_message: String)
signal rewarded_ad_loaded
signal rewarded_ad_failed(message: String)
signal reward_earned(points: int)

# Google's published Android test unit. Never replace this with a live unit
# until the owner has configured and approved production AdMob IDs.
const TEST_REWARDED_AD_UNIT_ID := "ca-app-pub-3940256099942544/5224354917"
const TEST_BANNER_AD_UNIT_ID := "ca-app-pub-3940256099942544/6300978111"
const TEST_INTERSTITIAL_AD_UNIT_ID := "ca-app-pub-3940256099942544/1033173712"
const REWARD_POINTS := 50

var _consent_ready: bool = false
var _consent_info_updated: bool = false
var _privacy_options_plugin: Object
var _privacy_form_showing: bool = false
var _ads_initialized: bool = false
var _rewarded_ad: RewardedAd
var _reward_claimed_this_show: bool = false
var _rewarded_showing: bool = false
var _banner_ad: AdView
var _interstitial_ad: InterstitialAd
var _interstitial_showing: bool = false
var _last_interstitial_level: int = 0
var _interstitial_full_screen_callback := FullScreenContentCallback.new()
var _full_screen_callback := FullScreenContentCallback.new()

func _ready() -> void:
	if OS.get_name() != "Android":
		return
	if not _native_admob_available():
		push_warning("PK Adventure: AdMob native plugin is not installed; ads remain disabled.")
		rewarded_ad_failed.emit("AdMob plugin unavailable")
		return
	if Engine.has_singleton("PKPrivacyOptions"):
		_privacy_options_plugin = Engine.get_singleton("PKPrivacyOptions")
		if _privacy_options_plugin.has_signal("privacy_options_form_dismissed"):
			_privacy_options_plugin.connect("privacy_options_form_dismissed", _on_privacy_options_form_dismissed)
	else:
		push_warning("PK Adventure: UMP privacy bridge unavailable; ad requests remain disabled.")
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
	_consent_info_updated = true
	privacy_options_availability_changed.emit(is_privacy_options_required())
	var consent_info = UserMessagingPlatform.consent_information
	if ConsentPolicy.should_load_initial_consent_form(
			_consent_info_updated,
			consent_info.get_is_consent_form_available(),
			consent_info.get_consent_status() == ConsentInformation.ConsentStatus.REQUIRED
		):
		UserMessagingPlatform.load_consent_form(
			_on_initial_consent_form_loaded,
			_on_consent_form_load_failed
		)
		return
	_complete_consent_flow()

func _on_consent_update_failure(error: FormError) -> void:
	_consent_info_updated = false
	privacy_options_availability_changed.emit(false)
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
	if not can_request_ads():
		_consent_ready = false
		push_warning("PK Adventure: UMP canRequestAds() is false; ad requests are disabled.")
		return
	_consent_ready = true
	if not _ads_initialized:
		MobileAds.initialize()
		_ads_initialized = true
	_load_rewarded_ad()
	_load_banner_ad()
	_load_interstitial_ad()


func is_privacy_options_required() -> bool:
	var bridge_available: bool = is_instance_valid(_privacy_options_plugin)
	var requirement_status: int = ConsentPolicy.STATUS_UNKNOWN
	if bridge_available:
		requirement_status = int(_privacy_options_plugin.get_privacy_options_requirement_status())
	return ConsentPolicy.is_privacy_options_required(
		_consent_info_updated,
		bridge_available,
		requirement_status
	)


func can_request_ads() -> bool:
	var bridge_available: bool = is_instance_valid(_privacy_options_plugin)
	var ump_allows_ads: bool = false
	if bridge_available:
		ump_allows_ads = bool(_privacy_options_plugin.can_request_ads())
	return ConsentPolicy.can_request_ads(
		_consent_info_updated,
		bridge_available,
		ump_allows_ads
	)


# Connect a visible Settings/privacy entry point to this method. It is intentionally
# not placed over gameplay controls while Owner Redmi testing remains pending.
func show_privacy_options_form() -> bool:
	if _privacy_form_showing or not is_privacy_options_required():
		return false
	_privacy_form_showing = true
	_privacy_options_plugin.show_privacy_options_form()
	return true


func _on_privacy_options_form_dismissed(
		success: bool,
		error_message: String,
		ads_allowed: bool,
		privacy_status: int
	) -> void:
	_privacy_form_showing = false
	_consent_ready = ConsentPolicy.can_request_ads(
		_consent_info_updated,
		is_instance_valid(_privacy_options_plugin),
		ads_allowed
	)
	privacy_options_availability_changed.emit(
		ConsentPolicy.is_privacy_options_required(
			_consent_info_updated,
			is_instance_valid(_privacy_options_plugin),
			privacy_status
		)
	)
	privacy_options_form_dismissed.emit(success, error_message)
	if not _consent_ready:
		_disable_ads_after_consent_change()
		return
	_complete_consent_flow()


func _disable_ads_after_consent_change() -> void:
	_consent_ready = false
	if is_instance_valid(_banner_ad):
		_banner_ad.destroy()
		_banner_ad = null
	_release_rewarded_ad()
	_release_interstitial_ad()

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


# One bottom banner avoids covering the gameplay HUD and touch controls.
func _load_banner_ad() -> void:
	if not _consent_ready or OS.get_name() != "Android":
		return
	if is_instance_valid(_banner_ad):
		_banner_ad.destroy()
		_banner_ad = null
	_banner_ad = AdView.new(TEST_BANNER_AD_UNIT_ID, AdSize.BANNER, AdPosition.Values.BOTTOM)
	var listener := AdListener.new()
	listener.on_ad_failed_to_load = func(error: LoadAdError) -> void:
		push_warning("PK Adventure: banner failed to load: %s" % error.message)
	listener.on_ad_loaded = func() -> void:
		print("PK Adventure: test banner loaded")
	_banner_ad.ad_listener = listener
	_banner_ad.load_ad(AdRequest.new())


func _load_interstitial_ad() -> void:
	if not _consent_ready or OS.get_name() != "Android":
		return
	if is_instance_valid(_interstitial_ad):
		_interstitial_ad.destroy()
		_interstitial_ad = null
	_interstitial_full_screen_callback.on_ad_dismissed_full_screen_content = _on_interstitial_closed
	_interstitial_full_screen_callback.on_ad_failed_to_show_full_screen_content = _on_interstitial_failed_to_show
	var callback := InterstitialAdLoadCallback.new()
	callback.on_ad_loaded = func(ad: InterstitialAd) -> void:
		_interstitial_ad = ad
		_interstitial_ad.full_screen_content_callback = _interstitial_full_screen_callback
		print("PK Adventure: test interstitial loaded")
	callback.on_ad_failed_to_load = func(error: LoadAdError) -> void:
		push_warning("PK Adventure: interstitial failed to load: %s" % error.message)
	InterstitialAdLoader.new().load(TEST_INTERSTITIAL_AD_UNIT_ID, AdRequest.new(), callback)


# Call only at a natural break after level completion. Game progression never waits.
func show_interstitial_ad(level_number: int) -> bool:
	if not _consent_ready or OS.get_name() != "Android":
		return false
	if level_number == _last_interstitial_level:
		return false
	if not is_instance_valid(_interstitial_ad) or _interstitial_showing:
		_load_interstitial_ad()
		return false
	_last_interstitial_level = level_number
	_interstitial_showing = true
	_interstitial_ad.show()
	return true


func _on_interstitial_closed() -> void:
	_release_interstitial_ad()
	_load_interstitial_ad()


func _on_interstitial_failed_to_show(error: AdError) -> void:
	push_warning("PK Adventure: interstitial failed to show: %s" % error.message)
	_release_interstitial_ad()
	_load_interstitial_ad()


func _release_interstitial_ad() -> void:
	if is_instance_valid(_interstitial_ad):
		_interstitial_ad.destroy()
	_interstitial_ad = null
	_interstitial_showing = false


func _exit_tree() -> void:
	if is_instance_valid(_banner_ad):
		_banner_ad.destroy()
		_banner_ad = null
	_release_interstitial_ad()
	_release_rewarded_ad()
