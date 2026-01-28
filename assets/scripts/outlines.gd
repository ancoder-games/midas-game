extends WorldEnvironment

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	find_children("*", "MeshInstance3D", true, true)

func apply_outlines(nodes: MeshInstance3D) -> void:
	for mesh: MeshInstance3D in nodes:
		var material: Material = mesh.mesh.surface_get_material()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
