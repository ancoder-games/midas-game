extends UpgradeFunction

func upgrade() -> void:
	Player.instance.RMB_debounce_timer.wait_time = max(Player.instance.RMB_debounce_timer.wait_time - 0.05, 0.2)
