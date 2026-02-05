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
