extends Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.next_room_proceed.connect(_on_next_room_proceed)
	text = "Room %d" % (Global.current_room + 1)

func _on_next_room_proceed() -> void:
	text = "Room %d" % (Global.current_room + 1)
