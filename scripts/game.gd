extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const AudioManagerScript = preload("res://scripts/audio_manager.gd")
var audio_manager: Node
var player: CharacterBody3D
var follow_camera: Camera3D
var coin_count: int = 0
var total_score: int = 0
var coin_label: Label
var score_label: Label
var message_label: Label
var restart_button: Button
var timer_label: Label
var pause_button: Button
var elapsed_seconds: float = 0.0
var best_time: float = 0.0
var best_label: Label
var level_completed: bool = false
var current_level: int = 1
var unlocked_level: int = 1
var level_label: Label
var next_level_button: Button
var life_label: Label
var lives_remaining: int = 3
var level_select: OptionButton
var start_menu: PanelContainer
var game_started: bool = false
var damage_cooldown: float = 0.0
var reward_ad_button: Button
var ads_status_label: Label
var privacy_options_button: Button

func _ready() -> void:
	_load_progress()
	_load_best_time()
	_build_world()
	_build_player()
	_build_camera()
	_build_hud()
	_build_audio()
	player.set_physics_process(false)

func _notification(what: int) -> void:
	if what != NOTIFICATION_APPLICATION_FOCUS_OUT:
		return
	# Android may not deliver button_up when the app is backgrounded.
	# Release every virtual action so movement/jump cannot remain stuck.
	for action in ["move_left", "move_right", "move_forward", "move_back", "jump"]:
		Input.action_release(action)
	# Pause safely on app switch/lock; the always-processing pause button
	# remains available when the owner returns to resume explicitly.
	if game_started and not level_completed and not get_tree().paused:
		get_tree().paused = true
		if is_instance_valid(pause_button):
			pause_button.text = "Resume"

func _unhandled_input(event: InputEvent) -> void:
	# Drag on the right half of the screen to orbit the third-person camera.
	# The left half remains available for the movement touch controls.
	if event is InputEventScreenDrag:
		var viewport_width := get_viewport().get_visible_rect().size.x
		if event.position.x >= viewport_width * 0.42 and is_instance_valid(follow_camera):
			follow_camera.rotation_degrees.y -= event.relative.x * 0.22
			follow_camera.rotation_degrees.x = clampf(follow_camera.rotation_degrees.x - event.relative.y * 0.16, 12.0, 58.0)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and is_instance_valid(follow_camera):
		follow_camera.rotation_degrees.y -= event.relative.x * 0.22
		follow_camera.rotation_degrees.x = clampf(follow_camera.rotation_degrees.x - event.relative.y * 0.16, 12.0, 58.0)

func _process(delta: float) -> void:
	if damage_cooldown > 0.0:
		damage_cooldown = maxf(0.0, damage_cooldown - delta)
	if game_started and not level_completed and not get_tree().paused:
		for enemy in get_tree().get_nodes_in_group("patrol_enemies"):
			if is_instance_valid(enemy):
				var base_x: float = enemy.get_meta("base_x")
				var base_z: float = enemy.get_meta("base_z")
				var phase: float = enemy.get_meta("phase")
				enemy.position.x = base_x + sin(Time.get_ticks_msec() * 0.0015 + phase) * 1.15
				enemy.position.z = base_z + cos(Time.get_ticks_msec() * 0.0011 + phase) * 0.45
				var enemy_visual := enemy.get_child(0) as Node3D
				if is_instance_valid(enemy_visual):
					enemy_visual.scale.y = 1.0 + absf(sin(Time.get_ticks_msec() * 0.004 + phase)) * 0.10
	if game_started and not level_completed and not get_tree().paused:
		elapsed_seconds += delta
		if is_instance_valid(timer_label):
			timer_label.text = "Time: %02d:%02d" % [int(elapsed_seconds) / 60, int(elapsed_seconds) % 60]
	for coin in get_tree().get_nodes_in_group("collectible_coins"):
		if is_instance_valid(coin):
			coin.rotate_y(delta * 2.2)
			var base_y: float = coin.get_meta("base_y")
			coin.position.y = base_y + sin(Time.get_ticks_msec() * 0.002 + coin.position.z) * 0.12

