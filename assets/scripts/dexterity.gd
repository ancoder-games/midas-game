extends UpgradeFunction

func upgrade() -> void:
	Player.instance.upgrade_dexterity += 0.1
	Player.instance.RMB_debounce_timer.wait_time -= 0.05