# Godot 4.3 Headless Startup Investigation — 2026-12-20

## Findings from latest main-branch CI

- Commit under investigation: `33a15b12019ae8cd23ea72980fb7c76249e1289d`.
- Godot workflow `50639530485` reported Actions success, but its log contains `AdMob iOS plugin not found. Installing...` followed by `handle_crash: Program crashed with signal 11`.
- The same headless scene smoke log contains repeated dummy-renderer `Parameter "m" is null` / `mesh_get_surface_count` diagnostics and an `ObjectDB instances leaked at exit` warning.
- Android workflow `50639530483` passed import, scene smoke, source checks and CI debug key setup; Gradle template installation was still in progress at the last review.

## Upstream plugin source review

Pinned Poing Studios AdMob plugin tag `v4.3.1` was inspected:

- `platforms/godot_editor/addons/admob/admob.gd` calls `BinaryInstaller.install_missing_binaries_sync()` from the editor plugin's `_enter_tree()`.
- `platforms/godot_editor/addons/admob/internal/handlers/ios_handler.gd` checks whether the iOS package exists and, if not, prints `AdMob iOS plugin not found. Installing...` before starting an iOS template download.
- This project targets Android; the iOS message is optional plugin setup, not evidence that the game requires iOS support.

This narrows the observed crash to the AdMob editor plugin's synchronous missing-binary installation path during headless editor startup. It does **not** prove which exact native call crashes or establish that Android runtime is affected. No plugin code, project plugin activation, export settings, or gameplay files were changed.

## Diagnostic tooling

Added `tests/validate_godot_startup_log.py` and `tests/test_startup_log_audit.py`:

- Native crash markers (signal crash / SIGSEGV) are fatal.
- GDScript parse/load errors are fatal.
- Dummy-renderer mesh and ObjectDB messages are reported separately as renderer/exit diagnostics.
- The tool is intentionally not wired into current workflows yet: logs contain the native crash marker, and making workflows fail before isolating plugin behavior would block otherwise useful APK build validation. Wire it after the headless import path is corrected or safely isolated.

## Validation

- Local unit tests: 4 passed (native signal 11, script parse error, dummy renderer classification, clean log).
- Gameplay Freeze maintained. No scenes, hero movement, controls, levels, rewards, enemies, obstacles, lives, progression, or gameplay UI changed.
