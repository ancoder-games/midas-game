extends Control

@export var play_anim: AnimationPlayer
@export var lead_anim: AnimationPlayer
@export var lore_anim: AnimationPlayer
@export var settings_anim: AnimationPlayer

@export var settings_prefab: PackedScene
@export var leaderboard_prefab: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_start_pressed() -> void:
	# lore_anim.play("display")
	pass

func _on_start_mouse_entered() -> void:
	play_anim.play("hover")

func _on_start_mouse_exited() -> void:
	play_anim.play("unhover")

func _on_leaderboard_mouse_entered() -> void:
	lead_anim.play("hover")

func _on_leaderboard_mouse_exited() -> void:
	lead_anim.play("unhover")

func _on_settings_mouse_entered() -> void:
	settings_anim.play("hover")

func _on_settings_mouse_exited() -> void:
	settings_anim.play("unhover")

func _on_settings_pressed() -> void:
	var settings_instance: SettingsMenu = settings_prefab.instantiate()
	settings_instance.done.connect(func() -> void:
		settings_instance.queue_free()
	)
	add_child(settings_instance)

func _on_leaderboard_pressed() -> void:
	var leaderboard_instance: Leaderboard = leaderboard_prefab.instantiate()
	leaderboard_instance.done.connect(func() -> void:
		leaderboard_instance.queue_free()
	)
	add_child(leaderboard_instance)
