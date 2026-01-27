extends Node3D

@export var spawn: Marker3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.current_room_spawn = spawn
