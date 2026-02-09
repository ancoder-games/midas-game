extends Node3D

@export_category("References")
@export var room: PackedScene
@export var room_big: PackedScene

var Enemies: Dictionary[String, PackedScene] = {
	"DEFAULT" = preload("res://assets/prefabs/default_enemy.tscn"),
	"BRUTE" = preload("res://assets/prefabs/brute_enemy.tscn")
}

var pre_level_generation: Array[Array] = [
	[],
	[["DEFAULT"]],
	[["DEFAULT"], ["DEFAULT"]],
	[["DEFAULT", "DEFAULT"]],
	[["DEFAULT", "DEFAULT"], ["DEFAULT"]],
	[["DEFAULT", "DEFAULT", "DEFAULT"], ["DEFAULT", "DEFAULT", "DEFAULT"], ["BRUTE"]],
]

var post_level: Array[Array] = []

var current_wave: int = 0
var current_room: Node3D
var enemies_left: int = 0
var room_size: int = 0

func generate_post_level() -> void:
	post_level = []
	if room_size == 0:
		for wave in randi_range(1, 4):
			post_level.append([])
			for enemy in randi_range(1, 3):
				post_level[wave].append("DEFAULT")
	else:
		if Global.current_room < 10:
			for wave in randi_range(1, 5):
				post_level.append([])
				for enemy in randi_range(1, 6):
					post_level[wave].append("DEFAULT")
			if randi_range(1, 2) == 1:
				post_level[-1][0] = "BRUTE"
		else:
			for wave in randi_range(4, 9):
				post_level.append([])
				for enemy in randi_range(1, 6):
					post_level[wave].append("DEFAULT")
			for i in randi_range(1, 6):
				if randi_range(1, 2) == 1:
					post_level[-i][0] = "BRUTE"

func _ready() -> void:
	Global.reset_state()
	Global.next_room_proceed.connect(_next_room_proceed)
	Global.game_over.connect(_game_over)
	Global.enemy_died.connect(_enemy_died)
	Global.game_started.connect(_next_room_proceed.bind(1))
	_next_room_proceed(2)

func _enemy_died() -> void:
	enemies_left -= 1
	if enemies_left <= 0:
		current_wave += 1

		var wave_data: Array[Array]
		if Global.current_room < pre_level_generation.size():
			wave_data.assign(pre_level_generation[Global.current_room])
		else:
			wave_data = post_level
		if not current_wave < wave_data.size():
			Player.instance.play_final_hit_sound()
			await get_tree().create_timer(0.1).timeout
			Player.instance.freeze_frame(1)

		await get_tree().create_timer(1).timeout
		_spawn_enemies()

func _game_over() -> void:
	current_room.queue_free.call_deferred()

func _next_room_proceed(part: int = 0):
	# part == 2 to prevent enemy spawn
	# Call again part == 1 to spawn enemies only
	if part == 2 or part == 0:
		if current_room:
			current_room.queue_free.call_deferred()

		if not Global.current_room < pre_level_generation.size():
			room_size = randi_range(0, 1)
		else:
			room_size = 0
		current_room = (room if room_size == 0 else room_big).instantiate()
		Global.current_room += 1
		add_child(current_room)
		Global.next_room_ready.emit()

	if part == 1 or part == 0:
		# Reset room state
		enemies_left = 0
		current_wave = 0
		Global.room_cleared = false
		generate_post_level()
		await get_tree().create_timer(1).timeout
		# Spawn enemy
		_spawn_enemies()

func _pick_random_spawn() -> Vector3:
	if Global.current_enemy_spawn_positions.size() == 0:
		push_error("Out of spawns for enemy.")
		return Vector3.ZERO
	return Global.current_enemy_spawn_positions.pop_at(randi_range(0, Global.current_enemy_spawn_positions.size() - 1))

func _spawn_enemies() -> void:
	if Player.instance.is_dead:
		return
	var wave_data: Array[Array]
	if Global.current_room < pre_level_generation.size():
		wave_data.assign(pre_level_generation[Global.current_room])
	else:
		wave_data = post_level
	if current_wave < wave_data.size():
		var wave: Array = wave_data[current_wave]
		# Very valid way of resetting the enemy spawn points
		Global.current_enemy_spawn = Global.current_enemy_spawn
		for enemy: String in wave:
			if not Enemies.has(enemy):
				push_error("Cannot find enemy '%s'." % enemy)
			var enemy_instance: Enemy = Enemies[enemy].instantiate()
			enemy_instance.position = _pick_random_spawn()
			enemies_left += 1
			Global.current_enemy_spawn.add_child(enemy_instance)
	else:
		# No more waves, room cleared
		Global.room_cleared = true
