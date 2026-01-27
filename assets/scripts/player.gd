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

@export_category("References")
@export var head: Node3D
@export var camera: Camera3D
@export var interaction_raycast: RayCast3D
@export var screen_effects_anim: AnimationPlayer
@export var footsteps_audio: AudioStreamPlayer3D
@export var surface_cast: RayCast3D

signal health_changed(new: float)
signal died
var health: float = 100:
	set(value):
		health_changed.emit(value)
		health = value
		if health <= 0:
			health = 0
			died.emit()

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
		rotate_y(-event.relative.x * mouse_sensitivity)

		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clampf(head.rotation.x, -deg_to_rad(70), deg_to_rad(70))

func _process(delta: float) -> void:
	health -= delta
	camera.fov = lerp(camera.fov, target_fov, delta * 20)

func _physics_process(delta: float) -> void:
	# Debug quit
	if OS.is_debug_build() and Input.is_action_just_pressed("quit"):
		get_tree().quit()

	# Interactions
	var interactive: Node3D = interaction_raycast.get_collider()
	if interactive and interactive is Interactable and (interactive as Interactable).enabled: # and (interactive as Interactable).enabled:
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

		health -= 10
		velocity.y = jump_velocity

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir: Vector2 = Input.get_vector("left", "right", "forward", "backward")
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	var sprinting: bool = Input.is_action_pressed("sprint")
	var speed: float = walk_speed if not sprinting else sprint_speed

	target_fov = default_fov if not sprinting else (sprint_multiplier * default_fov)
	
	if direction:
		if is_on_floor() and surface and not footsteps_audio.playing:
			footsteps_audio.stream = surface.footstep_walk if not sprinting else surface.footstep_sprint
			footsteps_audio.play()

		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

func _on_time_damage_timeout() -> void:
	health -= 5
