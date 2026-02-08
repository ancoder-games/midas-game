extends Enemy

@export_category("References")
@export var player_detector: Area3D
@export var spawn_anim: AnimationPlayer
@export var KBT: Timer
@export var debris_vfx: PackedScene
@export var impact_vfx: PackedScene
@export var mesh: MeshInstance3D

@export_category("Movement Settings")
@export var speed: float = 2.5

enum States {
	Spawning,
	Walking,
	Attacking,
	Dying
}

var state: States = States.Spawning

func died() -> void:
	super.died()
	state = States.Dying
	play_anim("Die")
	spawn_anim.play("despawn")

	velocity = Vector3.ZERO

	# Knockback
	KBT.start()
	var normal: Vector2 = (Vector2(global_position.x, global_position.z) - Vector2(Player.instance.global_position.x, Player.instance.global_position.z)).normalized()
	velocity = Vector3(normal.x, 0.1, normal.y) * 0.05

	await spawn_anim.animation_finished
	queue_free()

func _ready() -> void:
	mesh.set_surface_override_material(0, mesh.get_surface_override_material(0).duplicate())
	health = 3 + (Global.current_room * 0.1)
	anim.play("Walk")
	spawn_anim.play("spawn")
	await get_tree().create_timer(0.7).timeout
	state = States.Walking

func _physics_process(delta: float) -> void:
	if state == States.Dying:
		move_and_collide(velocity)
		return
	super._physics_process(delta)
	_on_recalculate_direction()

	var diff_speed: float = min(speed + (0.1 * Global.current_room), 4)
	anim.speed_scale = min(1 + (Global.current_room * 0.1), 3)

	if KBT.is_stopped():
		if state == States.Walking:
			if player_detector.overlaps_body(Player.instance):
				state = States.Attacking
			var direction: Vector3 = (transform.basis * Vector3(0, 0, 1)).normalized()
			play_anim("Walk")
			velocity.x = direction.x * diff_speed
			velocity.z = direction.z * diff_speed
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
	if is_dead:
		return
	if player_detector.overlaps_body(Player.instance):
		Player.instance.health -= 20

func _attack_finished() -> void:
	if is_dead:
		return
	state = States.Walking

func _on_player_detection_body_entered(body: Node3D) -> void:
	if body is Player and not is_dead:
		if Player.instance.is_dashing:
			health -= (0.5 * Player.instance.upgrade_dash_damage)
			Player.instance.health += 0.5 * Player.instance.upgrade_reaping
			# Does not count as sword double hit
			was_damaged_this_attack = false
			if health > 0:
				KBT.start()
				var normal: Vector2 = (Vector2(global_position.x, global_position.z) - Vector2(Player.instance.global_position.x, Player.instance.global_position.z)).normalized()
				velocity = Vector3(normal.x, 0.1, normal.y) * 30

			Player.instance.play_hit_sound()

			var impact: GPUParticles3D = impact_vfx.instantiate()
			var debris: GPUParticles3D = debris_vfx.instantiate()
			get_tree().root.add_child(impact)
			get_tree().root.add_child(debris)

			debris.global_position = particle_spawn.global_position
			impact.global_position = particle_spawn.global_position
			impact.emitting = true
			debris.emitting = true
