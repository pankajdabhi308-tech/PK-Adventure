#!/usr/bin/env python3
"""Set Godot Android Gradle export format without leaving a modified preset."""
from pathlib import Path
import re
import sys

if len(sys.argv) != 2 or sys.argv[1] not in {"apk", "aab"}:
    raise SystemExit("Usage: set_android_export_format.py apk|aab")

path = Path("export_presets.cfg")
source = path.read_text(encoding="utf-8")
value = "0" if sys.argv[1] == "apk" else "1"
pattern = r"(?m)^gradle_build/export_format=.*$"
if re.search(pattern, source):
    updated, count = re.subn(pattern, f"gradle_build/export_format={value}", source)
    if count != 1:
        raise SystemExit("Expected exactly one Android export format setting")
else:
    anchor = 'gradle_build/use_gradle_build=true'
    if source.count(anchor) != 1:
        raise SystemExit("Could not identify the single Android Gradle export setting")
    updated = source.replace(anchor, anchor + f"\ngradle_build/export_format={value}", 1)
path.write_text(updated, encoding="utf-8")
if f"gradle_build/export_format={value}" not in updated:
    raise SystemExit("Failed to set Android export format")
print(f"Godot Android export format set to {sys.argv[1].upper()} (value {value}).")
