extends Node

# When door is opened
signal next_room
# When the level changes
signal next_room_proceed
signal game_over
# When player can safely enter room
signal next_room_ready
var current_room_spawn: Marker3D

var current_room: int = 0
