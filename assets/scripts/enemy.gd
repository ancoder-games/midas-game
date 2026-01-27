extends CharacterBody3D
class_name Enemy

@export_category("References")
@export var anim: AnimationPlayer

func play_anim(p_name: StringName) -> void:
	if anim.current_animation == p_name:
		return
	
	anim.play(p_name)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
