from pathlib import Path
import sys
import zipfile

apk = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("build/PKAdventure-debug.apk")
assert apk.is_file() and apk.stat().st_size > 1_000_000, "APK missing or unexpectedly small"

with zipfile.ZipFile(apk) as archive:
    names = archive.namelist()
    assert len(names) == len(set(names)), "APK contains duplicate ZIP member paths"
    assert all(not name.startswith("/") and ".." not in Path(name).parts for name in names), "APK contains an unsafe ZIP member path"
    bad_member = archive.testzip()
    assert bad_member is None, f"Corrupt APK member: {bad_member}"
    members = set(names)

required = {
    "AndroidManifest.xml",
    "lib/arm64-v8a/libgodot_android.so",
    "lib/armeabi-v7a/libgodot_android.so",
    "assets/project.binary",
    "assets/scenes/main.tscn.remap",
    "assets/scripts/game.gd.remap",
    "assets/scripts/player.gd.remap",
}
missing = sorted(required - members)
assert not missing, f"APK is missing required Android/game files: {missing}"

print(f"APK archive checks passed: {apk} ({apk.stat().st_size} bytes)")
print("Verified Android manifest, arm64-v8a and armeabi-v7a Godot runtimes, project data, main scene, and gameplay scripts.")
