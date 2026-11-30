extends OptionsPage

func _ready() -> void:
	_refresh()

func _refresh() -> void:
	Utils.set_settings_state(%RestartKey, "r to restart", Settings.r_to_restart)
	Utils.set_settings_state(%Touch, "touch controls", Settings.touch_controls)

func _on_select_menu_button_selected(item: Control) -> void:
	match item.name:
		"Touch":
			Settings.touch_controls = item.button_pressed
		"RestartKey":
			Settings.r_to_restart = item.button_pressed
		"Back": close()
	_refresh()
