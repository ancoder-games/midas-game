@abstract
extends StaticBody3D
class_name Interactable

@export var interact_text: String
@export var enabled: bool = true

func _ready() -> void:
	collision_layer = 2
	collision_mask = 0

@abstract func _on_interacted()
func is_enabled() -> bool:
	return enabled