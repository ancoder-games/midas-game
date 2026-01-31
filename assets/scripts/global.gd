extends Node

# When door is opened
signal next_room
# When the level changes
signal next_room_proceed
signal game_over
# When player can safely enter room
signal next_room_ready
# When room is cleared
signal room_clear
# When enemy died
signal enemy_died
# when upgrade is selected
signal upgrade_selected

var current_room_spawn: Marker3D

var current_enemy_spawn_positions: Array[Vector3]
var current_enemy_spawn: Node3D:
	set(value):
		current_enemy_spawn = value

		current_enemy_spawn_positions = []
		current_enemy_spawn_positions.assign(current_enemy_spawn.find_children("*", "Marker3D", false).map(func(n: Node3D):
			return n.position
		))

var room_cleared: bool = false:
	set(value):
		room_cleared = value
		if value == true:
			room_clear.emit()

var current_room: int = 0

func reset_state() -> void:
	current_enemy_spawn = null
	current_room_spawn = null
	current_room = 0
	current_enemy_spawn_positions = []
