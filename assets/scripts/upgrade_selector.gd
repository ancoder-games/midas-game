extends Control
class_name UpgradeSelector

@export var card1: UpgradeCard
@export var card2: UpgradeCard
@export var card3: UpgradeCard
@export var anim: AnimationPlayer
@export var deny_button: Button

@export var deny_anim: AnimationPlayer

@export var upgrades: Array[PackedScene]

var randoms: Array[PackedScene]

func select_upgrades() -> void:
	seed(Time.get_ticks_msec())
	upgrades.shuffle()
	card1.card = upgrades.pop_front().instantiate()
	card1.front.add_child(card1.card)
	card2.card = upgrades.pop_front().instantiate()
	card2.front.add_child(card2.card)
	card3.card = upgrades.pop_front().instantiate()
	card3.front.add_child(card3.card)

func _ready() -> void:
	select_upgrades()
	upgrade_sequence()

func _enter_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func disable_skip() -> void:
	deny_button.disabled = true

func remove() -> void:
	disable_all()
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

func disable_all() -> void:
	card1.enabled = false
	card2.enabled = false
	card3.enabled = false

func _on_deny_mouse_entered() -> void:
	deny_anim.play("hover")

func _on_deny_mouse_exited() -> void:
	deny_anim.play("unhover")

func _on_deny_pressed() -> void:
	# Some reason destroying one destroys all.
	disable_skip()
	disable_all()
	await card1.destroy()
	await get_tree().create_timer(0.25).timeout
	anim.play("hide")
	await anim.animation_finished
	Global.upgrade_selected.emit()