func _material(color: Color, roughness: float = 0.85) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, name: String = "Block") -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = name
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	mesh_instance.position = pos
	mesh_instance.material_override = _material(color)
	parent.add_child(mesh_instance)
	var body := StaticBody3D.new()
	body.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)
	return mesh_instance

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = [Color(0.78, 0.86, 1.0), Color(0.82, 0.72, 0.96), Color(1.0, 0.72, 0.48)][clampi(current_level - 1, 0, 2)]
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	add_child(sun)

	var level_colors := [Color(0.30, 0.70, 0.32), Color(0.68, 0.42, 0.78), Color(0.92, 0.42, 0.24)]
	var theme_color: Color = level_colors[clampi(current_level - 1, 0, level_colors.size() - 1)]
	_box(self, Vector3(0, -5.0, 0), Vector3(90, 1, 90), Color(0.10, 0.42, 0.72), "Ocean Base")
	# Distant low-poly mountain silhouettes frame the floating route without adding collision cost.
	var mountain_colors := [Color(0.22, 0.39, 0.34), Color(0.34, 0.30, 0.48), Color(0.48, 0.28, 0.22)]
	var mountain_color: Color = mountain_colors[clampi(current_level - 1, 0, mountain_colors.size() - 1)]
	_make_mountain(Vector3(-13.0, 4.0, -7.0), 5.5, 9.0, mountain_color)
	_make_mountain(Vector3(13.0, 4.8, -13.0), 6.5, 10.5, mountain_color.lightened(0.08))
	_make_mountain(Vector3(-14.0, 3.5, -23.0), 5.0, 8.0, mountain_color.darkened(0.08))
	_make_mountain(Vector3(12.0, 4.2, -31.0), 5.8, 9.5, mountain_color)
	_box(self, Vector3(0, 0.0, 0), Vector3(8, 0.6, 8), theme_color, "Starting Island")
	_box(self, Vector3(0, 0.0, -8), Vector3(8, 0.6, 7), theme_color.lightened(0.12), "Start Meadow")
	_box(self, Vector3(0, 0.5, -17), Vector3(5, 0.6, 4), theme_color.darkened(0.08), "Cloud Platform")
	_box(self, Vector3(3, 1.1, -23), Vector3(5, 0.6, 4), theme_color.lightened(0.25), "Sunset Platform")
	_box(self, Vector3(0, 0.2, -30), Vector3(8, 0.6, 6), theme_color, "Finish Meadow")
	var tree_color: Color = [Color(0.12, 0.48, 0.2), Color(0.28, 0.34, 0.68), Color(0.72, 0.25, 0.12)][clampi(current_level - 1, 0, 2)]
	_make_tree(Vector3(-3.0, 0.3, -1.5), tree_color)
	_make_tree(Vector3(3.0, 0.3, -1.5), tree_color)
	_make_tree(Vector3(-3.0, 0.3, -8.0), tree_color)
	_make_tree(Vector3(3.0, 0.3, -8.0), tree_color)
	var coin_positions := [
		Vector3(0, 1.35, -1.8),
		Vector3(-1.8, 1.35, -7.5),
		Vector3(0, 1.85, -17.0),
		Vector3(3.0, 2.0, -23.0),
		Vector3(0, 1.35, -30.0)
	]
	for coin_position in coin_positions:
		_make_coin(coin_position)
	_make_finish_flag(Vector3(0, 0.3, -31.5))
	_make_hazard(Vector3(-2.8, 0.72, -8.0))
	_make_hazard(Vector3(1.55, 1.22, -17.0))
	_make_hazard(Vector3(4.45, 1.82, -23.0))
	if current_level >= 2:
		_make_hazard(Vector3(-1.5, 0.72, -7.0))
	if current_level >= 2:
		_make_patrol_enemy(Vector3(0.0, 1.05, -9.5), 0.4)
	if current_level >= 3:
		_make_hazard(Vector3(-1.4, 1.22, -17.0))
		_make_hazard(Vector3(4.0, 1.82, -24.0))
		_make_patrol_enemy(Vector3(1.5, 1.65, -21.5), 1.8)
	_make_finish_trigger()

