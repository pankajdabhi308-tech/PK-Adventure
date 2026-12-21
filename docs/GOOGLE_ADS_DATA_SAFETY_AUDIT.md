# Google Ads Data Safety Audit — TASK 04

Audit date: 2026-12-20

## Scope and exact project dependencies

- Godot: 4.3
- Android package: `com.pkadventure.game`
- Poing Studios Godot AdMob plugin: v4.3.1
- Google Mobile Ads SDK dependency in the pinned plugin: `com.google.android.gms:play-services-ads:24.9.0`
- UMP dependency used by the native privacy-options bridge: `com.google.android.ump:user-messaging-platform:3.2.0`
- Current app code uses Google's published test ad unit IDs; production ad IDs are not configured or approved.

The Google Mobile Ads SDK 24.9.0 release notes dated 2025-12-11 list bug fixes and performance improvements. They do not publish a version-specific Data Safety collection matrix. Google's current legacy SDK disclosure page is explicitly for SDK 25.6.0, not 24.9.0. Therefore the vendor disclosure below is the best published baseline available, but it is not represented as an exact 24.9.0 version-specific declaration. Recheck the vendor disclosure when upgrading the SDK and before completing the Play Console form.

## Actual merged APK permission evidence

Source artifact: Android debug build run `50648998727`, permission audit artifact `17375626829` (379-byte report). The report was downloaded and inspected.

Observed permissions:

- `android.permission.INTERNET`
- `android.permission.ACCESS_NETWORK_STATE`
- `com.google.android.gms.permission.AD_ID`
- `android.permission.AD_ID`
- `android.permission.ACCESS_ADSERVICES_AD_ID`
- `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`
- `android.permission.ACCESS_ADSERVICES_TOPICS`
- `android.permission.WAKE_LOCK`
- `android.permission.FOREGROUND_SERVICE`
- App-scoped `com.pkadventure.game.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`

The merged APK report did not contain CAMERA, RECORD_AUDIO, CONTACTS, CALL_LOG, PHONE, LOCATION, SMS, or broad-storage permissions.

Interpretation:
- The Google Play services Advertising ID permission is present in the final APK. Google documents that the Mobile Ads SDK may declare and merge this permission from its library manifest; it does not need to appear in the app's own source manifest.
- The additional `android.permission.AD_ID` and three `ACCESS_ADSERVICES_*` declarations are also present in the actual merged APK and are therefore recorded as observed facts.
- A manifest permission is evidence of declared capability/permission, not by itself proof that a particular API was invoked or that data was transmitted during a specific session.

## Vendor-published Google Mobile Ads data behavior

Google's current Google Play Data disclosure for the Legacy Mobile Ads SDK (page states it reflects SDK 25.6.0) says the SDK automatically collects and shares these categories for advertising, analytics and fraud prevention:

1. IP address — may be used to estimate general device location.
2. User product interactions — examples include app launch, taps and video views.
3. Diagnostic information — examples include crash logs, app launch time, hang rate and energy usage.
4. Device and account identifiers — examples include Android Advertising ID, App Set ID and, if applicable, other identifiers related to signed-in accounts.

The same vendor page says this data is encrypted in transit using TLS. It also says Android Advertising ID collection is optional and can be prevented by changing the app manifest; Limited Ads is one feature that may disable transmission of the Advertising ID or other data.

Important version limitation: the published page describes 25.6.0. The project currently pins 24.9.0. The 24.9.0 release note itself only reports bug fixes and performance improvements; it does not establish a separate data-collection list. Use the categories above as the vendor's current disclosure baseline and confirm exact applicability to 24.9.0 before final Play Console submission.

## Android AdServices / Privacy Sandbox note

The merged APK declares:

- `android.permission.ACCESS_ADSERVICES_AD_ID`
- `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`
- `android.permission.ACCESS_ADSERVICES_TOPICS`

Google's AdMob Privacy Sandbox documentation historically described Topics and Attribution Reporting API integration and these permissions for Legacy Mobile Ads SDK 22.4.0. The same official page now cautions that Android Privacy Sandbox was deprecated on 2025-10-17. Because the current 24.9.0 merged APK still contains these declarations, this audit records them, but does not infer that the deprecated APIs are actively invoked at runtime. Runtime API tracing or explicit Google confirmation would be needed to make that stronger claim. Do not remove permissions based only on the deprecation notice.

## First-party app source inspection

The game stores progression locally at `user://pk_adventure_progress.cfg`. Inspection of the current first-party game scripts and project settings found no first-party `HTTPRequest`, `HTTPClient`, `WebSocket`, Firebase or analytics integration. This is a source-code inspection result, not a network-capture result. Google Mobile Ads SDK traffic is separate and must be included in the Data Safety disclosure.

## Data Safety preparation — draft mapping, not a submitted declaration

Based on Google's current vendor disclosure, the Play Console form should be reviewed for these SDK-related data types and purposes:

| Vendor data category | Data Safety mapping to review | Vendor-stated purposes |
|---|---|---|
| IP address | Approximate location, if used to infer general location | Advertising, analytics, fraud prevention |
| App launches, taps, video views | App interactions | Advertising, analytics, fraud prevention |
| Crash logs, app launch time, hang rate, energy usage | App performance / diagnostics | Advertising, analytics, fraud prevention |
| Advertising ID, App Set ID, account-related identifiers where applicable | Device or other IDs | Advertising, analytics, fraud prevention |

- Sharing: Google's SDK disclosure says it collects and shares these categories; the developer must reflect third-party SDK behavior in the app's form.
- Security: Google's disclosure says SDK-collected user data is encrypted in transit using TLS.
- Retention: no retention period is asserted in this audit because the cited vendor page does not provide one.
- App-owned local progress: the observed save file is local; first-party source inspection did not find a first-party upload path.
- The final Play Console answers must also account for the exact shipped SDK version, app configuration, live ad settings, and any future optional SDK features. The developer/owner remains responsible for the final declaration.

## Evidence and official references

- Google Mobile Ads SDK Data Safety disclosure (current Legacy page, explicitly version 25.6.0): https://developers.google.com/admob/android/privacy/play-data-disclosure
- Google Mobile Ads SDK 24.9.0 release notes: https://developers.google.com/admob/android/rel-notes
- AdMob Privacy Sandbox / AdServices permissions and deprecation notice: https://developers.google.com/admob/android/privacy/sandbox
- Google Play Advertising ID policy and manifest permission behavior: https://support.google.com/googleplay/android-developer/answer/6048248
- Google Play Data Safety form and third-party SDK responsibility: https://support.google.com/googleplay/android-developer/answer/10787469

## Verification boundary

This audit is based on the exact merged APK permission report, repository source inspection and current official Google documentation. It does not include packet capture, runtime API tracing, a Play Console declaration submission, or a device-specific observation of Advertising ID access. Do not claim those checks have been performed.
