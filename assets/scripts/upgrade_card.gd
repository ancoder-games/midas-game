extends Control
class_name UpgradeCard

@export var anim: AnimationPlayer
@export var card: UpgradeFunction
@export var selector: UpgradeSelector

var enabled = false:
	set(value):
		enabled = value
		if hovering and enabled:
			anim.play("card_anim/hover")

var hovering = false:
	set(value):
		hovering = value
		if not enabled: return
		if hovering:
			anim.play("card_anim/hover")
		else:
			anim.play("card_anim/unhover")

func reveal() -> void:
	card.show()
	anim.play("card_anim/flip")

func unreveal() -> void:
	anim.play("card_anim/flip_reverse")
	await anim.animation_finished
	card.hide()

func fade() -> void:
	card.hide()

func _on_button_pressed() -> void:
	if not enabled: return
	# anim.play("card_anim/selected")
	# await anim.animation_finished

	card.upgrade()
	selector.remove()
	Player.instance.health -= 20

func _on_button_mouse_entered() -> void:
	hovering = true

func _on_button_mouse_exited() -> void:
	if not hovering: return
	hovering = false
