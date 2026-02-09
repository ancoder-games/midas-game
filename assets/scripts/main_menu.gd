extends Control

@export var play_anim: AnimationPlayer
@export var lead_anim: AnimationPlayer
@export var lore_anim: AnimationPlayer
@export var settings_anim: AnimationPlayer
@export var next: Button

@export var settings_prefab: PackedScene
@export var leaderboard_prefab: PackedScene
@export var name_prompt: PackedScene
@export var click_sound: AudioStreamPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.load_game()
	next.hide()

func _on_start_pressed() -> void:
	click_sound.play()
	if Settings.player_name == "":
		var name_prompt_instance: NamePrompt = name_prompt.instantiate()
		name_prompt_instance.fade_out = false
		name_prompt_instance.done.connect(func() -> void:
			_on_start_pressed()
			await get_tree().create_timer(0.4).timeout
			name_prompt_instance.queue_free.call_deferred()
			)
		add_child(name_prompt_instance)
		return
	lore_anim.play("display")
	await lore_anim.animation_finished
	_on_next_pressed()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("LMB") and lore_anim.is_playing():
		next.show()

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
	click_sound.play()
	var settings_instance: SettingsMenu = settings_prefab.instantiate()
	settings_instance.done.connect(func() -> void:
		settings_instance.queue_free()
	)
	add_child(settings_instance)

func _on_leaderboard_pressed() -> void:
	click_sound.play()
	var leaderboard_instance: Leaderboard = leaderboard_prefab.instantiate()
	leaderboard_instance.done.connect(func() -> void:
		leaderboard_instance.queue_free()
	)
	add_child(leaderboard_instance)

func _on_next_pressed() -> void:
	lore_anim.stop()
	lore_anim.play("display_transition")
	await lore_anim.animation_finished
	Global.change_to_scene(Global.game)
