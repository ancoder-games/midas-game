extends CharacterBody3D
class_name Player

@export_category("Movement Settings")
@export var mouse_sensitivity: float = 0.01
@export var walk_speed: float = 5.0
@export var sprint_speed: float = 7.0
@export var jump_velocity: float = 4.5

@export_category("Visual Settings")
@export var default_fov: float = 70
@export var sprint_multiplier: float = 1.1
@export var trauma_reduction_rate: float = 1.0
@export var trauma: float = 0.0
@export var shake_noise: FastNoiseLite
@export var shake_noise_speed: float = 50.0
@export var shake_max_x: float = 10.0
@export var shake_max_y: float = 10.0
@export var shake_max_z: float = 5.0

@export_category("References")
@export var head: Node3D
@export var camera: Camera3D
@export var interaction_raycast: RayCast3D
@export var screen_effects_anim: AnimationPlayer
@export var footsteps_audio: AudioStreamPlayer3D
@export var surface_cast: RayCast3D
@export var viewmodel_anim: AnimationPlayer
@export var RMB_debounce_timer: Timer
@export var dash_timer: Timer
@export var upgrade_ui: Control
@export var upgrade_selector: PackedScene
@export var arms: ShaderMaterial
@export var slash_sfx: AudioStreamPlayer3D
@export var hit_sfx: AudioStreamPlayer3D
@export var final_hit_sfx: AudioStreamPlayer3D
@export var debris_vfx: PackedScene
@export var impact_vfx: PackedScene
@export var particle_spawn: Marker3D
@export var wake_up_anim: AnimationPlayer
@export var bgm: AudioStreamPlayer
@export var speed_lines_material: ShaderMaterial
@export var sword_collider: Area3D

var current_upgrade_selector: UpgradeSelector

var upgrade_speed: float = 1.0
var upgrade_resistance: float = 1.0
var upgrade_strength: float = 1.0
var upgrade_reaping: float = 1.0
var upgrade_dash_damage: float = 1.0
var upgrade_dexterity: float = 1.0:
	set(value):
		upgrade_dexterity = value

		viewmodel_anim.speed_scale = upgrade_dexterity

var enabled = true
var is_dashing: bool:
	get():
		return not dash_timer.is_stopped()

var slash_type: int = -1

signal health_changed(new: float)
signal died
var is_dead: bool = false
var health: float = 100:
	set(value):
		if is_dead:
			return
		if value - health < -10:
			add_trauma((health - value) / 100 * 2)
		health_changed.emit(value)
		# Apply resistance upgrade
		health = value / upgrade_resistance
		arms.set("shader_parameter/progress", 1 - (health / 100))
		if health <= 0:
			add_trauma(1)
			bgm.stop()
			health = 0
			is_dead = true
			died.emit()
			# Make sure that player can't kill anymore enemies.
			enabled = false

		if health > 100:
			health = 100

var target_fov: float = default_fov

static var instance: Player

func _enter_tree() -> void:
	if instance == null:
		instance = self
	else:
		queue_free()

func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	Global.next_room.connect(_on_next_room)
	Global.game_over.connect(_on_game_over)
	Global.next_room_ready.connect(_on_next_room_ready)
	Global.room_clear.connect(_on_room_clear)
	Global.upgrade_selected.connect(_on_upgrade_selected)

	wake_up_anim.play("wake_up")
	await wake_up_anim.animation_finished
	Global.game_has_start = true
	Global.game_started.emit()

func _on_upgrade_selected() -> void:
	enabled = true
	if current_upgrade_selector:
		current_upgrade_selector.queue_free.call_deferred()
		current_upgrade_selector = null

func _on_room_clear() -> void:
	enabled = false
	current_upgrade_selector = upgrade_selector.instantiate()
	current_upgrade_selector.hide()
	upgrade_ui.hide()
	upgrade_ui.add_child(current_upgrade_selector)
	await get_tree().create_timer(0.05).timeout
	upgrade_ui.show()

func _on_game_over() -> void:
	queue_free.call_deferred()

func _on_next_room() -> void:
	# animation calls proceed
	screen_effects_anim.play("next_room")

func _on_next_room_ready() -> void:
	global_transform = Global.current_room_spawn.global_transform
	
func _on_next_room_proceed() -> void:
	Global.next_room_proceed.emit()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity * Engine.time_scale)

		head.rotate_x(-event.relative.y * mouse_sensitivity * Engine.time_scale)
		head.rotation.x = clampf(head.rotation.x, -deg_to_rad(70), deg_to_rad(70))

func add_trauma(trauma_amt: float) -> void:
	trauma = clamp(trauma + trauma_amt, 0.0, 1.0)

func get_shake_intensity() -> float:
	return trauma * trauma

var _noise_time: float = 0

