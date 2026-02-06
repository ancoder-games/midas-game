extends Control

@export var anim: AnimationPlayer
@export var settings_prefab: PackedScene

var mouse_mode_before: Input.MouseMode

func _ready() -> void:
	hide()

func _physics_process(_delta: float) -> void:
	# Hacky way of checking if game ended
	if !Player.instance: return

	if Input.is_action_just_pressed("menu") and not visible:
		show_menu()
	elif Input.is_action_just_pressed("menu") and visible:
		hide_menu()

func show_menu() -> void:
	get_tree().paused = true
	show()
	modulate = Color.TRANSPARENT
	anim.play("fade_in")
	mouse_mode_before = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func hide_menu() -> void:
	get_tree().paused = false
	anim.play("fade_out")
	await anim.animation_finished
	if settings_instance:
		settings_instance.queue_free.call_deferred()
	Input.mouse_mode = mouse_mode_before
	hide()

func _on_resume_pressed() -> void:
	hide_menu()

func _on_give_up_pressed() -> void:
	await hide_menu()
	if Global.game_has_start:
		await get_tree().create_timer(0.2).timeout
		Player.instance.health = 0

var settings_instance: SettingsMenu

func _on_settings_pressed() -> void:
	settings_instance = settings_prefab.instantiate()
	settings_instance.done.connect(func() -> void:
		settings_instance.queue_free()
	)
	add_child(settings_instance)
