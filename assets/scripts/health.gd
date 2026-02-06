extends MarginContainer

@export var damage_bar: TextureProgressBar
@export var health_bar: TextureProgressBar
@export var skull: AnimatedSprite2D
@export var death_sequence: AnimationPlayer

@export var room_label: Label
@export var rank_label: Label

var target_damage: float = 100
var target_health: float = 100

func _ready() -> void:
	Player.instance.health_changed.connect(_on_health_changed)
	Player.instance.died.connect(_on_died)

func _on_died() -> void:
	Settings.add_leaderboard_entry()
	room_label.text = "%d" % Global.current_room
	target_health = 0
	target_damage = 0
	skull.material.set("shader_parameter/golden_amount", 0)
	Settings.leaderboard_entry_sumbitted.connect(func(success: bool) -> void:
		if not success:
			rank_label.text = "Leaderboard upload failed! Your efforts were for nothing."
	)
	death_sequence.play("death")

func _on_health_changed(new: float) -> void:
	target_health = new
	await get_tree().create_timer(0.2).timeout
	target_damage = new

func _process(delta: float) -> void:
	health_bar.value = lerp(health_bar.value, target_health, delta * 10)
	damage_bar.value = lerp(damage_bar.value, target_damage, delta * 10)
	skull.material.set("shader_parameter/golden_amount", 1 - (health_bar.value / 100))

func _game_over() -> void:
	Global.game_over.emit()

func _next() -> void:
	death_sequence.play("fade")
	await death_sequence.animation_finished
	Global.change_to_scene(Global.main_menu)
