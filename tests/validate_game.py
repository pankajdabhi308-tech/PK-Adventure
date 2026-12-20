from pathlib import Path
import configparser
import re

ROOT = Path(__file__).resolve().parents[1]
required = [
    "project.godot",
    "scenes/main.tscn",
    "scripts/game.gd",
    "scripts/player.gd",
    "scripts/audio_manager.gd",
    "scripts/ads_manager.gd",
    "export_presets.cfg",
]
for relative in required:
    path = ROOT / relative
    assert path.is_file() and path.stat().st_size > 0, f"Missing or empty: {relative}"

project = (ROOT / "project.godot").read_text(encoding="utf-8")
game = (ROOT / "scripts/game.gd").read_text(encoding="utf-8")
player = (ROOT / "scripts/player.gd").read_text(encoding="utf-8")
scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
presets = (ROOT / "export_presets.cfg").read_text(encoding="utf-8")

assert 'run/main_scene="res://scenes/main.tscn"' in project
assert 'res://scripts/game.gd' in scene
for marker in (
    "_build_world()", "_build_player()", "_build_camera()", "_build_hud()",
    "_make_coin(", "_on_coin_body_entered(", "_make_hazard(", "_on_hazard_body_entered(", "_make_finish_trigger()",
    "_on_finish_body_entered(", "_restart_level(", "_toggle_pause(",
):
    assert marker in game, f"Missing gameplay component: {marker}"
assert '"collectible_coins"' in game
assert "AudioManagerScript" in game and "_build_audio()" in game
assert game.count("_make_hazard(Vector3(") >= 3, "Expected visible hazard challenges in the base and advanced stages"
assert "current_level >= 2" in game and "current_level >= 3" in game
assert "func _next_level()" in game and "unlocked_level" in game
assert "func _on_level_selected(index: int)" in game and "selected_level" in game
assert "func _build_start_menu(layer: CanvasLayer)" in game
assert 'start_button.text = "START ADVENTURE"' in game
assert "func _start_game()" in game and "player.set_physics_process(true)" in game
assert "game_started and not level_completed" in game
assert "level_select.item_selected.connect(_on_level_selected)" in game
assert '"Level: %d / 3" % current_level' in game
assert 'next_level_button.text = "Next Level"' in game
assert "Careful! Try the jump" in game
assert "func _lose_life(" in game and "GAME OVER!" in game
assert 'life_label.text = "Lives: 3"' in game
assert 'player.connect("fell_out", Callable(self, "_on_player_fell"))' in game
assert "signal fell_out" in player and "fell_out.emit()" in player
assert "tree_color" in game and "ambient_light_color = [" in game
assert "func _make_mountain(" in game and game.count("_make_mountain(Vector3(") >= 4
assert 'mountain.name = "DistantMountain"' in game and "mountain_mesh.bottom_radius = radius" in game
assert "summit_mesh.bottom_radius = radius * 0.28" in game, "Mountain summit detail must be present"
assert "audio_manager.play_coin()" in game
assert "audio_manager.play_jump()" in game
assert "signal jump_started" in player and "jump_started.emit()" in player
assert "func _save_progress()" in game and '"total_score"' in game
assert 'const SAVE_PATH: String = "user://pk_adventure_progress.cfg"' in game
assert "func _load_save_file() -> ConfigFile:" in game and "DirAccess.rename_absolute(" in game
assert "corrupt-" in game and "could not quarantine corrupted save file" in game
assert "func _save_config(save: ConfigFile)" in game and "failed to save progress" in game
assert 'score_label.text = "Score: %d" % total_score' in game
assert "func play_jump()" in (ROOT / "scripts/audio_manager.gd").read_text(encoding="utf-8")
assert "func play_hazard()" in (ROOT / "scripts/audio_manager.gd").read_text(encoding="utf-8")
assert "audio_manager.play_hazard()" in game
assert "AudioStreamWAV.LOOP_FORWARD" in (ROOT / "scripts/audio_manager.gd").read_text(encoding="utf-8")
assert "elapsed_seconds" in game and "Time: %02d:%02d" in game
assert "_load_best_time()" in game and "_save_best_time()" in game
assert "user://pk_adventure_progress.cfg" in game and "Best: --:--" in game
assert "PROCESS_MODE_ALWAYS" in game and "get_tree().paused" in game
assert "Keep the movement pad on the left and jump on the right" in game
assert "button.anchor_left = 0.0" in game and "button.anchor_left = 1.0" in game
assert '_add_touch_button(layer, "▼", Vector2(87, -79), "move_back")' in game, "Bottom movement button must stay inside the screen"
assert "camera.rotation_degrees = Vector3(25, 0, 0)" in game, "Third-person camera must tilt down toward the play area"
assert "func _notification(what: int)" in game, "Android app focus loss must be handled"
assert "NOTIFICATION_APPLICATION_FOCUS_OUT" in game, "App backgrounding notification is required"
assert "Input.action_release(action)" in game, "Virtual controls must be released when app loses focus"
assert 'pause_button.text = "Resume"' in game, "Backgrounding during gameplay must leave the game paused for safe resume"
assert "func _unhandled_input(event: InputEvent)" in game, "Touch camera input handler is required"
assert "event is InputEventScreenDrag" in game and "follow_camera.rotation_degrees.y" in game, "Right-side touchscreen drag must orbit the camera"
assert "clampf(follow_camera.rotation_degrees.x" in game, "Touch camera pitch must be clamped"
assert "camera.global_basis.x" in player and "-camera.global_basis.z" in player, "Player movement must follow camera yaw after orbit"
assert "camera_right.y = 0.0" in player and "camera_forward.y = 0.0" in player, "Camera-relative movement must remain horizontal"
assert "var target_yaw := atan2(-direction.x, -direction.z)" in player, "Hero must turn toward movement direction"
assert "global_rotation.y = lerp_angle(" in player, "Hero facing rotation must be smoothed"
assert "coin_count < 5" in game
for action in ("move_left", "move_right", "move_forward", "move_back", "jump"):
    assert f'"{action}"' in player, f"Missing player control: {action}"
