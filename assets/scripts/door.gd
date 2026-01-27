extends Interactable

@export_category("References")
@export var anim: AnimationPlayer
@export var audio: AudioStreamPlayer3D

func _on_interacted():
	enabled = false
	audio.play()
	anim.play("open")
	await anim.animation_finished
	Global.next_room.emit()