func _make_mountain(pos: Vector3, radius: float, height: float, mountain_color: Color) -> void:
	var mountain := MeshInstance3D.new()
	mountain.name = "DistantMountain"
	var mountain_mesh := CylinderMesh.new()
	mountain_mesh.top_radius = 0.0
	mountain_mesh.bottom_radius = radius
	mountain_mesh.height = height
	mountain.mesh = mountain_mesh
	mountain.position = pos
	mountain.material_override = _material(mountain_color)
	add_child(mountain)
	# Small pale summit gives the silhouette a readable, layered cartoon finish.
	var summit := MeshInstance3D.new()
	var summit_mesh := CylinderMesh.new()
	summit_mesh.top_radius = 0.0
	summit_mesh.bottom_radius = radius * 0.28
	summit_mesh.height = height * 0.30
	summit.mesh = summit_mesh
	summit.position = pos + Vector3(0.0, height * 0.32, 0.0)
	summit.material_override = _material(Color(0.88, 0.91, 0.94))
	add_child(summit)

func _make_tree(pos: Vector3, leaf_color: Color) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.22
	trunk_mesh.bottom_radius = 0.32
	trunk_mesh.height = 1.8
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, 0.9, 0)
	trunk.material_override = _material(Color(0.42, 0.22, 0.1))
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.0
	crown_mesh.height = 1.8
	crown.mesh = crown_mesh
	crown.position = pos + Vector3(0, 2.1, 0)
	crown.material_override = _material(leaf_color)
	add_child(crown)

func _make_coin(pos: Vector3) -> void:
	var coin := Area3D.new()
	coin.position = pos
	coin.add_to_group("collectible_coins")
	coin.set_meta("base_y", pos.y)
	var visual := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.38
	mesh.bottom_radius = 0.38
	mesh.height = 0.12
	visual.mesh = mesh
	visual.rotation_degrees.x = 90
	visual.material_override = _material(Color(1.0, 0.78, 0.08), 0.35)
	coin.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.65
	collision.shape = shape
	coin.add_child(collision)
	coin.body_entered.connect(_on_coin_body_entered.bind(coin))
	add_child(coin)

func _on_coin_body_entered(body: Node3D, coin: Area3D) -> void:
	if body == player:
		coin_count += 1
		total_score += 10
		score_label.text = "Score: %d" % total_score
		_save_progress()
		if is_instance_valid(audio_manager):
			audio_manager.play_coin()
		coin_label.text = "Coins: %d / 5" % coin_count
		coin.queue_free()
		if coin_count >= 5:
			message_label.text = "Great! All coins collected. Reach the red flag!"
		else:
			message_label.text = "Find the remaining coins!"

func _make_hazard(pos: Vector3) -> void:
	var hazard := Area3D.new()
	hazard.name = "FriendlyResetHazard"
	hazard.position = pos
	var visual := MeshInstance3D.new()
	var spike := CylinderMesh.new()
	spike.top_radius = 0.0
	spike.bottom_radius = 0.48
	spike.height = 0.9
	visual.mesh = spike
	visual.material_override = _material(Color(0.92, 0.12, 0.16), 0.5)
	hazard.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.62
	collision.shape = shape
	hazard.add_child(collision)
	hazard.body_entered.connect(_on_hazard_body_entered)
	add_child(hazard)

func _make_patrol_enemy(pos: Vector3, phase: float) -> void:
	var enemy := Area3D.new()
	enemy.name = "PatrolEnemy"
	enemy.position = pos
	enemy.add_to_group("patrol_enemies")
	enemy.set_meta("base_x", pos.x)
	enemy.set_meta("base_z", pos.z)
	enemy.set_meta("phase", phase)
	var body_mesh := MeshInstance3D.new()
	var body_shape := SphereMesh.new()
	body_shape.radius = 0.62
	body_shape.height = 1.24
	body_mesh.mesh = body_shape
	body_mesh.material_override = _material(Color(0.95, 0.28, 0.12), 0.4)
	enemy.add_child(body_mesh)
	var eye := MeshInstance3D.new()
	var eye_shape := SphereMesh.new()
	eye_shape.radius = 0.12
	eye_shape.height = 0.24
	eye.mesh = eye_shape
	eye.position = Vector3(0.0, 0.18, -0.52)
	eye.material_override = _material(Color(1.0, 0.95, 0.75), 0.25)
	enemy.add_child(eye)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.72
	collision.shape = shape
	enemy.add_child(collision)
	enemy.body_entered.connect(_on_hazard_body_entered)
	add_child(enemy)

func _on_hazard_body_entered(body: Node3D) -> void:
	if body != player or level_completed or damage_cooldown > 0.0:
		return
	damage_cooldown = 1.35
	if is_instance_valid(audio_manager):
		audio_manager.play_hazard()
	_lose_life("Careful! Try the jump and keep going!")

