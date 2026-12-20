#!/usr/bin/env python3
"""Validate the structure and integrity of a Godot Android App Bundle."""
from pathlib import Path
import sys
import zipfile

bundle = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("build/PKAdventure-release.aab")
assert bundle.is_file() and bundle.stat().st_size > 1_000_000, "AAB missing or unexpectedly small"

with zipfile.ZipFile(bundle) as archive:
    names = archive.namelist()
    assert len(names) == len(set(names)), "AAB contains duplicate ZIP member paths"
    assert all(not name.startswith("/") and ".." not in Path(name).parts for name in names), "AAB contains unsafe ZIP member path"
    corrupt = archive.testzip()
    assert corrupt is None, f"Corrupt AAB member: {corrupt}"
    members = set(names)

required = {
    "BundleConfig.pb",
    "base/manifest/AndroidManifest.xml",
    "base/lib/arm64-v8a/libgodot_android.so",
    "base/lib/armeabi-v7a/libgodot_android.so",
    "base/assets/project.binary",
    "base/assets/scenes/main.tscn.remap",
    "base/assets/scripts/game.gd.remap",
    "base/assets/scripts/player.gd.remap",
}
missing = sorted(required - members)
assert not missing, f"AAB is missing required bundle/game files: {missing}"

print(f"AAB archive checks passed: {bundle} ({bundle.stat().st_size} bytes)")
print("Verified bundle metadata, base manifest, ARM64/ARMv7 Godot runtimes, project data, main scene and gameplay scripts.")
