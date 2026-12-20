#!/usr/bin/env python3
"""Validate the structure and integrity of a Godot Android APK."""
from pathlib import Path, PurePosixPath
import sys
import zipfile

REQUIRED_MEMBERS = {
    "AndroidManifest.xml",
    "lib/arm64-v8a/libgodot_android.so",
    "lib/armeabi-v7a/libgodot_android.so",
    "assets/project.binary",
    "assets/scenes/main.tscn.remap",
    "assets/scripts/game.gd.remap",
    "assets/scripts/player.gd.remap",
}


def validate_apk_archive(apk: Path) -> list[str]:
    """Return archive member names or raise ValueError when APK is malformed."""
    if not apk.is_file() or apk.stat().st_size <= 1_000_000:
        raise ValueError("APK missing or unexpectedly small")
    try:
        with zipfile.ZipFile(apk) as archive:
            names = archive.namelist()
            if len(names) != len(set(names)):
                raise ValueError("APK contains duplicate ZIP member paths")
            for name in names:
                path = PurePosixPath(name)
                if name.startswith("/") or "\\" in name or ".." in path.parts:
                    raise ValueError(f"APK contains an unsafe ZIP member path: {name}")
            bad_member = archive.testzip()
            if bad_member is not None:
                raise ValueError(f"Corrupt APK member: {bad_member}")
            missing = sorted(REQUIRED_MEMBERS - set(names))
            if missing:
                raise ValueError(f"APK is missing required Android/game files: {missing}")
            return sorted(names)
    except zipfile.BadZipFile as error:
        raise ValueError(f"APK is not a valid ZIP archive: {error}") from error


def main() -> None:
    apk = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("build/PKAdventure-debug.apk")
    members = validate_apk_archive(apk)
    print(f"APK archive checks passed: {apk} ({apk.stat().st_size} bytes)")
    print(f"Verified {len(members)} APK archive entries, Android manifest, ARM64/ARMv7 Godot runtimes and game data.")


if __name__ == "__main__":
    main()
