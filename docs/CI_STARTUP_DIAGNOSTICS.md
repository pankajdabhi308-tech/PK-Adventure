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

## CI enforcement update — 2026-12-20

- Godot run `50639870696` on commit `eb62d45436a3208299baa4107d6cf721dcb10d66` completed all steps successfully, including the four startup classifier unit tests. Its actual import log still contains the AdMob iOS installation message followed by signal 11; the smoke log still emits dummy-renderer diagnostics and ObjectDB leak warning.
- The pinned upstream tag source confirms the iOS handler calls `check_dependencies()` and starts an iOS download if the iOS package is missing. The editor plugin's `_enter_tree()` calls `BinaryInstaller.install_missing_binaries_sync()`. However, the v4.3.1 source tree API listing does not include the referenced `binary_installer.gd` file, while the packaged release evidently does; therefore exact execution internals remain unverified.
- Added a real-log audit step to both Godot and Android workflows. It fails CI for native crash markers or GDScript load/parse errors, while reporting dummy-renderer/ObjectDB diagnostics separately as warnings. This prevents a green CI result from hiding the observed native crash.
- Commits: `73759d63b670e63068d77938ddda31936f08a118` and `2086f7c0f8d63a286e15d129a9acdaa7692a6311`.

## Diagnostic tooling

Added `tests/validate_godot_startup_log.py` and `tests/test_startup_log_audit.py`:

- Native crash markers (signal crash / SIGSEGV) are fatal.
- GDScript parse/load errors are fatal.
- Dummy-renderer mesh and ObjectDB messages are reported separately as renderer/exit diagnostics.
- The tool is now run against actual import and smoke logs in both workflows. Native crash and script errors fail the workflow; dummy-renderer/ObjectDB diagnostics remain warnings pending classification.

## Validation

- Local unit tests: 4 passed (native signal 11, script parse error, dummy renderer classification, clean log).
- Gameplay Freeze maintained. No scenes, hero movement, controls, levels, rewards, enemies, obstacles, lives, progression, or gameplay UI changed.


## CI isolation update — 2026-12-20

- The first enforced audit on commit `0fe560cfd026a5b5f85c45f8e0a11f7eb72fc8c0` correctly failed both Godot run `50640034981` and Android run `50640035019` at the actual-log audit step. This is expected evidence that the native signal-11 marker is no longer hidden; APK export did not run and no APK artifact was produced.
- Added `scripts/ci/run_headless_import.sh`. It temporarily disables only the AdMob editor-plugin activation in `project.godot` for the headless editor import, runs Godot with shell `pipefail`, and restores the original project file through an EXIT trap. The plugin files, Android libraries, export preset and gameplay files are not removed or altered.
- Both `godot-check.yml` and `android-apk.yml` now use that isolated import helper, assert that the AdMob editor plugin setting has been restored, and enable `pipefail` for the scene smoke-test pipeline. This is a CI workaround for the observed editor-plugin startup path, **not proof that the upstream plugin crash is fixed**. The editor plugin remains enabled for Android export; Android runtime and ad behavior still require validation.
- Commits: `d495ae437c1a6d325d232a28841c4f60cb13a3b0`, `698a48a2fe882519434cbe7d30c5075f8121703c`, `0443f751132894c5301cc146ce5727880a87a594`.
- New validation runs on the latest commit `0443f751132894c5301cc146ce5727880a87a594`: Godot `50640196203` and Android `50640196202` were queued at last review. No success or APK artifact is claimed yet.
