extends Enemy

@export_category("References")
@export var player_detector: Area3D

@export_category("Movement Settings")
@export var speed: float = 2.5

enum States {
	Walking,
	Attacking,
}

var state: States = States.Walking

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_on_recalculate_direction()

	if state == States.Walking:
		if player_detector.overlaps_body(Player.instance):
			state = States.Attacking
		var direction: Vector3 = (transform.basis * Vector3(0, 0, 1)).normalized()
		play_anim("Walk")
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	elif state == States.Attacking:
		play_anim("Bash")
	if state != States.Walking:
		velocity.x = 0
		velocity.z = 0
	move_and_slide()

func _on_recalculate_direction() -> void:
	look_at(Player.instance.global_position, Vector3.UP, true)
	rotation.x = 0

func _attack_player() -> void:
	if player_detector.overlaps_body(Player.instance):
		Player.instance.health -= 20

func _attack_finished() -> void:
	state = States.Walking