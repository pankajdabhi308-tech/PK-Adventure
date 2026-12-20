#!/usr/bin/env python3
"""Validate the structure and integrity of a Godot Android App Bundle."""
from pathlib import Path, PurePosixPath
import sys
import zipfile

REQUIRED_MEMBERS = {
    "BundleConfig.pb",
    "base/manifest/AndroidManifest.xml",
    "base/lib/arm64-v8a/libgodot_android.so",
    "base/lib/armeabi-v7a/libgodot_android.so",
    "base/assets/project.binary",
    "base/assets/scenes/main.tscn.remap",
    "base/assets/scripts/game.gd.remap",
    "base/assets/scripts/player.gd.remap",
}


def validate_aab_archive(bundle: Path) -> list[str]:
    """Return archive member names or raise ValueError when AAB is malformed."""
    if not bundle.is_file() or bundle.stat().st_size <= 1_000_000:
        raise ValueError("AAB missing or unexpectedly small")
    try:
        with zipfile.ZipFile(bundle) as archive:
            names = archive.namelist()
            if len(names) != len(set(names)):
                raise ValueError("AAB contains duplicate ZIP member paths")
            for name in names:
                path = PurePosixPath(name)
                if name.startswith("/") or "\\" in name or ".." in path.parts:
                    raise ValueError(f"AAB contains an unsafe ZIP member path: {name}")
            corrupt = archive.testzip()
            if corrupt is not None:
                raise ValueError(f"Corrupt AAB member: {corrupt}")
            missing = sorted(REQUIRED_MEMBERS - set(names))
            if missing:
                raise ValueError(f"AAB is missing required bundle/game files: {missing}")
            return sorted(names)
    except zipfile.BadZipFile as error:
        raise ValueError(f"AAB is not a valid ZIP archive: {error}") from error


def main() -> None:
    bundle = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("build/PKAdventure-release.aab")
    members = validate_aab_archive(bundle)
    print(f"AAB archive checks passed: {bundle} ({bundle.stat().st_size} bytes)")
    print(f"Verified {len(members)} bundle entries, base manifest, ARM64/ARMv7 runtimes and game data.")


if __name__ == "__main__":
    main()
