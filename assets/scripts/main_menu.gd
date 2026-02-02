extends Control

@export var play_anim: AnimationPlayer
@export var lead_anim: AnimationPlayer
@export var lore_anim: AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_start_pressed() -> void:
	lore_anim.play("display")

func _on_start_mouse_entered() -> void:
	play_anim.play("hover")

func _on_start_mouse_exited() -> void:
	play_anim.play("unhover")

func _on_leaderboard_mouse_entered() -> void:
	lead_anim.play("hover")

func _on_leaderboard_mouse_exited() -> void:
	lead_anim.play("unhover")
