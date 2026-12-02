extends OptionsPage

func _ready() -> void:
	if Settings.show_all:
		%Vsync.show()
		%Fullscreen.show()
	else:
		if OS.has_feature("web"):
			%Vsync.hide() # browsers force vsync
		if OS.has_feature("web_ios") or OS.has_feature("web_android") or OS.has_feature("mobile"):
			%Fullscreen.hide() # mobile has no fullscreen

func _process(_delta: float) -> void:
	Utils.set_settings_state(%Fullscreen, "fullscreen", _is_fullscreen())
	Utils.set_settings_state(%Vsync, "vsync", DisplayServer.window_get_vsync_mode())
	Utils.set_settings_state(%MenuTransitions, "menu transitions", Settings.menu_transitions)
	Utils.set_settings_state(%LevelTransitions, "level transitions", Settings.level_transitions)
	
func _on_select_menu_button_selected(item: Control) -> void:
	match item.name:
		"Fullscreen":
			if !item.button_pressed:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		"Vsync":
			if !item.button_pressed:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			else:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		"LevelTransitions":
			Settings.level_transitions = item.button_pressed
		"MenuTransitions":
			Settings.menu_transitions = item.button_pressed
		"Back":
			close()

func _is_fullscreen() -> bool:
	var mode = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