func get_noise_from_seed(p_seed: int) -> float:
	shake_noise.seed = p_seed
	return shake_noise.get_noise_1d(_noise_time * shake_noise_speed)

func _process(delta: float) -> void:
	_noise_time += delta
	trauma = max(trauma - delta * trauma_reduction_rate, 0)
	camera.rotation_degrees.x = Vector3.ZERO.x + shake_max_x * get_shake_intensity() * get_noise_from_seed(0)
	camera.rotation_degrees.y = Vector3.ZERO.y + shake_max_y * get_shake_intensity() * get_noise_from_seed(1)
	camera.rotation_degrees.z = Vector3.ZERO.z + shake_max_z * get_shake_intensity() * get_noise_from_seed(2)
	if not enabled:
		return
	# Drain health every frame
	health -= delta * 2 * Global.current_room * 0.1

	camera.fov = lerp(camera.fov, target_fov, delta * 20)

func _physics_process(delta: float) -> void:
	speed_lines_material.set("shader_parameter/line_density", 0.0)
	if not enabled:
		return

	# Interactions
	var interactive: Node3D = interaction_raycast.get_collider()
	if interactive and interactive is Interactable and (interactive as Interactable).is_enabled(): # and (interactive as Interactable).enabled:
		var i: Interactable = interactive
		InteractionManager.change_interaction_label(true, i.interact_text)
		if Input.is_action_just_pressed("interact"):
			i._on_interacted()
	else:
		InteractionManager.change_interaction_label(false, "")

	# Get ground surface
	var s: Node3D = surface_cast.get_collider()
	var surface: Surface
	if s and s.has_meta("surface") and s.get_meta("surface") is Surface:
		surface = s.get_meta("surface")

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		if surface:
			footsteps_audio.stream = surface.footstep_jump
			footsteps_audio.play()

		# Drain health on jump
		health -= 2

		velocity.y = jump_velocity

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir: Vector2 = Input.get_vector("left", "right", "forward", "backward")
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	var sprinting: bool = Input.is_action_pressed("sprint")
	var speed: float = (walk_speed if not sprinting else sprint_speed) * upgrade_speed

	target_fov = default_fov if not sprinting else (sprint_multiplier * default_fov)

	if not is_dashing:
		if sprinting:
			speed_lines_material.set("shader_parameter/line_density", 0.5)

		if direction:
			# Drain health on walk
			health -= 0.03 if not sprinting else 0.04
			if is_on_floor() and surface and not footsteps_audio.playing:
				footsteps_audio.stream = surface.footstep_walk if not sprinting else surface.footstep_sprint
				footsteps_audio.play()

			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)
	else:
		speed_lines_material.set("shader_parameter/line_density", 0.8)

	# Handle Sword LMB
	if is_not_attacking():
		if Input.is_action_just_pressed("LMB"):
			# Drain health on sword
			health -= 2

			slash_type = - slash_type
			slash_sfx.play()
			viewmodel_anim.play("CharacterArmature|Sword_Slash%d" % (1 if slash_type == 1 else 2))
			# If already In hitbox, register hit
			for body: Node3D in sword_collider.get_overlapping_bodies():
				_on_hitbox_body_entered(body)
		else:
			viewmodel_anim.play("CharacterArmature|Sword_Idle")

	# Handle Sword RMB
	if is_not_attacking() and RMB_debounce_timer.is_stopped():
		if Input.is_action_just_pressed("RMB"):
			health -= 3
			RMB_debounce_timer.start()
			dash_timer.start()
			target_fov = 90
			velocity = (-transform.basis.z * Vector3.ONE).normalized() * 25

	if target_fov == 90 and not is_dashing:
		target_fov = default_fov

	move_and_slide()

func is_not_attacking() -> bool:
	return not viewmodel_anim.is_playing() or viewmodel_anim.current_animation == "CharacterArmature|Sword_Idle"

var hits = 0

func _on_hitbox_body_entered(body: Node3D) -> void:
	if is_dead:
		return
	if body is Enemy and not is_not_attacking():
		var enemy: Enemy = body
		if enemy.is_dead: return
		if enemy.was_damaged_this_attack:
			return
		enemy.health -= int(1.0 * upgrade_strength)
		health += 0.5 * Player.instance.upgrade_reaping

		var impact: GPUParticles3D = impact_vfx.instantiate()
		var debris: GPUParticles3D = debris_vfx.instantiate()
		get_tree().root.add_child(impact)
		get_tree().root.add_child(debris)

		hit_sfx.play()

		debris.global_position = particle_spawn.global_position
		impact.global_position = particle_spawn.global_position
		impact.emitting = true
		debris.emitting = true

func play_hit_sound() -> void:
	hit_sfx.play()

func play_final_hit_sound() -> void:
	final_hit_sfx.play()

func freeze_frame(duration: float) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1
