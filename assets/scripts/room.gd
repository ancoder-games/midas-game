extends Node3D

@export var spawn: Marker3D
@export var enemy_spawn: Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.current_room_spawn = spawn
	Global.current_enemy_spawn = enemy_spawn
