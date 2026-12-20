extends RefCounted
class_name PKConsentPolicy

const STATUS_UNKNOWN: int = 0
const STATUS_NOT_REQUIRED: int = 1
const STATUS_REQUIRED: int = 2


# Ad requests are allowed only after a successful UMP information update,
# with the native bridge available, and when UMP itself grants permission.
static func can_request_ads(
		consent_info_updated: bool,
		bridge_available: bool,
		ump_allows_ads: bool
	) -> bool:
	return consent_info_updated and bridge_available and ump_allows_ads


static func is_privacy_options_required(
		consent_info_updated: bool,
		bridge_available: bool,
		requirement_status: int
	) -> bool:
	return (
		consent_info_updated
		and bridge_available
		and requirement_status == STATUS_REQUIRED
	)


static func should_load_initial_consent_form(
		consent_info_updated: bool,
		form_available: bool,
		consent_is_required: bool
	) -> bool:
	return consent_info_updated and form_available and consent_is_required
