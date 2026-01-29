extends Interactable

@export_category("References")
@export var anim: AnimationPlayer
@export var audio: AudioStreamPlayer3D

func is_enabled() -> bool:
	return enabled and Global.room_cleared

func _on_interacted():
	enabled = false
	Global.room_cleared = false
	audio.play()
	anim.play("open")
	await anim.animation_finished
	Global.next_room.emit()