extends Control
class_name SettingsMenu

@export var master_audio_input: HSlider
@export var master_audio_label: Label
@export var sfx_audio_input: HSlider
@export var sfx_audio_label: Label
@export var environment_audio_input: HSlider
@export var environment_audio_label: Label
@export var music_audio_input: HSlider
@export var music_audio_label: Label

@export var name_prompt: PackedScene
@export var anim: AnimationPlayer

signal done

func _ready() -> void:
	anim.play("fade_in")
	master_audio_input.value = Settings.volume_master
	sfx_audio_input.value = Settings.volume_sfx
	environment_audio_input.value = Settings.volume_environment
	music_audio_input.value = Settings.volume_music

func _on_master_audio_value_changed(value: float) -> void:
	master_audio_label.text = "%d" % value
	Settings.volume_master = value

func _on_sfx_value_changed(value: float) -> void:
	sfx_audio_label.text = "%d" % value
	Settings.volume_sfx = value

func _on_music_value_changed(value: float) -> void:
	music_audio_label.text = "%d" % value
	Settings.volume_music = value

func _on_environment_value_changed(value: float) -> void:
	environment_audio_label.text = "%d" % value
	Settings.volume_environment = value

func _on_change_name_pressed() -> void:
	var name_prompt_instance: NamePrompt = name_prompt.instantiate()
	name_prompt_instance.done.connect(func() -> void:
		name_prompt_instance.queue_free.call_deferred()
		)
	add_child(name_prompt_instance)

func _on_exit_pressed() -> void:
	Settings.save_settings()
	anim.play("fade_out")
	await anim.animation_finished
	done.emit()
