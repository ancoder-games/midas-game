extends UpgradeFunction

func upgrade() -> void:
	Player.instance.dash_timer.wait_time = max(Player.instance.dash_timer.wait_time - 0.03, 0.05)
