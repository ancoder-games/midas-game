extends CenterContainer
class_name InteractionManager

@export_category("References")
@export var text: Label

static var instance: InteractionManager

func _enter_tree() -> void:
	if instance == null:
		instance = self
	else:
		queue_free()

func _change_interaction_label(p_visible: bool, p_text: String) -> void:
	text.visible = p_visible
	text.text = p_text

static func change_interaction_label(p_visible: bool, p_text: String) -> void:
	instance._change_interaction_label(p_visible, p_text)
