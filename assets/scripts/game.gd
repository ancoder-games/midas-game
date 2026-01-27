extends Node3D

@export_category("References")
@export var room: PackedScene

var current_room: Node3D

func _ready() -> void:
	_next_room_proceed()
	Global.next_room_proceed.connect(_next_room_proceed)
	Global.game_over.connect(_game_over)

func _game_over() -> void:
	current_room.queue_free.call_deferred()

func _next_room_proceed():
	if current_room:
		current_room.queue_free.call_deferred()

	current_room = room.instantiate()
	add_child(current_room)
	Global.next_room_ready.emit()
