package com.pkadventure.privacy;

import android.app.Activity;
import android.util.ArraySet;

import com.google.android.ump.ConsentInformation;
import com.google.android.ump.FormError;
import com.google.android.ump.UserMessagingPlatform;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.Set;

/**
 * Minimal Godot 4.3 Android Plugin v2 bridge for the Google UMP privacy
 * options entry point. This class does not collect consent itself; the
 * existing Poing Studios v4.3.1 UMP flow remains the source of consent updates.
 */
public final class PKPrivacyOptionsPlugin extends GodotPlugin {
    private static final int STATUS_UNKNOWN = 0;
    private static final int STATUS_NOT_REQUIRED = 1;
    private static final int STATUS_REQUIRED = 2;

    public PKPrivacyOptionsPlugin(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        return "PKPrivacyOptions";
    }

    @Override
    public Set<SignalInfo> getPluginSignals() {
        Set<SignalInfo> signals = new ArraySet<>();
        signals.add(new SignalInfo(
                "privacy_options_form_dismissed",
                Boolean.class,
                String.class,
                Boolean.class,
                Integer.class
        ));
        return signals;
    }

    private ConsentInformation getConsentInformation(Activity activity) {
        if (activity == null) {
            return null;
        }
        return UserMessagingPlatform.getConsentInformation(activity);
    }

    private int mapPrivacyOptionsStatus(ConsentInformation information) {
        if (information == null) {
            return STATUS_UNKNOWN;
        }
        ConsentInformation.PrivacyOptionsRequirementStatus status =
                information.getPrivacyOptionsRequirementStatus();
        if (status == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED) {
            return STATUS_REQUIRED;
        }
        if (status == ConsentInformation.PrivacyOptionsRequirementStatus.NOT_REQUIRED) {
            return STATUS_NOT_REQUIRED;
        }
        return STATUS_UNKNOWN;
    }

    @UsedByGodot
    public int get_privacy_options_requirement_status() {
        Activity activity = getActivity();
        return mapPrivacyOptionsStatus(getConsentInformation(activity));
    }

    @UsedByGodot
    public boolean can_request_ads() {
        Activity activity = getActivity();
        ConsentInformation information = getConsentInformation(activity);
        return information != null && information.canRequestAds();
    }

    /**
     * Must be invoked only from a user-facing action. UMP requires this
     * presentation call to run on the Android main thread.
     */
    @UsedByGodot
    public void show_privacy_options_form() {
        runOnHostThread(() -> {
            Activity activity = getActivity();
            ConsentInformation information = getConsentInformation(activity);
            if (information == null) {
                emitPrivacyResult(false, "Android Activity or UMP consent information unavailable", false, STATUS_UNKNOWN);
                return;
            }

            int status = mapPrivacyOptionsStatus(information);
            if (status != STATUS_REQUIRED) {
                emitPrivacyResult(false, "Privacy options form is not required", information.canRequestAds(), status);
                return;
            }

            UserMessagingPlatform.showPrivacyOptionsForm(activity, (FormError error) -> {
                int updatedStatus = mapPrivacyOptionsStatus(information);
                boolean canRequestAds = information.canRequestAds();
                String message = error == null ? "" : error.getMessage();
                emitPrivacyResult(error == null, message, canRequestAds, updatedStatus);
            });
        });
    }

    private void emitPrivacyResult(boolean success, String message, boolean canRequestAds, int status) {
        emitSignal(
                "privacy_options_form_dismissed",
                success,
                message == null ? "" : message,
                canRequestAds,
                status
        );
    }
}
