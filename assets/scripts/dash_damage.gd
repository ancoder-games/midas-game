extends UpgradeFunction

func upgrade() -> void:
	Player.instance.upgrade_dash_damage += 0.1
