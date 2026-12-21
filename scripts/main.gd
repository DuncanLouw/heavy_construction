extends Node3D

const FALL_LIMIT = -20.0

@onready var player: CharacterBody3D = $Player
var _spawn_position: Vector3

# Called when the node enters the scene tree for the first time.
func _ready():
	_spawn_position = player.global_position


# Called once on each physics tick. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta):
	if player.global_position.y < FALL_LIMIT:
		reset_player(player, _spawn_position)


func reset_player(p: CharacterBody3D, pos: Vector3):
	p.global_position = pos
	p.velocity = Vector3.ZERO
