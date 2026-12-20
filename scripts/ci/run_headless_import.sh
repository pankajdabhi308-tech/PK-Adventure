#!/usr/bin/env bash
set -euo pipefail

# The pinned AdMob editor plugin synchronously installs optional binaries in
# _enter_tree(), which crashes Godot 4.3 headless editor startup on CI.
# Keep the plugin files installed, but disable only the editor plugin for the
# import pass. Restore project.godot even if Godot exits abnormally.
PROJECT_FILE="project.godot"
BACKUP_FILE="$(mktemp)"
cp "$PROJECT_FILE" "$BACKUP_FILE"
restore_project() {
  cp "$BACKUP_FILE" "$PROJECT_FILE"
  rm -f "$BACKUP_FILE"
}
trap restore_project EXIT

python3 - <<'PY'
from pathlib import Path
path = Path("project.godot")
text = path.read_text(encoding="utf-8")
enabled = 'enabled=PackedStringArray("res://addons/admob/plugin.cfg")'
disabled = "enabled=PackedStringArray()"
if text.count(enabled) != 1:
    raise SystemExit("Expected exactly one enabled pinned AdMob editor plugin setting")
path.write_text(text.replace(enabled, disabled, 1), encoding="utf-8")
PY

set -o pipefail
godot --headless --editor --path . --quit 2>&1 | tee /tmp/godot-import.log
