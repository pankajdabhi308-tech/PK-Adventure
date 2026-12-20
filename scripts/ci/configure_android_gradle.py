#!/usr/bin/env python3
"""Patch the generated Godot 4.3 Android Gradle template for current AdMob/Play requirements."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[2]
CONFIG = ROOT / "android" / "build" / "app" / "config.gradle"
if not CONFIG.is_file():
    raise SystemExit(f"Android Gradle template config is missing: {CONFIG}")

source = CONFIG.read_text(encoding="utf-8")
patterns = {
    "compileSdk": (r"(compileSdk\s*:\s*)\d+", "compileSdk : 36"),
    "targetSdk": (r"(targetSdk\s*:\s*)\d+", "targetSdk : 36"),
    "buildTools": (r"(buildTools\s*:\s*)'[^']+'", "buildTools : '36.0.0'"),
}
for name, (pattern, replacement) in patterns.items():
    updated, count = re.subn(pattern, replacement, source, count=1)
    if count != 1:
        raise SystemExit(f"Could not patch exactly one {name} setting in {CONFIG}")
    source = updated

CONFIG.write_text(source, encoding="utf-8")
for expected in ("compileSdk : 36", "targetSdk : 36", "buildTools : '36.0.0'"):
    if expected not in source:
        raise SystemExit(f"Android Gradle config verification failed: {expected}")

print("Godot 4.3 Android Gradle template configured: compileSdk 36, targetSdk 36, buildTools 36.0.0.")
