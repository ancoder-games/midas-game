extends UpgradeFunction

func upgrade() -> void:
	Player.instance.upgrade_strength += 0.2
