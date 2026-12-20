#!/usr/bin/env python3
"""Static Android export security/compatibility checks for PK-Adventure."""
from pathlib import Path
import re

cfg = Path("export_presets.cfg").read_text(encoding="utf-8")
project = Path("project.godot").read_text(encoding="utf-8")

def require(pattern: str, description: str) -> None:
    if not re.search(pattern, cfg, re.MULTILINE):
        raise SystemExit(f"Android export check failed: {description}")

require(r'^name="Android"$', "Android export preset exists")
require(r'^gradle_build/min_sdk="24"$', "minimum Android API must remain 24")
require(r'^gradle_build/target_sdk="36"$', "target Android API must remain 36")
require(r'^package/unique_name="com\\.pkadventure\\.game"$', "application ID must remain com.pkadventure.game")
require(r'^architectures/arm64-v8a=true$', "arm64-v8a export must be enabled")
require(r'^architectures/armeabi-v7a=true$', "armeabi-v7a export must be enabled")
require(r'^user_data_backup/allow=false$', "Android app data backup must remain disabled")
require(r'^permissions/custom_permissions=PackedStringArray\\(\\)$', "no unreviewed custom Android permissions may be added")

if 'run/main_scene="res://scenes/main.tscn"' not in project:
    raise SystemExit("Android export check failed: main scene configuration is missing")

print("Android export configuration checks passed (API 24–36, package, ABIs, backup, permissions, main scene).")