func _make_finish_flag(pos: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.07
	pole_mesh.bottom_radius = 0.07
	pole_mesh.height = 3.2
	pole.mesh = pole_mesh
	pole.position = pos + Vector3(0, 1.6, 0)
	pole.material_override = _material(Color(0.9, 0.9, 0.85))
	add_child(pole)
	var flag := MeshInstance3D.new()
	var flag_mesh := BoxMesh.new()
	flag_mesh.size = Vector3(1.2, 0.7, 0.08)
	flag.mesh = flag_mesh
	flag.position = pos + Vector3(0.55, 2.65, 0)
	flag.material_override = _material([Color(1.0, 0.25, 0.22), Color(0.25, 0.9, 1.0), Color(1.0, 0.85, 0.12)][clampi(current_level - 1, 0, 2)])
	add_child(flag)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "PKHero"
	player.set_script(PlayerScript)
	player.position = Vector3(0, 1.2, 0)
	player.connect("fell_out", Callable(self, "_on_player_fell"))
	player.connect("jump_started", Callable(self, "_on_player_jumped"))
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.7
	collision.shape = capsule
	player.add_child(collision)
	var body_mesh := MeshInstance3D.new()
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.42
	capsule_mesh.height = 1.7
	body_mesh.mesh = capsule_mesh
	body_mesh.material_override = _material(Color(0.12, 0.42, 0.95))
	player.add_child(body_mesh)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.34
	head_mesh.height = 0.68
	head.mesh = head_mesh
	head.position = Vector3(0, 0.95, 0)
	head.material_override = _material(Color(1.0, 0.73, 0.48))
	player.add_child(head)

	# Friendly original cartoon face: bright eyes, pupils and a small smile.
	for eye_x in [-0.13, 0.13]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.075
		eye_mesh.height = 0.15
		eye.mesh = eye_mesh
		eye.position = Vector3(eye_x, 1.02, -0.285)
		eye.material_override = _material(Color(1, 1, 1), 0.25)
		player.add_child(eye)
		var pupil := MeshInstance3D.new()
		var pupil_mesh := SphereMesh.new()
		pupil_mesh.radius = 0.032
		pupil_mesh.height = 0.064
		pupil.mesh = pupil_mesh
		pupil.position = Vector3(eye_x, 1.015, -0.315)
		pupil.material_override = _material(Color(0.04, 0.08, 0.15), 0.2)
		player.add_child(pupil)

	var smile := MeshInstance3D.new()
	var smile_mesh := SphereMesh.new()
	smile_mesh.radius = 0.045
	smile_mesh.height = 0.09
	smile.mesh = smile_mesh
	smile.scale = Vector3(1.5, 0.45, 0.45)
	smile.position = Vector3(0, 0.83, -0.31)
	smile.material_override = _material(Color(0.35, 0.08, 0.08))
	player.add_child(smile)

	# A small golden cap and rounded gloves/shoes give the hero a distinct silhouette.
	var cap := MeshInstance3D.new()
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.27
	cap_mesh.bottom_radius = 0.38
	cap_mesh.height = 0.14
	cap.mesh = cap_mesh
	cap.position = Vector3(0, 1.28, 0)
	cap.material_override = _material(Color(1.0, 0.68, 0.08), 0.45)
	player.add_child(cap)

	for side in [-1.0, 1.0]:
		var arm := MeshInstance3D.new()
		var arm_mesh := CapsuleMesh.new()
		arm.name = "ArmLeft" if side < 0.0 else "ArmRight"
		arm_mesh.radius = 0.13
		arm_mesh.height = 0.72
		arm.mesh = arm_mesh
		arm.position = Vector3(side * 0.48, 0.02, 0)
		arm.rotation_degrees.z = side * -18.0
		arm.material_override = _material(Color(0.12, 0.42, 0.95))
		player.add_child(arm)

		var glove := MeshInstance3D.new()
		var glove_mesh := SphereMesh.new()
		glove_mesh.radius = 0.16
		glove_mesh.height = 0.32
		glove.mesh = glove_mesh
		glove.position = Vector3(side * 0.56, -0.30, 0)
		glove.material_override = _material(Color(1.0, 0.73, 0.48))
		player.add_child(glove)

		var shoe := MeshInstance3D.new()
		var shoe_mesh := BoxMesh.new()
		shoe.name = "ShoeLeft" if side < 0.0 else "ShoeRight"
		shoe_mesh.size = Vector3(0.38, 0.22, 0.52)
		shoe.mesh = shoe_mesh
		shoe.position = Vector3(side * 0.23, -0.78, -0.08)
		shoe.material_override = _material(Color(0.95, 0.22, 0.12), 0.55)
		player.add_child(shoe)

	add_child(player)

func _build_audio() -> void:
	audio_manager = AudioManagerScript.new()
	audio_manager.name = "AudioManager"
	add_child(audio_manager)

func _build_camera() -> void:
	follow_camera = Camera3D.new()
	follow_camera.position = Vector3(0, 7, 10)
	# Positive X rotation tilts the camera down toward the hero and path.
	follow_camera.rotation_degrees = Vector3(25, 0, 0)
	follow_camera.current = true
	player.add_child(follow_camera)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(230, 76)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "PK ADVENTURE"
	title.add_theme_font_size_override("font_size", 22)
	column.add_child(title)
	life_label = Label.new()
	life_label.text = "Lives: 3"
	column.add_child(life_label)
	coin_label = Label.new()
	coin_label.text = "Coins: 0 / 5"
	score_label = Label.new()
	score_label.text = "Score: %d" % total_score
	column.add_child(score_label)
	level_label = Label.new()
	level_label.text = "Level: %d / 3" % current_level
	column.add_child(level_label)
	column.add_child(coin_label)
	timer_label = Label.new()
	timer_label.text = "Time: 00:00"
	column.add_child(timer_label)
	level_select = OptionButton.new()
	for stage in range(1, unlocked_level + 1):
		level_select.add_item("Select Level %d" % stage, stage)
	level_select.select(clampi(current_level - 1, 0, level_select.item_count - 1))
	level_select.item_selected.connect(_on_level_selected)
	column.add_child(level_select)
	best_label = Label.new()
	best_label.text = _best_time_text()
	column.add_child(best_label)
	message_label = Label.new()
	message_label.text = "Reach the red flag!"
	column.add_child(message_label)
	restart_button = Button.new()
	restart_button.text = "Play Again"
	restart_button.visible = false
	restart_button.pressed.connect(_restart_level)
	column.add_child(restart_button)
	next_level_button = Button.new()
	next_level_button.text = "Next Level"
	next_level_button.visible = false
	next_level_button.pressed.connect(_next_level)
	column.add_child(next_level_button)
	pause_button = Button.new()
	pause_button.text = "Pause"
	pause_button.visible = false
	pause_button.pressed.connect(_toggle_pause)
	pause_button.process_mode = Node.PROCESS_MODE_ALWAYS
	column.add_child(pause_button)
	_add_touch_button(layer, "◀", Vector2(30, -125), "move_left")
	_add_touch_button(layer, "▶", Vector2(145, -125), "move_right")
	_add_touch_button(layer, "▲", Vector2(87, -235), "move_forward")
	_add_touch_button(layer, "▼", Vector2(87, -79), "move_back")
	_add_touch_button(layer, "JUMP", Vector2(-145, -70), "jump")
	_build_start_menu(layer)

func _build_start_menu(layer: CanvasLayer) -> void:
	start_menu = PanelContainer.new()
	start_menu.anchor_left = 0.5
	start_menu.anchor_right = 0.5
	start_menu.anchor_top = 0.5
	start_menu.anchor_bottom = 0.5
	start_menu.offset_left = -190
	start_menu.offset_right = 190
	start_menu.offset_top = -180
	start_menu.offset_bottom = 180
	layer.add_child(start_menu)
	var menu_column := VBoxContainer.new()
	menu_column.alignment = BoxContainer.ALIGNMENT_CENTER
	start_menu.add_child(menu_column)
	var menu_title := Label.new()
	menu_title.text = "PK ADVENTURE"
	menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_title.add_theme_font_size_override("font_size", 30)
	menu_column.add_child(menu_title)
	var subtitle := Label.new()
	subtitle.text = "Collect 5 coins, dodge hazards, reach the flag!"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_column.add_child(subtitle)
	var start_button := Button.new()
	start_button.text = "START ADVENTURE"
	start_button.custom_minimum_size = Vector2(0, 58)
	start_button.pressed.connect(_start_game)
	menu_column.add_child(start_button)
	reward_ad_button = Button.new()
	reward_ad_button.text = "WATCH AD FOR +50 BONUS POINTS"
	reward_ad_button.disabled = true
	reward_ad_button.visible = OS.get_name() == "Android"
	reward_ad_button.pressed.connect(_on_reward_ad_pressed)
	menu_column.add_child(reward_ad_button)
	ads_status_label = Label.new()
	ads_status_label.text = "Reward ad loading..."
	ads_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ads_status_label.visible = OS.get_name() == "Android"
	menu_column.add_child(ads_status_label)
	privacy_options_button = Button.new()
	privacy_options_button.text = "PRIVACY OPTIONS"
	privacy_options_button.visible = false
	privacy_options_button.pressed.connect(_on_privacy_options_pressed)
	menu_column.add_child(privacy_options_button)
	AdsManager.privacy_options_availability_changed.connect(_on_privacy_options_availability_changed)
	_on_privacy_options_availability_changed(AdsManager.is_privacy_options_required())
	AdsManager.rewarded_ad_loaded.connect(_on_rewarded_ad_loaded)
	AdsManager.rewarded_ad_failed.connect(_on_rewarded_ad_failed)
	AdsManager.reward_earned.connect(_on_reward_earned)
	if AdsManager.is_rewarded_ad_ready():
		_on_rewarded_ad_loaded()

func _on_privacy_options_availability_changed(required: bool) -> void:
	if is_instance_valid(privacy_options_button):
		privacy_options_button.visible = OS.get_name() == "Android" and required


func _on_privacy_options_pressed() -> void:
	if not AdsManager.show_privacy_options_form():
		if is_instance_valid(ads_status_label):
			ads_status_label.text = "Privacy options are not available right now."


func _on_rewarded_ad_loaded() -> void:
	if is_instance_valid(reward_ad_button):
		reward_ad_button.disabled = false
	if is_instance_valid(ads_status_label):
		ads_status_label.text = "Optional reward available"

func _on_rewarded_ad_failed(_reason: String) -> void:
	if is_instance_valid(reward_ad_button):
		reward_ad_button.disabled = true
	if is_instance_valid(ads_status_label):
		ads_status_label.text = "Reward ad unavailable"

func _on_reward_ad_pressed() -> void:
	if AdsManager.show_rewarded_ad():
		reward_ad_button.disabled = true
		ads_status_label.text = "Thanks for supporting PK Adventure!"
	else:
		reward_ad_button.disabled = true
		ads_status_label.text = "Loading reward ad. Please try again shortly."

func _on_reward_earned(points: int) -> void:
	total_score += points
	score_label.text = "Score: %d" % total_score
	_save_progress()
	if is_instance_valid(ads_status_label):
		ads_status_label.text = "+%d bonus points added!" % points

func _start_game() -> void:
	game_started = true
	start_menu.visible = false
	pause_button.visible = true
	player.set_physics_process(true)

func _add_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(82, 64)
	# Keep the movement pad on the left and jump on the right for phone play.
	if action == "jump":
		button.anchor_left = 1.0
		button.anchor_right = 1.0
	else:
		button.anchor_left = 0.0
		button.anchor_right = 0.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + 82
	button.offset_top = offset.y
	button.offset_bottom = offset.y + 64
	button.add_theme_font_size_override("font_size", 22)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	layer.add_child(button)



func _on_player_jumped() -> void:
	if is_instance_valid(audio_manager):
		audio_manager.play_jump()

func _on_player_fell() -> void:
	if not level_completed:
		_lose_life("You fell off the path! Watch your steps.")

func _lose_life(reason: String) -> void:
	if lives_remaining <= 0 or level_completed:
		return
	lives_remaining -= 1
	life_label.text = "Lives: %d" % maxi(lives_remaining, 0)
	player.global_position = Vector3(0, 1.2, 0)
	player.velocity = Vector3.ZERO
	if lives_remaining <= 0:
		level_completed = true
		player.set_physics_process(false)
		message_label.text = "GAME OVER!\n" + reason
		restart_button.text = "Retry Level"
		restart_button.visible = true
		next_level_button.visible = false
	else:
		message_label.text = "%s  Lives left: %d" % [reason, lives_remaining]

func _make_finish_trigger() -> void:
	var finish_area := Area3D.new()
	finish_area.name = "FinishTrigger"
	finish_area.position = Vector3(0, 1.0, -31.5)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(4.0, 3.0, 3.0)
	collision.shape = shape
	finish_area.add_child(collision)
	finish_area.body_entered.connect(_on_finish_body_entered)
	add_child(finish_area)

func _on_finish_body_entered(body: Node3D) -> void:
	if body != player or level_completed:
		return
	if coin_count < 5:
		message_label.text = "Collect all 5 coins first! (%d / 5)" % coin_count
		return
	level_completed = true
	total_score += 100
	# Persist the next stage unlock as soon as the finish is reached.
	if current_level < 3:
		unlocked_level = maxi(unlocked_level, current_level + 1)
	score_label.text = "Score: %d" % total_score
	_save_progress()
	_save_best_time()
	# Interstitials are considered only after a completed level (natural break).
	# Level progression remains available even when the ad is not loaded.
	AdsManager.show_interstitial_ad(current_level)
	message_label.text = "LEVEL %d COMPLETE!  Coins: %d / 5  (+100 bonus)" % [current_level, coin_count]
	restart_button.text = "Play Again"
	best_label.text = _best_time_text()
	player.velocity = Vector3.ZERO
	player.set_physics_process(false)
	restart_button.visible = true
	if current_level < 3:
		next_level_button.visible = true
	else:
		message_label.text += "\nYou completed PK Adventure!"

const SAVE_PATH: String = "user://pk_adventure_progress.cfg"

func _load_save_file() -> ConfigFile:
	var save := ConfigFile.new()
	var load_error := save.load(SAVE_PATH)
	if load_error == OK:
		return save
	if not FileAccess.file_exists(SAVE_PATH):
		return save
	# Preserve damaged data for diagnosis instead of silently overwriting it.
	var backup_path := SAVE_PATH + ".corrupt-" + str(Time.get_unix_time_from_system())
	var rename_error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(SAVE_PATH),
		ProjectSettings.globalize_path(backup_path)
	)
	if rename_error != OK:
		push_error("PK Adventure: could not quarantine corrupted save file (error %d)." % rename_error)
		return null
	push_warning("PK Adventure: corrupted progress was preserved at %s; starting fresh." % backup_path)
	return ConfigFile.new()

