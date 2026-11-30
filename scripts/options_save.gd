extends OptionsPage

@export var backups: PackedScene

func _ready() -> void:
	_refresh()

func _refresh() -> void:
	Utils.set_settings_state(%SaveInLevel, "save in level", Settings.save_in_level)
	%SaveSpeedSpinBox.value = Settings.autosave_speed

func _on_select_menu_button_selected(item: Control) -> void:
	match item.name:
		"SaveInLevel":
			Settings.save_in_level = item.button_pressed
		"SaveSpeed":
			Settings.autosave_speed = int(item.get_child(0).value)
		"Backups": 
			_open(backups, item)
		"Back":
			close()
	_refresh()
