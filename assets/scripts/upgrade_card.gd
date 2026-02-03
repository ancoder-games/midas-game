extends Control
class_name UpgradeCard

@export var anim: AnimationPlayer
@export var card: UpgradeFunction
@export var selector: UpgradeSelector
@export var burn: ShaderMaterial
@export var front: Node2D
@export var click: AudioStreamPlayer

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

func _ready():
	burn.set("shader_parameter/dissolve_value", 1)

func reveal() -> void:
	card.show()
	anim.play("card_anim/flip")
	await anim.animation_finished
	enabled = true

func unreveal() -> void:
	anim.play("card_anim/flip_reverse")
	await anim.animation_finished
	card.hide()

func fade() -> void:
	card.hide()

func destroy() -> void:
	anim.play("card_anim/discard")
	await anim.animation_finished

func _on_button_pressed() -> void:
	if not enabled: return
	click.play()
	selector.disable_all()
	selector.disable_skip()

	card.upgrade()
	selector.remove()
	Player.instance.health -= 20

func _on_button_mouse_entered() -> void:
	hovering = true

func _on_button_mouse_exited() -> void:
	if not hovering: return
	hovering = false