func _save_config(save: ConfigFile) -> void:
	var save_error := save.save(SAVE_PATH)
	if save_error != OK:
		push_error("PK Adventure: failed to save progress (error %d)." % save_error)

func _load_progress() -> void:
	var save := _load_save_file()
	if save == null:
		return
	unlocked_level = clampi(int(save.get_value("progress", "unlocked_level", 1)), 1, 3)
	total_score = maxi(int(save.get_value("progress", "total_score", 0)), 0)
	current_level = clampi(int(save.get_value("progress", "selected_level", 1)), 1, unlocked_level)

func _load_best_time() -> void:
	var save := _load_save_file()
	if save == null:
		return
	best_time = maxf(0.0, float(save.get_value("level_%d" % current_level, "best_time", 0.0)))

func _save_best_time() -> void:
	if best_time <= 0.0 or elapsed_seconds < best_time:
		best_time = elapsed_seconds
		var save := _load_save_file()
		if save == null:
			return
		save.set_value("level_%d" % current_level, "best_time", best_time)
		save.set_value("progress", "unlocked_level", unlocked_level)
		save.set_value("progress", "selected_level", current_level)
		save.set_value("progress", "total_score", total_score)
		_save_config(save)

func _save_progress() -> void:
	var save := _load_save_file()
	if save == null:
		return
	save.set_value("progress", "unlocked_level", unlocked_level)
	save.set_value("progress", "selected_level", current_level)
	save.set_value("progress", "total_score", total_score)
	_save_config(save)

func _best_time_text() -> String:
	if best_time <= 0.0:
		return "Best: --:--"
	return "Best: %02d:%02d" % [int(best_time) / 60, int(best_time) % 60]

func _toggle_pause() -> void:
	if not game_started:
		return
	var should_pause := not get_tree().paused
	get_tree().paused = should_pause
	pause_button.text = "Resume" if should_pause else "Pause"

func _on_level_selected(index: int) -> void:
	var selected_stage := level_select.get_item_id(index)
	if selected_stage < 1 or selected_stage > unlocked_level:
		return
	current_level = selected_stage
	_save_progress()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _next_level() -> void:
	if current_level >= 3:
		return
	unlocked_level = maxi(unlocked_level, current_level + 1)
	current_level += 1
	_save_progress()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _restart_level() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
