extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 4.5


const MOUSE_TURN := 0.002
const PITCH_LIMIT_DEGREES := 100.0

@onready var camera_yaw: Node3D = $CameraYaw
@onready var camera_pitch: Node3D = $CameraYaw/CameraPitch
@onready var spring_arm: SpringArm3D = $CameraYaw/CameraPitch/SpringArm3D



func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	spring_arm.add_excluded_object(get_rid())


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var turn := MOUSE_TURN * GameSettings.mouse_sensitivity
		camera_yaw.rotation.y -= event.screen_relative.x * turn
		camera_pitch.rotation.x -= event.screen_relative.y * turn
		var limit := deg_to_rad(GameSettings.pitch_limit_degrees)
		camera_pitch.rotation.x = clampf(camera_pitch.rotation.x, -limit, limit)


func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction = (camera_yaw.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
