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
# when game starts
signal game_started

var current_room_spawn: Marker3D
var game_has_start: bool

var current_enemy_spawn_positions: Array[Vector3]
var current_enemy_spawn: Node3D:
	set(value):
		if value == null:
			return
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
	game_has_start = false
	current_enemy_spawn_positions = []

var main_menu: PackedScene

func load_main_menu() -> PackedScene:
	if not main_menu:
		main_menu = load("uid://b8vll0nqqbhvt")
		
	return main_menu

var game: PackedScene

func load_game() -> PackedScene:
	if not game:
		game = load("uid://ccf2o0b4fnwoh")
		
	return game

func change_to_scene(scene: PackedScene) -> void:
	if scene:
		get_tree().change_scene_to_packed.call_deferred(scene)
