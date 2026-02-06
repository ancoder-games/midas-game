extends Control
class_name NamePrompt

@export var input: LineEdit
@export var button: Button
@export var anim: AnimationPlayer

@export var fade_out: bool = true

signal done

func _ready() -> void:
	anim.play("fade_in")
	input.grab_focus()
	
	if Settings.player_name == "":
		input.text = "Player%d" % randi_range(1000, 9999)
	else:
		input.text = Settings.player_name

	input.select_all()

func _input(event: InputEvent) -> void:
	if input.has_focus() and event is InputEventKey and (event as InputEventKey).is_action_pressed("accept") and not button.disabled:
		button.pressed.emit()

func _on_button_pressed() -> void:
	input.editable = false
	button.disabled = true
	Settings.player_name = input.text
	Settings.save_settings()

	if fade_out: anim.play("fade_out")
	if fade_out: await anim.animation_finished
	done.emit()

func _on_line_edit_text_changed(_new_text: String) -> void:
	if input.text.length() > 15:
		button.disabled = true
	
	elif input.text.length() < 5:
		button.disabled = true

	else:
		button.disabled = false
