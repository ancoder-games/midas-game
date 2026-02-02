extends GPUParticles3D

@export var lifetime_free: float = 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(lifetime).timeout
	queue_free.call_deferred()
