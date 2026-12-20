#!/usr/bin/env python3
"""Configure the generated Godot 4.3 Android template and install PK's UMP bridge."""
from pathlib import Path
import re
import shutil

ROOT = Path(__file__).resolve().parents[2]
ANDROID_ROOT = ROOT / "android" / "build"
CONFIG = ANDROID_ROOT / "config.gradle"
APP_DIR = ANDROID_ROOT / "app"
APP_GRADLE = APP_DIR / "build.gradle"
MANIFEST = APP_DIR / "AndroidManifest.xml"
BRIDGE_SOURCE = ROOT / "scripts" / "android" / "PKPrivacyOptionsPlugin.java"
BRIDGE_DEST = APP_DIR / "src" / "com" / "pkadventure" / "privacy" / "PKPrivacyOptionsPlugin.java"
UMP_DEPENDENCY = 'implementation "com.google.android.ump:user-messaging-platform:3.2.0"'
PLUGIN_META = (
    '<meta-data android:name="org.godotengine.plugin.v2.PKPrivacyOptions" '
    'android:value="com.pkadventure.privacy.PKPrivacyOptionsPlugin" />'
)

for required in (CONFIG, APP_GRADLE, MANIFEST, BRIDGE_SOURCE):
    if not required.is_file():
        raise SystemExit(f"Required Godot 4.3 Android template/bridge file is missing: {required}")

# Preserve the existing SDK configuration behavior and fail if the template shape changes.
config = CONFIG.read_text(encoding="utf-8")
patterns = {
    "compileSdk": (r"(compileSdk\\s*:\\s*)\\d+", "compileSdk : 36"),
    "targetSdk": (r"(targetSdk\\s*:\\s*)\\d+", "targetSdk : 36"),
    "buildTools": (r"(buildTools\\s*:\\s*)'[^']+'", "buildTools : '36.0.0'"),
}
for name, (pattern, replacement) in patterns.items():
    updated, count = re.subn(pattern, replacement, config, count=1)
    if count != 1:
        raise SystemExit(f"Could not patch exactly one {name} setting in {CONFIG}")
    config = updated
CONFIG.write_text(config, encoding="utf-8")

# The pinned Mobile Ads 24.9.0 line resolves UMP 3.2.0. Pin it explicitly so
# the bridge compile classpath is deterministic and cannot silently drift.
gradle = APP_GRADLE.read_text(encoding="utf-8")
if gradle.count("dependencies {") != 1:
    raise SystemExit(f"Expected exactly one dependencies block in {APP_GRADLE}")
if UMP_DEPENDENCY not in gradle:
    gradle = gradle.replace("dependencies {", f"dependencies {{\\n    {UMP_DEPENDENCY}", 1)
APP_GRADLE.write_text(gradle, encoding="utf-8")

# Godot Android Plugin v2 loads the initializer from application manifest metadata.
manifest = MANIFEST.read_text(encoding="utf-8")
if manifest.count("org.godotengine.plugin.v2.PKPrivacyOptions") > 1:
    raise SystemExit("Duplicate PKPrivacyOptions plugin metadata found in Android manifest")
if "org.godotengine.plugin.v2.PKPrivacyOptions" not in manifest:
    if manifest.count("</application>") != 1:
        raise SystemExit("Expected exactly one application closing tag in Android manifest")
    manifest = manifest.replace("</application>", f"        {PLUGIN_META}\\n    </application>", 1)
MANIFEST.write_text(manifest, encoding="utf-8")

# The Godot 4.3 app template compiles Java sources from app/src.
gradle = APP_GRADLE.read_text(encoding="utf-8")
if "java.srcDirs = ['src']" not in gradle:
    raise SystemExit("Godot Android template Java source root changed; refusing to install bridge")
BRIDGE_DEST.parent.mkdir(parents=True, exist_ok=True)
shutil.copy2(BRIDGE_SOURCE, BRIDGE_DEST)

# Read-back checks make repeated template setup idempotent and fail closed.
config = CONFIG.read_text(encoding="utf-8")
manifest = MANIFEST.read_text(encoding="utf-8")
gradle = APP_GRADLE.read_text(encoding="utf-8")
for expected in ("compileSdk : 36", "targetSdk : 36", "buildTools : '36.0.0'"):
    if expected not in config:
        raise SystemExit(f"Android Gradle config verification failed: {expected}")
if gradle.count(UMP_DEPENDENCY) != 1:
    raise SystemExit("UMP dependency pin missing or duplicated")
if manifest.count(PLUGIN_META) != 1:
    raise SystemExit("PKPrivacyOptions manifest registration missing or duplicated")
if not BRIDGE_DEST.is_file() or BRIDGE_DEST.read_bytes() != BRIDGE_SOURCE.read_bytes():
    raise SystemExit("PKPrivacyOptions bridge source copy verification failed")

print("Godot 4.3 Android template configured: SDK 36, UMP 3.2.0 and PKPrivacyOptions plugin v2.")
