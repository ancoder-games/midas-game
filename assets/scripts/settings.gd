extends Node

var player_name: String = ""

var volume_master: float = 100:
	set(value):
		volume_master = value
		_change_volume()
var volume_sfx: float = 100:
	set(value):
		volume_sfx = value
		_change_volume()
var volume_music: float = 100:
	set(value):
		volume_music = value
		_change_volume()
var volume_environment: float = 100:
	set(value):
		volume_environment = value
		_change_volume()

var http: HTTPRequest

func _change_volume() -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), volume_master / 100)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("SFX"), volume_sfx / 100)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Music"), volume_music / 100)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Environment"), volume_environment / 100)

var PATH = "user://settings.dat"

func save_settings() -> void:
	var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	file.store_var({
		"player_name": player_name,
		"v_master": volume_master,
		"v_sfx": volume_sfx,
		"v_music": volume_music,
		"v_environment": volume_environment,
	}, false)
	file.close()

func load_settings() -> void:
	if FileAccess.file_exists(PATH):
		var file: FileAccess = FileAccess.open(PATH, FileAccess.READ)
		var data: Dictionary = file.get_var()
		file.close()
		
		player_name = data["player_name"]

		volume_master = data["v_master"]
		volume_sfx = data["v_sfx"]
		volume_music = data["v_music"]
		volume_environment = data["v_environment"]

func _ready() -> void:
	load_settings()
	http = HTTPRequest.new()
	add_child(http)

const API_PATH: String = "https://api.simpleboards.dev/api"
const API_KEY: String = "efff1756-7c49-4daa-a54f-9d1f51f9ba8d"
const LEADERBOARD_ID: String = "ac936585-8bae-45e1-b49a-08de64c8d3d2"

var fullscreen: bool = false

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("fullscreen") and not fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		fullscreen = true
	elif Input.is_action_just_pressed("fullscreen") and fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		fullscreen = false

signal leaderboard_entry_sumbitted(successful: bool)

func add_leaderboard_entry() -> void:
	http.request("%s/entries" % API_PATH,
	["x-api-key: %s" % API_KEY, "Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify({
  "leaderboardId": LEADERBOARD_ID,
  "playerDisplayName": player_name,
  "score": Global.current_room
	}))
	http.request_completed.connect(func(_res, resp_code, _headers, _body: PackedByteArray):
		leaderboard_entry_sumbitted.emit(resp_code == HTTPClient.RESPONSE_OK or resp_code == HTTPClient.RESPONSE_ACCEPTED)
	)
