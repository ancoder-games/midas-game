extends Control
class_name UpgradeCard

@export var anim: AnimationPlayer
@export var card: UpgradeFunction
@export var selector: UpgradeSelector

var enabled = false
var hovering = false

func reveal() -> void:
	anim.play("card_anim/flip")

func unreveal() -> void:
	anim.play("card_anim/flip_reverse")
	await anim.animation_finished
	card.hide()

func _on_button_pressed() -> void:
	if not enabled: return
	# anim.play("card_anim/selected")
	# await anim.animation_finished

	card.upgrade()
	selector.remove()
	Player.instance.health -= 20

func _on_button_mouse_entered() -> void:
	if not enabled: return
	hovering = true
	anim.play("card_anim/hover")

func _on_button_mouse_exited() -> void:
	if not hovering: return
	hovering = false
	if not enabled: return
	anim.play("card_anim/unhover")
