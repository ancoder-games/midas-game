extends CharacterBody3D
class_name Enemy

@export_category("References")
@export var anim: AnimationPlayer
@export var particle_spawn: Marker3D

@export_category("Stats")
@export var health: float = 1:
	set(value):
		if is_dead:
			return
		if was_damaged_this_attack:
			return
		if value < health:
			was_damaged_this_attack = true
		health = value
		if health <= 0:
			is_dead = true
			died()
		await Player.instance.viewmodel_anim.animation_finished
		was_damaged_this_attack = false

var is_dead = false

func died() -> void:
	Player.instance.health += 100
	Global.enemy_died.emit()

var was_damaged_this_attack: bool = false

func _enter_tree() -> void:
	hide()
	await get_tree().create_timer(0.05).timeout
	show()

func play_anim(p_name: StringName) -> void:
	if anim.current_animation == p_name:
		return
	
	anim.play(p_name)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
