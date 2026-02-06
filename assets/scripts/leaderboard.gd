extends Control
class_name Leaderboard

@export var leaderboard_entry_prefabs: Array[PackedScene]
@export var entry_container: VBoxContainer
@export var anim: AnimationPlayer
@export var loading_text: Label

@export var http: HTTPRequest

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
	fetch_entries_and_update()
	update([])

func fetch_entries_and_update() -> void:
	http.request("%s/leaderboards/%s/entries" % [Settings.API_PATH, Settings.LEADERBOARD_ID],
	["x-api-key: %s" % Settings.API_KEY, "Content-Type: application/json"], HTTPClient.METHOD_GET)

	http.request_completed.connect(_entries_fetched)

func _entries_fetched(_res, resp_code, _headers, body: PackedByteArray) -> void:
	if resp_code == HTTPClient.RESPONSE_OK:
		var data_raw: String = body.get_string_from_utf8()
		var entries: Array = JSON.parse_string(data_raw)

		var parsed_entries: Array[LeaderboardEntryData] = []
		for entry: Dictionary in entries:
			parsed_entries.append(LeaderboardEntryData.new(entry["playerDisplayName"], (entry["score"] as String).to_int()))
		update(parsed_entries)
		loading_text.hide()
	else:
		loading_text.text = "Failed to load leaderboard!"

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
