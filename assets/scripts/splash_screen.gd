extends Control

@export var sequence: AnimationPlayer
var main_menu = Global.load_main_menu()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sequence.play("splash_sequence")

func _sequence_finished() -> void:
	Global.change_to_scene(main_menu)