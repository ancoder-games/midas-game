extends Control
class_name UpgradeSelector

@export var card1: UpgradeCard
@export var card2: UpgradeCard
@export var card3: UpgradeCard
@export var anim: AnimationPlayer

func _ready() -> void:
	upgrade_sequence()

func _enter_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func remove() -> void:
	card1.enabled = false
	card2.enabled = false
	card3.enabled = false
	card1.unreveal()
	await get_tree().create_timer(0.2).timeout
	card2.unreveal()
	await get_tree().create_timer(0.2).timeout
	card3.unreveal()
	await get_tree().create_timer(0.5).timeout
	anim.play("hide")
	await anim.animation_finished
	Global.upgrade_selected.emit()

func upgrade_sequence() -> void:
	card1.fade()
	card2.fade()
	card3.fade()
	if not visible:
		show()
	anim.play("show")
	await anim.animation_finished
	card1.reveal()
	await get_tree().create_timer(0.2).timeout
	card2.reveal()
	await get_tree().create_timer(0.2).timeout
	card3.reveal()
	await get_tree().create_timer(0.5).timeout

	card1.enabled = true
	card2.enabled = true
	card3.enabled = true
