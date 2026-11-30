extends OptionsPage

@export var debug_options: PackedScene
@export var dev_cheats: PackedScene

func _ready() -> void:
	if OS.is_debug_build():
		%Cheats.show()

func _on_select_menu_button_selected(item: Control) -> void:
	match item.name:
		"Debug": _open(debug_options, item)
		"Cheats":
			if OS.is_debug_build():
				_open(dev_cheats, item)
		"Back":
			close()
			