assert 'name="Android"' in presets
assert 'gradle_build/use_gradle_build=true' in presets
assert 'gradle_build/min_sdk="24"' in presets
assert 'gradle_build/target_sdk="36"' in presets
assert 'AdsManager="*res://scripts/ads_manager.gd"' in project
assert 'res://addons/admob/plugin.cfg' in project
assert 'package/unique_name="com.pkadventure.game"' in presets
assert "architectures/arm64-v8a=true" in presets
assert "architectures/armeabi-v7a=true" in presets, "Android export should include 32-bit ARM devices where Godot 4.3 supports them"
assert "func _on_reward_ad_pressed()" in game
assert "func _on_reward_earned(points: int)" in game
assert "reward_ad_button.text = \"WATCH AD FOR +50 BONUS POINTS\"" in game
assert "AdsManager.reward_earned.connect(_on_reward_earned)" in game
assert "func _animate_hero(" in player and "ArmLeft" in game and "ShoeRight" in game

assert "func _make_patrol_enemy(" in game
assert "var spike := CylinderMesh.new()" in game and "spike.top_radius = 0.0" in game, "Hazard spike must use a Godot-supported cone-shaped cylinder mesh"
assert '"patrol_enemies"' in game
assert "sin(Time.get_ticks_msec() * 0.0015 + phase)" in game
assert "total_score += 100" in game
assert "(+100 bonus)" in game

print("PK Adventure source checks passed.")
print("Verified project entry scene, player controls, collectible flow, three-stage progression, lives and game-over flow, themed environments, main menu, level selection, finish trigger, replay, and Android export preset.")

assert "unlocked_level = maxi(unlocked_level, current_level + 1)" in game, "Finishing a stage must persist the next stage unlock"
assert "damage_cooldown = 1.35" in game, "Hazard hits must be debounced"
assert "if lives_remaining <= 0 or level_completed:" in game, "Life loss must stop after game over or completion"

# Save/progression invariants: preserve the existing ConfigFile schema and reject invalid progress.
assert 'clampi(int(save.get_value("progress", "unlocked_level", 1)), 1, 3)' in game, "Loaded unlock progress must stay within the three available levels"
assert 'clampi(int(save.get_value("progress", "selected_level", 1)), 1, unlocked_level)' in game, "Selected level must never exceed the unlocked level"
assert 'maxi(int(save.get_value("progress", "total_score", 0)), 0)' in game, "Loaded score must not become negative"
assert 'if best_time <= 0.0 or elapsed_seconds < best_time:' in game, "Only a first or faster completion may replace the best time"
assert 'save.get_value("level_%d" % current_level, "best_time", 0.0)' in game, "Best time must remain stored per level"
assert 'if selected_stage < 1 or selected_stage > unlocked_level:' in game, "Locked levels must not be selectable"
assert 'if current_level >= 3:' in game, "Final level must not advance beyond the available stage count"
assert 'var backup_path := SAVE_PATH + ".corrupt-" + str(Time.get_unix_time_from_system())' in game, "Malformed saves must be quarantined, not silently overwritten"
assert 'if rename_error != OK:' in game and 'if save_error != OK:' in game, "Save recovery and writes must report filesystem failures"
