extends Node3D

const FALL_LIMIT = -20.0

@onready var player: CharacterBody3D = $Player
@onready var spawn_point: Marker3D = $SpawnPoint


# Called when the node enters the scene tree for the first time.
func _ready():
	reset_player(player, spawn_point.global_position)


# Called once on each physics tick. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if player.global_position.y < FALL_LIMIT:
		reset_player(player, spawn_point.global_position)


func reset_player(p: CharacterBody3D, pos: Vector3):
	p.global_position = pos
	p.velocity = Vector3.ZERO
