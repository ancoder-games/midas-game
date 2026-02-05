extends Control
class_name Leaderboard

@export var leaderboard_entry_prefabs: Array[PackedScene]
@export var entry_container: VBoxContainer
@export var anim: AnimationPlayer

signal done

func _on_exit_pressed() -> void:
	anim.play("fade_out")
	await anim.animation_finished
	done.emit()

class LeaderboardEntryData:
	var player_name: String
	var score: int

	func _init(pn: String, s: int) -> void:
		player_name = pn
		score = s

func _ready() -> void:
	anim.play("fade_in")

func update(data: Array[LeaderboardEntryData]) -> void:
	# delete all children
	for child: Node in entry_container.get_children():
		child.queue_free.call_deferred()

	var i: int = 0
	for entry: LeaderboardEntryData in data:
		var instance: LeaderboardEntry
		if i == 0:
			instance = leaderboard_entry_prefabs[0].instantiate()
		else:
			instance = leaderboard_entry_prefabs[1].instantiate()
		entry_container.add_child(instance)
		instance.update_name(entry.player_name, ("%d Rooms" % entry.score))
		i += 1