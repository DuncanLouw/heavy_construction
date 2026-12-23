extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 4.5


const MOUSE_TURN := 0.002

@export var is_jetpack_active := false
@export var has_air_control := false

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

	var direction: Vector3
	
	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if is_jetpack_active:
		direction = (camera_pitch.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		velocity.y = direction.y * SPEED
	elif is_on_floor() or has_air_control:
		direction = (camera_yaw.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	elif is_on_floor() or has_air_control or is_jetpack_active:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	# Handle jump.
	if Input.is_action_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif is_jetpack_active:
			velocity.y = JUMP_VELOCITY

	move_and_slide()
