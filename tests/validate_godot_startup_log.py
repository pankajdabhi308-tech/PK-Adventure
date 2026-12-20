#!/usr/bin/env python3
"""Classify Godot headless startup logs without confusing renderer diagnostics with crashes."""
from __future__ import annotations
import argparse
import re
import sys
from pathlib import Path

FATAL_PATTERNS = (
    re.compile(r"Program crashed with signal\\s+\\d+", re.IGNORECASE),
    re.compile(r"handle_crash:\\s*Program crashed", re.IGNORECASE),
    re.compile(r"Segmentation fault|SIGSEGV", re.IGNORECASE),
)
SCRIPT_ERROR_PATTERNS = (
    re.compile(r"SCRIPT ERROR:", re.IGNORECASE),
    re.compile(r"Parse Error:", re.IGNORECASE),
    re.compile(r"Failed to load script", re.IGNORECASE),
)
RENDERER_WARNING_PATTERNS = (
    re.compile(r'ERROR:\\s*Parameter "m" is null\\.'),
    re.compile(r"mesh_get_surface_count.*dummy/storage/mesh_storage", re.IGNORECASE),
    re.compile(r"ObjectDB instances leaked at exit", re.IGNORECASE),
)

def classify(text: str) -> tuple[list[str], list[str], list[str]]:
    fatal = [line.strip() for line in text.splitlines() if any(p.search(line) for p in FATAL_PATTERNS)]
    script = [line.strip() for line in text.splitlines() if any(p.search(line) for p in SCRIPT_ERROR_PATTERNS)]
    renderer = [line.strip() for line in text.splitlines() if any(p.search(line) for p in RENDERER_WARNING_PATTERNS)]
    return fatal, script, renderer

def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("logs", nargs="+", type=Path, help="Godot log files to inspect")
    args = parser.parse_args(argv)
    contents = []
    for path in args.logs:
        if not path.is_file():
            print(f"MISSING: {path}", file=sys.stderr)
            return 1
        contents.append(path.read_text(encoding="utf-8", errors="replace"))
    fatal, script, renderer = classify("\\n".join(contents))
    for label, rows in (("FATAL", fatal), ("SCRIPT_ERROR", script), ("RENDERER_DIAGNOSTIC", renderer)):
        for row in rows:
            print(f"{label}: {row}")
    if fatal:
        print(f"Startup audit failed: {len(fatal)} native crash marker(s).")
        return 2
    if script:
        print(f"Startup audit failed: {len(script)} script error marker(s).")
        return 1
    if renderer:
        print(f"Startup audit warning: {len(renderer)} renderer/exit diagnostic marker(s); inspect on target device.")
    else:
        print("Startup log audit passed: no known fatal or script-error markers.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
