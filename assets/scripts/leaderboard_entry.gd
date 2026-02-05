extends PanelContainer
class_name LeaderboardEntry

@export var pn: Label
@export var sv: Label

func update_name(p_pn: String, p_sv: String) -> void:
	pn.text = p_pn
	sv.text = p_sv