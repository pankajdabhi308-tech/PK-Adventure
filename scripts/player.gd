extends CharacterBody3D

signal fell_out
signal jump_started

@export var move_speed: float = 6.5
@export var jump_velocity: float = 8.0
var gravity: float = 20.0
var spawn_position: Vector3 = Vector3.ZERO
var arm_left: MeshInstance3D
var arm_right: MeshInstance3D
var shoe_left: MeshInstance3D
var shoe_right: MeshInstance3D
var animation_clock: float = 0.0

func _ready() -> void:
	spawn_position = global_position
	_setup_input()
	arm_left = get_node_or_null("ArmLeft") as MeshInstance3D
	arm_right = get_node_or_null("ArmRight") as MeshInstance3D
	shoe_left = get_node_or_null("ShoeLeft") as MeshInstance3D
	shoe_right = get_node_or_null("ShoeRight") as MeshInstance3D

func _setup_input() -> void:
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_right", KEY_RIGHT)
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_forward", KEY_UP)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_back", KEY_DOWN)
	_add_key_action("jump", KEY_SPACE)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

func _physics_process(delta: float) -> void:
	var input_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	# Resolve movement against the current third-person camera yaw so touch
	# controls remain intuitive after the player orbits the camera.
	var camera := get_node_or_null("Camera3D") as Camera3D
	var camera_right := Vector3.RIGHT
	var camera_forward := Vector3.FORWARD
	if is_instance_valid(camera):
		camera_right = camera.global_basis.x
		camera_forward = -camera.global_basis.z
		camera_right.y = 0.0
		camera_forward.y = 0.0
		camera_right = camera_right.normalized()
		camera_forward = camera_forward.normalized()
	var direction := camera_right * input_2d.x + camera_forward * -input_2d.y
	if direction.length() > 1.0:
		direction = direction.normalized()
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	if direction.length_squared() > 0.01:
		var target_yaw := atan2(-direction.x, -direction.z)
		global_rotation.y = lerp_angle(global_rotation.y, target_yaw, minf(delta * 10.0, 1.0))
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
		jump_started.emit()
	move_and_slide()
	_animate_hero(delta, direction.length())
	if global_position.y < -12.0:
		global_position = spawn_position
		velocity = Vector3.ZERO
		fell_out.emit()

func _animate_hero(delta: float, movement_amount: float) -> void:
	animation_clock += delta * (9.0 if movement_amount > 0.1 and is_on_floor() else 3.0)
	var airborne := not is_on_floor()
	var swing := sin(animation_clock) * 0.48 if movement_amount > 0.1 and not airborne else 0.0
	var arm_lift := -0.72 if airborne else 0.0
	if is_instance_valid(arm_left):
		arm_left.rotation.z = -0.32 + swing + arm_lift
	if is_instance_valid(arm_right):
		arm_right.rotation.z = 0.32 - swing - arm_lift
	var foot_lift := absf(sin(animation_clock)) * 0.16 if movement_amount > 0.1 and is_on_floor() else 0.0
	if is_instance_valid(shoe_left):
		shoe_left.position.y = -0.78 + foot_lift
	if is_instance_valid(shoe_right):
		shoe_right.position.y = -0.78 + (0.16 - foot_lift if movement_amount > 0.1 and is_on_floor() else 0.0)
