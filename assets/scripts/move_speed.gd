extends UpgradeFunction

func upgrade() -> void:
	Player.instance.upgrade_speed += 0.1
