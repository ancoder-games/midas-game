extends Node3D

@export_category("References")
@export var room: PackedScene

var Enemies: Dictionary[String, PackedScene] = {
	"DEFAULT" = preload("res://assets/prefabs/default_enemy.tscn")
}

var pre_level_generation: Dictionary[int, Array] = {
	1: [["DEFAULT"], ["DEFAULT", "DEFAULT"]],
	2: [["DEFAULT", "DEFAULT"]],
}

var current_wave: int = 0
var current_room: Node3D
var enemies_left: int = 0

func _ready() -> void:
	Global.next_room_proceed.connect(_next_room_proceed)
	Global.game_over.connect(_game_over)
	Global.enemy_died.connect(_enemy_died)
	_next_room_proceed()

func _enemy_died() -> void:
	enemies_left -= 1
	if enemies_left <= 0:
		current_wave += 1
		_spawn_enemies()

func _game_over() -> void:
	current_room.queue_free.call_deferred()

func _next_room_proceed():
	if current_room:
		current_room.queue_free.call_deferred()

	current_room = room.instantiate()
	Global.current_room += 1
	add_child(current_room)
	# Reset room state
	enemies_left = 0
	current_wave = 0
	Global.room_cleared = false
	Global.next_room_ready.emit()
	await get_tree().create_timer(1).timeout
	# Spawn enemy
	_spawn_enemies()

func _pick_random_spawn() -> Vector3:
	if Global.current_enemy_spawn_positions.size() == 0:
		push_error("Out of spawns for enemy.")
		return Vector3.ZERO
	return Global.current_enemy_spawn_positions.pop_at(randi_range(0, Global.current_enemy_spawn_positions.size() - 1))

func _spawn_enemies() -> void:
	var wave_data = pre_level_generation[Global.current_room]
	if current_wave < wave_data.size():
		var wave: Array = wave_data[current_wave]
		# Very valid way of resetting the enemy spawn points
		Global.current_enemy_spawn = Global.current_enemy_spawn
		for enemy: String in wave:
			if not Enemies.has(enemy):
				push_error("Cannot find enemy '%s'." % enemy)
			var enemy_instance: Enemy = Enemies[enemy].instantiate()
			enemy_instance.position = _pick_random_spawn()
			Global.current_enemy_spawn.add_child(enemy_instance)
			enemies_left += 1
	else:
		# No more waves, room cleared
		Global.room_cleared = true
