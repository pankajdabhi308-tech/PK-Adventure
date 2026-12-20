# CI Startup Diagnostics — 2026-12-20

## Scope

This note records a non-gameplay startup issue found in the Godot 4.3 headless validation logs. Gameplay files and behavior were not modified.

## Evidence

- GitHub Actions run: `50639409835`
- Commit tested: `d0f96d988be0506698c48fa75e36eaf087c9583b`
- Godot 4.3 import and scene smoke-test steps were marked successful by Actions.
- The import log nevertheless contains a native Godot crash report:
  - `AdMob iOS plugin not found. Installing...`
  - `handle_crash: Program crashed with signal 11`
- The scene smoke-test log also reports repeated dummy-renderer errors:
  - `ERROR: Parameter "m" is null.`
  - `mesh_get_surface_count (servers/rendering/dummy/storage/mesh_storage.h:120)`
  - `ObjectDB instances leaked at exit`
- The workflow currently checks script parse-error strings but does not fail on the native crash marker or dummy-renderer errors. Therefore a green workflow result alone does not establish a clean headless startup.

## Assessment

- The crash appears in the editor import phase while the pinned AdMob editor plugin reports an iOS plugin installation attempt. This is a correlation, not a proven root cause.
- Dummy-renderer mesh messages are emitted during the headless scene smoke test. Their impact on a real Android renderer is unknown.
- The Godot source checks, AdMob API source checks, Android configuration checks, and source archive upload all passed in run `50639409835`.
- Android APK run `50639409782` passed its import, smoke-test, and source-check steps at the time of this note; its later Gradle/export/artifact steps were still running.

## Safe follow-up

1. Reproduce the import with verbose logging and isolate whether the AdMob editor plugin's iOS installer causes the signal-11 crash.
2. Check the plugin's documented headless/editor activation behavior before changing plugin activation or installer behavior.
3. Determine whether dummy-renderer mesh errors originate from project scene resources or Godot's headless renderer. Do not alter gameplay scenes, meshes, controls, or levels before owner gameplay testing.
4. Harden CI log checks only after the expected benign/non-benign messages are classified, so the workflow neither hides a crash nor creates a false failure.

## Freeze

No gameplay scripts, scenes, controls, level layouts, rewards, lives, or gameplay UI were changed as part of this diagnostic.
